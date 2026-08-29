.baf_parameter_draws <- function(fit) {
  if (!inherits(fit, "bayes_fit")) .baf_stop("'fit' must be a bayes_fit.")
  if (fit$engine == "native") {
    d <- fit$backend_fit$coefficient_draws
    d <- cbind(d, sigma = fit$backend_fit$sigma_draws)
    return(d)
  }
  if (fit$engine == "pymc") {
    sc <- fit$backend_fit$scalar_draws
    if (is.null(sc) || !length(sc)) return(matrix(numeric(), nrow = 0, ncol = 0))
    if (is.vector(sc)) sc <- matrix(sc, ncol = 1)
    return(as.matrix(sc))
  }
  if (fit$engine == "brms") {
    .baf_require("posterior", "to extract brms posterior draws")
    dr <- posterior::as_draws_df(fit$backend_fit$fit)
    nm <- names(dr)
    keep <- grepl("^b_", nm) | nm == "sigma" | grepl("^sd_", nm) |
      grepl("^cor_", nm) | grepl("^ar", nm) | grepl("^(sdgp|lscale)_", nm) |
      grepl("^rescor", nm) | nm %in% c("shape", "phi", "nu")
    if (!any(keep)) .baf_stop("No supported posterior parameter columns were found.")
    out <- as.matrix(dr[, keep, drop = FALSE])
    return(out)
  }
  .baf_stop("Parameter draws are not exposed for engine '", fit$engine, "'.")
}

#' Summarize a fitted Bayesian model
#'
#' @param fit A `bayes_fit`.
#' @param level Credible interval mass.
#' @return A data frame. For `BayesFactor` fits, returns a model-evidence table.
#' @export
#' @examples
#' # Example 1: CRD coefficients
#' f1 <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                 draws = 500)
#' bayes_summary(f1)
#'
#' # Example 2: RCBD coefficients
#' f2 <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
#'                 "cultivar", "block"), draws = 500)
#' head(bayes_summary(f2))
#'
#' # Example 3: custom credible mass
#' bayes_summary(f1, level = 0.90)
bayes_summary <- function(fit, level = 0.95) {
  if (!inherits(fit, "bayes_fit")) .baf_stop("'fit' must be a bayes_fit.")
  if (!is.finite(level) || level <= 0 || level >= 1) .baf_stop("'level' must lie between 0 and 1.")
  if (fit$engine == "bayesfactor") return(bayes_evidence(fit)$table)
  dr <- .baf_parameter_draws(fit)
  if (fit$engine == "pymc" && (length(dr) == 0L || ncol(dr) == 0L)) {
    return(data.frame(parameter = "BART latent response function", mean = NA_real_,
                      median = NA_real_, sd = NA_real_, lower = NA_real_,
                      upper = NA_real_, p_positive = NA_real_,
                      p_negative = NA_real_, pd = NA_real_,
                      note = "Use bayes_predict() and bayes_bart_variable_importance() for function-level summaries.",
                      stringsAsFactors = FALSE))
  }
  alpha <- (1 - level) / 2
  ans <- lapply(seq_len(ncol(dr)), function(j) {
    x <- dr[, j]
    q <- stats::quantile(x, c(alpha, 0.5, 1 - alpha), names = FALSE)
    data.frame(
      parameter = colnames(dr)[j],
      mean = mean(x),
      median = q[2],
      sd = stats::sd(x),
      lower = q[1],
      upper = q[3],
      p_positive = mean(x > 0),
      p_negative = mean(x < 0),
      pd = max(mean(x > 0), mean(x < 0)),
      stringsAsFactors = FALSE
    )
  })
  out <- do.call(rbind, ans)
  rownames(out) <- NULL
  attr(out, "credible_mass") <- level
  out
}

