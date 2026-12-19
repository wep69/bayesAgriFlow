#' Specify priors for bayesAgriFlow
#'
#' Version 1.1.0 provides transparent regularizing defaults for posterior
#' estimation. These defaults are not universal scientific priors. Users should
#' inspect prior predictive behavior and replace them when domain knowledge is
#' available. Bayes-factor backends may use their own proper default priors,
#' which are reported separately.
#'
#' @param strategy `"regularizing"`, `"skeptical"`, `"weak"`, or `"custom"`.
#' @param coefficient_scale Scale multiplier for non-intercept Gaussian
#'   coefficients in the native engine, relative to residual scale.
#' @param intercept_scale Scale multiplier for the intercept.
#' @param sigma_shape Shape of the inverse-gamma prior on residual variance in
#'   the native engine.
#' @param sigma_scale Scale/rate parameter used for the inverse-gamma prior.
#' @param brms_prior Optional explicit `brms` prior object or vector.
#' @param native_center Optional fixed intercept prior mean for the native engine.
#'   Defaults to the observed response mean.
#' @param native_reference_sd Optional fixed positive reference scale for the
#'   native residual-variance prior. Defaults to the observed response SD.
#' @return A `bayes_prior` object.
#' @export
#' @examples
#' # Example 1: regularizing prior
#' bayes_prior()
#' # Example 2: more skeptical coefficient prior
#' bayes_prior("skeptical")
#' # Example 3: custom prior scales
#' bayes_prior("custom", coefficient_scale = 1.5, intercept_scale = 4,
#'             sigma_shape = 3, sigma_scale = 1)
bayes_prior <- function(strategy = c("regularizing", "skeptical", "weak", "custom"),
                        coefficient_scale = NULL, intercept_scale = NULL,
                        sigma_shape = 2, sigma_scale = 1,
                        brms_prior = NULL, native_center = NULL, native_reference_sd = NULL) {
  strategy <- match.arg(strategy)
  defaults <- switch(strategy,
    regularizing = c(coef = 2.5, int = 5),
    skeptical = c(coef = 1.0, int = 3),
    weak = c(coef = 5.0, int = 10),
    custom = c(coef = 2.5, int = 5)
  )
  if (is.null(coefficient_scale)) coefficient_scale <- defaults[["coef"]]
  if (is.null(intercept_scale)) intercept_scale <- defaults[["int"]]
  vals <- c(coefficient_scale, intercept_scale, sigma_shape, sigma_scale)
  if (any(!is.finite(vals)) || any(vals <= 0)) .baf_stop("Prior scale parameters must be positive and finite.")

  if (!is.null(native_center) && (!is.numeric(native_center) ||
      length(native_center)!=1L || !is.finite(native_center)))
    .baf_stop("native_center must be a finite scalar.")
  if (!is.null(native_reference_sd) && (!is.numeric(native_reference_sd) ||
      length(native_reference_sd)!=1L || !is.finite(native_reference_sd) ||
      native_reference_sd<=0)) .baf_stop("native_reference_sd must be positive and finite.")
  out <- list(
    strategy = strategy,
    coefficient_scale = coefficient_scale,
    intercept_scale = intercept_scale,
    sigma_shape = sigma_shape,
    sigma_scale = sigma_scale,
    brms_prior = brms_prior,
    native_center = native_center,
    native_reference_sd = native_reference_sd
  )
  class(out) <- "bayes_prior"
  out
}

#' @export
print.bayes_prior <- function(x, ...) {
  cat("<bayes_prior>\n")
  cat("  Strategy: ", x$strategy, "\n", sep = "")
  cat("  Coefficient scale: ", x$coefficient_scale, "\n", sep = "")
  cat("  Intercept scale: ", x$intercept_scale, "\n", sep = "")
  cat("  Residual-variance prior: Inv-Gamma(shape=", x$sigma_shape,
      ", scale=", x$sigma_scale, ")\n", sep = "")
  if (!is.null(x$brms_prior)) cat("  Explicit brms prior supplied.\n")
  invisible(x)
}