#' Summarize posterior effect indices
#'
#' Reports direction probability and a simple response-SD standardized effect
#' for location coefficients. The standardized quantity is descriptive and does
#' not replace a scientifically defined meaningful threshold.
#'
#' @param fit A `bayes_fit` with posterior draws.
#' @param level Credible interval mass.
#' @return A data frame.
#' @export
#' @examples
#' # Example 1: CRD effect indices
#' f1 <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                 draws = 500)
#' bayes_effects(f1)
#'
#' # Example 2: RCBD effect indices
#' f2 <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
#'                 "cultivar", "block"), draws = 500)
#' head(bayes_effects(f2))
#'
#' # Example 3: 90 percent intervals
#' bayes_effects(f1, level = 0.90)
bayes_effects <- function(fit, level = 0.95) {
  sm <- bayes_summary(fit, level = level)
  if (fit$engine == "bayesfactor") .baf_stop("Use bayes_evidence() for a BayesFactor fit.")
  gaussian_scale <- fit$design$family %in% c("gaussian", "student")
  sy <- .baf_make_response_sd(fit$design$data[[fit$design$response]])
  is_scale <- sm$parameter == "sigma" | grepl("^(sd_|cor_|ar)", sm$parameter) |
    sm$parameter %in% c("shape", "phi", "nu") | grepl("^b_sigma_", sm$parameter)
  sm$standardized_median <- ifelse(gaussian_scale & !is_scale, sm$median / sy, NA_real_)
  sm$effect_index_note <- ifelse(
    is_scale,
    "Scale, dispersion, or dependence parameter",
    if (gaussian_scale)
      "Median divided by observed response SD; use scientific thresholds for substantive decisions." else
      "Non-Gaussian coefficients are on the model link scale; interpret response-scale predictions and contrasts when possible."
  )
  sm
}

.baf_population_draws <- function(fit, factor) {
  d <- .baf_match_factor(fit$design$data, factor)
  lev <- levels(d[[factor]])

  if (fit$engine == "native") {
    beta <- fit$backend_fit$coefficient_draws
    tt <- stats::delete.response(stats::terms(fit$backend_fit$formula))
    means <- matrix(NA_real_, nrow(beta), length(lev),
                    dimnames = list(NULL, lev))
    for (i in seq_along(lev)) {
      nd <- d
      nd[[factor]] <- factor(rep(lev[i], nrow(nd)), levels = lev)
      X <- stats::model.matrix(tt, data = nd,
                               contrasts.arg = fit$backend_fit$contrasts)
      miss <- setdiff(colnames(beta), colnames(X))
      if (length(miss)) .baf_stop("Prediction matrix is missing coefficient columns: ", paste(miss, collapse = ", "))
      X <- X[, colnames(beta), drop = FALSE]
      means[, i] <- rowMeans(beta %*% t(X))
    }
    return(means)
  }

  if (fit$engine == "brms") {
    .baf_require("brms", "for posterior marginal predictions")
    means <- NULL
    for (i in seq_along(lev)) {
      nd <- d
      nd[[factor]] <- factor(rep(lev[i], nrow(nd)), levels = lev)
      ep <- brms::posterior_epred(
        fit$backend_fit$fit,
        newdata = nd,
        re_formula = NA,
        allow_new_levels = TRUE
      )
      m <- rowMeans(ep)
      if (is.null(means)) means <- matrix(NA_real_, length(m), length(lev),
                                          dimnames = list(NULL, lev))
      means[, i] <- m
    }
    return(means)
  }
  .baf_stop("Posterior treatment means require a posterior-estimation engine.")
}

#' Pairwise posterior treatment contrasts
#'
#' Contrasts are computed from posterior draws of standardized population-level
#' treatment means. In version 1.1.0 the population is the observed covariate
#' distribution. For multilevel `brms` fits, grouping effects are omitted from
#' the marginal mean (`re_formula = NA`).
#'
#' @param fit A `bayes_fit`.
#' @param factor Factor whose levels are compared.
#' @param rope Optional numeric length-two ROPE in contrast units.
#' @param meaningful Optional non-negative absolute meaningful-effect threshold.
#' @param level Credible interval mass.
#' @param population Currently `"observed"`; `"balanced"` and `"reference"` are
#'   reserved and produce an explicit error in version 1.3.0.
#' @param keep_draws Store contrast draws as an attribute.
#' @return A data frame of pairwise posterior contrasts.
#' @export
#' @examples
#' # Example 1: CRD treatment contrasts
#' f1 <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                 draws = 800)
#' bayes_contrasts(f1, "treatment")
#'
#' # Example 2: contrasts with a ROPE
#' bayes_contrasts(f1, "treatment", rope = c(-0.20, 0.20))
#'
#' # Example 3: meaningful-effect probability in an RCBD
#' f2 <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
#'                 "cultivar", "block"), draws = 800)
#' bayes_contrasts(f2, "cultivar", meaningful = 0.30)
bayes_contrasts <- function(fit, factor, rope = NULL, meaningful = NULL,
                            level = 0.95, population = "observed",
                            keep_draws = FALSE) {
  if (!inherits(fit, "bayes_fit")) .baf_stop("'fit' must be a bayes_fit.")
  if (fit$engine == "bayesfactor") .baf_stop("Pairwise posterior contrasts require a posterior-estimation engine.")
  if (!identical(population, "observed")) {
    .baf_stop("Version 1.1.0 implements population = 'observed'. Balanced/reference standardization is reserved for a later version.")
  }
  if (!is.null(rope)) {
    if (length(rope) != 2L || !all(is.finite(rope)) || rope[1] >= rope[2]) {
      .baf_stop("'rope' must contain two finite increasing values.")
    }
  }
  if (!is.null(meaningful) && (!is.finite(meaningful) || meaningful < 0)) {
    .baf_stop("'meaningful' must be a non-negative finite threshold.")
  }
  if (level <= 0 || level >= 1) .baf_stop("'level' must lie between 0 and 1.")

  md <- .baf_population_draws(fit, factor)
  cmb <- utils::combn(colnames(md), 2, simplify = FALSE)
  alpha <- (1 - level) / 2
  all_draws <- list()

  ans <- lapply(cmb, function(pair) {
    x <- md[, pair[1]] - md[, pair[2]]
    lab <- .baf_effect_label(pair[1], pair[2])
    all_draws[[lab]] <<- x
    q <- stats::quantile(x, c(alpha, 0.5, 1 - alpha), names = FALSE)
    data.frame(
      contrast = lab,
      level_a = pair[1],
      level_b = pair[2],
      mean = mean(x),
      median = q[2],
      sd = stats::sd(x),
      lower = q[1],
      upper = q[3],
      p_a_gt_b = mean(x > 0),
      p_a_lt_b = mean(x < 0),
      pd = max(mean(x > 0), mean(x < 0)),
      rope_pct = if (is.null(rope)) NA_real_ else mean(x >= rope[1] & x <= rope[2]),
      p_abs_gt_meaningful = if (is.null(meaningful)) NA_real_ else mean(abs(x) > meaningful),
      p_gt_meaningful = if (is.null(meaningful)) NA_real_ else mean(x > meaningful),
      p_lt_minus_meaningful = if (is.null(meaningful)) NA_real_ else mean(x < -meaningful),
      stringsAsFactors = FALSE
    )
  })
  out <- do.call(rbind, ans)
  rownames(out) <- NULL
  attr(out, "rope") <- rope
  attr(out, "meaningful") <- meaningful
  attr(out, "population") <- population
  attr(out, "factor") <- factor
  if (isTRUE(keep_draws)) attr(out, "draws") <- all_draws
  out
}

#' Evaluate a directional posterior hypothesis for a model parameter
#'
#' @param fit A `bayes_fit`.
#' @param parameter Exact posterior parameter name.
#' @param value Reference value.
#' @param direction `"greater"` or `"less"`.
#' @return A one-row data frame.
#' @export
#' @examples
#' # Example 1: inspect names first
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                draws = 500)
#' names1 <- bayes_summary(f)$parameter
#' names1
#'
#' # Example 2: probability that a treatment coefficient is positive
#' p <- setdiff(names1, c("(Intercept)", "sigma"))[1]
#' bayes_hypothesis(f, p, value = 0, direction = "greater")
#'
#' # Example 3: probability that the same coefficient is below 0.5
#' bayes_hypothesis(f, p, value = 0.5, direction = "less")
bayes_hypothesis <- function(fit, parameter, value = 0,
                             direction = c("greater", "less")) {
  direction <- match.arg(direction)
  dr <- .baf_parameter_draws(fit)
  if (!parameter %in% colnames(dr)) {
    .baf_stop("Unknown parameter. Available parameters include: ",
              paste(utils::head(colnames(dr), 20), collapse = ", "))
  }
  x <- dr[, parameter]
  prob <- if (direction == "greater") mean(x > value) else mean(x < value)
  data.frame(
    parameter = parameter,
    reference = value,
    direction = direction,
    posterior_probability = prob,
    stringsAsFactors = FALSE
  )
}