#' Generate prior predictive simulations
#'
#' Prior predictive simulation is a model check, not an inferential result. The
#' native implementation uses the design matrix and response scale so users can
#' detect scientifically implausible prior predictions before fitting.
#'
#' @param design A `bayes_design`.
#' @param prior A `bayes_prior`.
#' @param draws Number of prior predictive draws.
#' @param seed Random seed.
#' @return A list with simulated summaries and optional draw matrix.
#' @export
#' @examples
#' # Example 1: CRD prior predictive check
#' d <- bayes_teaching_data("crd")
#' des <- bayes_crd(d, "yield", "treatment")
#' pp <- bayes_prior_predictive(des, bayes_prior(), draws = 50)
#' pp$summary
#'
#' # Example 2: skeptical prior
#' bayes_prior_predictive(des, bayes_prior("skeptical"), draws = 30)$summary
#'
#' # Example 3: RCBD prior predictive check
#' d2 <- bayes_teaching_data("rcbd")
#' des2 <- bayes_rcbd(d2, "yield", "cultivar", "block")
#' bayes_prior_predictive(des2, bayes_prior(), draws = 30)$summary
bayes_prior_predictive <- function(design, prior = bayes_prior(), draws = 200,
                                   seed = 20260824) {
  if (!inherits(design, "bayes_design")) .baf_stop("'design' must be a bayes_design.")
  if (!inherits(prior, "bayes_prior")) .baf_stop("'prior' must be a bayes_prior.")
  native_supported <- c("crd", "rcbd", "latin_square", "factorial", "regression",
                        "polynomial", "ancova", "qual_quant", "rsm", "rsm_pseudo")
  if (!design$type %in% native_supported || design$family != "gaussian" || !is.null(design$roles$residual_group)) {
    .baf_stop("Use the exact brms prior-predictive path for hierarchical, heterogeneous, or non-Gaussian models; the native simulator represents Gaussian fixed-design teaching models only.")
  }
  if (draws < 2) .baf_stop("'draws' must be at least 2.")
  set.seed(seed)
  f <- .baf_design_formula(design, hierarchical = FALSE)
  X <- .baf_model_matrix(f, design$data)
  y <- design$data[[design$response]]
  sy <- .baf_make_response_sd(y)
  center <- prior$native_center %||% mean(y, na.rm = TRUE)
  ref_sd <- prior$native_reference_sd %||% sy
  p <- ncol(X)
  # Match the native conjugate model: beta | sigma^2 is Normal with
  # coefficient-scale multipliers expressed relative to residual sigma.
  scales <- rep(prior$coefficient_scale, p)
  if ("(Intercept)" %in% colnames(X)) {
    scales[colnames(X) == "(Intercept)"] <- prior$intercept_scale
  }
  sigma2 <- 1 / stats::rgamma(
    draws,
    shape = prior$sigma_shape,
    rate = prior$sigma_scale * ref_sd^2
  )
  beta <- matrix(stats::rnorm(draws * p), nrow = draws, ncol = p)
  beta <- beta * (sqrt(sigma2) %o% scales)
  if ("(Intercept)" %in% colnames(X)) {
    beta[, colnames(X) == "(Intercept)"] <-
      beta[, colnames(X) == "(Intercept)"] + center
  }
  eta <- beta %*% t(X)
  noise <- matrix(stats::rnorm(draws * nrow(X)), nrow = draws) * sqrt(sigma2)
  yrep <- eta + noise
  out <- list(
    summary = data.frame(
      statistic = c("minimum", "median", "maximum", "mean_sd"),
      value = c(min(yrep), stats::median(yrep), max(yrep),
                mean(apply(yrep, 1, stats::sd)))
    ),
    draws = yrep,
    seed = seed,
    design = design,
    prior = prior
  )
  class(out) <- "bayes_prior_predictive"
  out
}

#' Assess prior-scale sensitivity for the native engine
#'
#' @param design A `bayes_design` supported by the native engine.
#' @param coefficient_scales Numeric vector of prior scales.
#' @param draws Posterior draws per fit.
#' @param seed Random seed.
#' @return A data frame of posterior coefficient summaries across prior scales.
#' @export
#' @examples
#' # Example 1: treatment experiment
#' des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
#' bayes_prior_sensitivity(des, c(1, 2.5, 5), draws = 300)
#'
#' # Example 2: blocked experiment
#' des2 <- bayes_rcbd(bayes_teaching_data("rcbd"), "yield", "cultivar", "block")
#' head(bayes_prior_sensitivity(des2, c(1, 2.5), draws = 200))
#'
#' # Example 3: factorial experiment
#' des3 <- bayes_factorial(bayes_teaching_data("factorial"), "yield",
#'                         c("cultivar", "fertilizer"), "block")
#' head(bayes_prior_sensitivity(des3, c(1, 3), draws = 200))
bayes_prior_sensitivity <- function(design, coefficient_scales = c(1, 2.5, 5),
                                    draws = 1000, seed = 20260824) {
  native_supported <- c("crd", "rcbd", "latin_square", "factorial", "regression",
                        "polynomial", "ancova", "qual_quant", "rsm", "rsm_pseudo")
  if (!design$type %in% native_supported || design$family != "gaussian" || !is.null(design$roles$residual_group)) {
    .baf_stop("Native prior sensitivity is available only for Gaussian fixed-design teaching models.")
  }
  ans <- lapply(seq_along(coefficient_scales), function(i) {
    pr <- bayes_prior("custom", coefficient_scale = coefficient_scales[i])
    fit <- bayes_fit(design, engine = "native", prior = pr, draws = draws,
                     seed = seed + i - 1L)
    sm <- bayes_summary(fit)
    sm$coefficient_scale <- coefficient_scales[i]
    sm
  })
  do.call(rbind, ans)
}
