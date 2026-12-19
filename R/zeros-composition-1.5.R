#' Fit a two-part (zero-inflated or hurdle) model via brms
#'
#' Orchestrates the brms families `zero_inflated_negbinomial`,
#' `hurdle_negbinomial`, `hurdle_gamma`, `zero_inflated_poisson` and
#' `hurdle_poisson` with separate formulas for the zero part and the
#' positive part. The backend is explicit: brms/CmdStan must be
#' installed by the user (Suggests); nothing is installed silently.
#'
#' @param data Data frame.
#' @param response Response column name.
#' @param fixed One-sided formula for the positive/count part.
#' @param zero_fixed One-sided formula for the zero part.
#' @param family Two-part family name.
#' @param group Optional grouping column for a random intercept.
#' @param draws Posterior draws (total, across chains).
#' @param seed Seed.
#' @param ... Passed to `brms::brm()`.
#' @return A `bayes_two_part_fit` wrapping the brms fit.
#' @export
#' @examples
#' # Example 1: hurdle pest counts (requires brms + CmdStan)
#' if (requireNamespace("brms", quietly = TRUE) &&
#'     requireNamespace("cmdstanr", quietly = TRUE)) {
#'   d <- bayes_teaching_data("two_part")
#'   f <- bayes_fit_two_part(d, "pests", ~ treatment, ~ treatment,
#'                           family = "hurdle_negbinomial", draws = 1000)
#'   bayes_estimand_two_part(f, data.frame(treatment = "chemical"))
#' }
#'
#' # Example 2: zero-inflated variant declaration (no fit without backend)
#' bayes_two_part_families()
#'
#' # Example 3: the estimand layer works on predictive draws directly
#' set.seed(1); yrep <- matrix(rnbinom(2000, size = 2, mu = 5), ncol = 1)
#' yrep[sample(length(yrep), 600)] <- 0
#' bayes_estimand_two_part(yrep)
bayes_fit_two_part <- function(data, response, fixed, zero_fixed = ~1,
                               family = c("hurdle_negbinomial",
                                          "zero_inflated_negbinomial",
                                          "hurdle_gamma",
                                          "hurdle_poisson",
                                          "zero_inflated_poisson"),
                               group = NULL, draws = 2000, seed = 1, ...) {
  family <- match.arg(family)
  .baf_require("brms", "to fit two-part models")
  .baf_require("cmdstanr", "as the Stan backend for two-part models")
  rhs <- function(f) paste(deparse(f[[2]]), collapse = "")
  main <- paste(response, "~", rhs(fixed),
                if (!is.null(group)) paste0(" + (1|", group, ")"))
  dpar <- if (grepl("^hurdle", family)) "hu" else "zi"
  bf <- brms::bf(stats::as.formula(main),
                 stats::as.formula(paste(dpar, "~", rhs(zero_fixed))))
  fam <- switch(family,
    hurdle_negbinomial = brms::hurdle_negbinomial(),
    zero_inflated_negbinomial = brms::zero_inflated_negbinomial(),
    hurdle_gamma = brms::hurdle_gamma(),
    hurdle_poisson = brms::hurdle_poisson(),
    zero_inflated_poisson = brms::zero_inflated_poisson())
  fit <- brms::brm(bf, data = data, family = fam, chains = 2,
                   iter = draws, seed = seed, backend = "cmdstanr",
                   refresh = 0, ...)
  out <- list(fit = fit, family = family, response = response,
              data = data)
  .baf150_new(out, "bayes_two_part_fit", "estimation",
    paste("Hurdle zeros are all structural (the positive part cannot",
          "produce zeros); zero-inflated zeros mix structural and",
          "sampling zeros. The two are not interchangeable."))
}

#' Two-part families supported by the 1.5.0 module
#' @return Character vector of family names.
#' @export
#' @examples
#' # Example 1: list families
#' bayes_two_part_families()
#' # Example 2: hurdle subset
#' grep("^hurdle", bayes_two_part_families(), value = TRUE)
#' # Example 3: zero-inflated subset
#' grep("^zero", bayes_two_part_families(), value = TRUE)
bayes_two_part_families <- function() {
  c("hurdle_negbinomial", "zero_inflated_negbinomial", "hurdle_gamma",
    "hurdle_poisson", "zero_inflated_poisson")
}

#' Two-part estimands: P(zero), positive mean and marginal mean
#'
#' The decision-relevant quantities of a two-part model are never the
#' logit coefficients alone. For each profile this returns the
#' posterior of P(y = 0), the mean given y > 0 and the marginal mean,
#' computed from posterior predictive draws. Accepts a
#' `bayes_two_part_fit` (with `newdata` profiles) or a matrix of
#' predictive draws (draws x profiles).
#'
#' @param x A `bayes_two_part_fit` or a numeric matrix of predictive draws.
#' @param newdata Profiles for a brms-backed fit.
#' @param prob Interval probability.
#' @return A `bayes_estimand150` object with a summary table.
#' @export
#' @examples
#' # Example 1: predictive draws with structural zeros
#' set.seed(2); yrep <- matrix(rnbinom(4000, 2, mu = 8), ncol = 1)
#' yrep[sample(length(yrep), 1600)] <- 0
#' bayes_estimand_two_part(yrep)
#'
#' # Example 2: two profiles side by side
#' set.seed(3)
#' a <- rnbinom(2000, 2, mu = 12); b <- rnbinom(2000, 2, mu = 6)
#' b[sample(2000, 900)] <- 0
#' bayes_estimand_two_part(cbind(control = a, treated = b))
#'
#' # Example 3: no zeros at all (limitation case: P(zero) collapses)
#' set.seed(4); bayes_estimand_two_part(matrix(rpois(2000, 5) + 1, ncol = 1))
bayes_estimand_two_part <- function(x, newdata = NULL, prob = 0.95) {
  if (inherits(x, "bayes_two_part_fit")) {
    .baf_require("brms", "for posterior expected-value draws")
    if (is.null(newdata)) .baf_stop("'newdata' profiles are required for a fitted model.")
    dpar <- if (grepl("^hurdle", x$family)) "hu" else "zi"
    p_zero <- brms::posterior_epred(x$fit, newdata = newdata, dpar = dpar)
    marginal <- brms::posterior_epred(x$fit, newdata = newdata)
    profiles <- apply(newdata, 1, paste, collapse = "/")
    draws_list <- list()
    for (j in seq_len(ncol(marginal))) {
      draws_list[[paste0(profiles[j], ": P(zero)")]] <- p_zero[, j]
      draws_list[[paste0(profiles[j], ": positive mean")]] <-
        marginal[, j] / pmax(1 - p_zero[, j], 1e-9)
      draws_list[[paste0(profiles[j], ": marginal mean")]] <- marginal[, j]
    }
    out <- list(table = .baf150_table(draws_list, prob),
                n_draws = nrow(marginal))
    return(.baf150_new(out, "bayes_two_part_estimand", "estimation",
      paste("Parameter-draw estimands: P(zero) is the hurdle/zero-",
            "inflation probability, positive mean conditions on y > 0,",
            "marginal mean is their product.")))
  } else if (is.matrix(x) && is.numeric(x)) {
    yrep <- x
    if (is.null(colnames(yrep))) colnames(yrep) <- paste0("profile", seq_len(ncol(yrep)))
  } else {
    .baf_stop("'x' must be a bayes_two_part_fit or a matrix of predictive draws.")
  }
  draws_list <- list()
  for (j in seq_len(ncol(yrep))) {
    v <- yrep[, j]
    nm <- colnames(yrep)[j]
    # Per-draw quantities need replication within a draw; with one
    # predictive value per draw we summarise the predictive
    # distribution itself and label it as such.
    draws_list[[paste0(nm, ": P(zero)")]] <- as.numeric(v == 0)
    draws_list[[paste0(nm, ": marginal mean")]] <- v
    pos <- v[v > 0]
    draws_list[[paste0(nm, ": positive mean")]] <-
      if (length(pos)) pos else rep(NA_real_, length(v))
  }
  tab <- .baf150_table(draws_list, prob)
  out <- list(table = tab, n_draws = nrow(yrep))
  .baf150_new(out, "bayes_two_part_estimand", "estimation",
    paste("Computed from posterior predictive draws (one value per",
          "draw and profile): P(zero) is a predictive proportion,",
          "not the structural zero probability parameter."))
}

#' Declare a composition design (counts with a fixed total)
#'
#' @param data Data frame with count columns.
#' @param counts Character vector of count column names (categories).
#' @param group Optional grouping column (e.g. treatment).
#' @return A `bayes_composition_design`.
#' @export
#' @examples
#' # Example 1: weed species composition by treatment
#' d <- bayes_teaching_data("composition")
#' bayes_design_composition(d, c("grass", "broadleaf", "sedge"), "treatment")
#'
#' # Example 2: pooled composition (no group)
#' bayes_design_composition(d, c("grass", "broadleaf", "sedge"))
#'
#' # Example 3: validation catches negative counts
#' try(bayes_design_composition(transform(d, grass = -1),
#'                              c("grass", "broadleaf", "sedge")))
bayes_design_composition <- function(data, counts, group = NULL) {
  if (!is.data.frame(data)) .baf_stop("'data' must be a data frame.")
  if (!all(counts %in% names(data))) .baf_stop("Count columns not found in 'data'.")
  m <- as.matrix(data[, counts, drop = FALSE])
  if (anyNA(m) || any(m < 0)) .baf_stop("Counts must be non-negative and complete.")
  if (any(rowSums(m) == 0)) .baf_stop("Rows with zero total carry no composition information.")
  out <- list(data = data, counts = counts, group = group,
              totals = rowSums(m))
  .baf150_new(out, "bayes_composition_design", "estimation",
    paste("Negative correlation between category counts is an artefact",
          "of the fixed total, not biological antagonism."))
}

#' Composition estimands under a Dirichlet-multinomial posterior
#'
#' Conjugate Dirichlet posterior per group (base R), with a
#' method-of-moments overdispersion estimate. Returns the posterior
#' mean composition, intervals and P(category is dominant). For a
#' full beta-binomial / Dirichlet-multinomial regression with
#' covariates, use brms families `beta_binomial` /
#' `dirichlet_multinomial` through the explicit backend route; this
#' estimand layer is the design-based summary.
#'
#' @param design A `bayes_composition_design`.
#' @param prior_alpha Symmetric Dirichlet prior concentration per category.
#' @param draws Posterior draws.
#' @param seed Seed.
#' @param prob Interval probability.
#' @return A `bayes_estimand150` object.
#' @export
#' @examples
#' # Example 1: composition by treatment
#' d <- bayes_teaching_data("composition")
#' des <- bayes_design_composition(d, c("grass", "broadleaf", "sedge"),
#'                                 "treatment")
#' bayes_estimand_composition(des)
#'
#' # Example 2: stronger prior shrinks towards uniformity
#' bayes_estimand_composition(des, prior_alpha = 10)
#'
#' # Example 3: pooled
#' bayes_estimand_composition(
#'   bayes_design_composition(d, c("grass", "broadleaf", "sedge")))
bayes_estimand_composition <- function(design, prior_alpha = 1,
                                       draws = 4000, seed = 1,
                                       prob = 0.95) {
  if (!inherits(design, "bayes_composition_design"))
    .baf_stop("'design' must be a bayes_composition_design.")
  set.seed(seed)
  groups <- if (is.null(design$group)) list(all = seq_len(nrow(design$data)))
            else split(seq_len(nrow(design$data)), design$data[[design$group]])
  draws_list <- list(); dominant <- list()
  for (g in names(groups)) {
    idx <- groups[[g]]
    m <- as.matrix(design$data[idx, design$counts, drop = FALSE])
    tot <- colSums(m)
    # Overdispersion inflation: Pearson phi deflates the effective
    # Dirichlet concentration so intervals reflect plot-level variation.
    pi_hat <- tot / sum(tot)
    expected <- outer(rowSums(m), pi_hat)
    phi <- if (length(idx) > 1)
      max(1, sum((m - expected)^2 / pmax(expected, 1e-9)) /
            ((length(idx) - 1) * (length(tot) - 1))) else 1
    alpha <- (tot + prior_alpha) / phi
    sims <- matrix(stats::rgamma(draws * length(alpha),
                                 shape = rep(alpha, each = draws)),
                   nrow = draws)
    sims <- sims / rowSums(sims)
    colnames(sims) <- design$counts
    for (k in design$counts)
      draws_list[[paste0(g, ": ", k)]] <- sims[, k]
    dom <- design$counts[max.col(sims)]
    dominant[[g]] <- table(factor(dom, levels = design$counts)) / draws
  }
  out <- list(table = .baf150_table(draws_list, prob),
              p_dominant = dominant)
  .baf150_new(out, "bayes_composition_estimand", "estimation",
    paste("Dirichlet posterior on pooled counts per group with",
          "Pearson overdispersion inflation of the concentration;",
          "covariate regression needs brms dirichlet_multinomial."))
}

#' Yield-risk quantile estimands from predictive draws
#'
#' Quantiles and shortfall probabilities derived from the posterior
#' predictive distribution of a validated distributional model. This
#' deliberately avoids fitting an asymmetric-Laplace quantile model,
#' whose naive credible intervals can have poor coverage (Ji, 2024).
#'
#' @param draws Numeric vector or matrix (draws x profiles) of
#'   posterior predictive yield.
#' @param tau Quantile levels.
#' @param threshold Optional shortfall threshold in yield units.
#' @return A `bayes_estimand150` object.
#' @export
#' @examples
#' # Example 1: risk quantiles for one profile
#' set.seed(5); y <- rnorm(4000, 7, 1.2)
#' bayes_estimand_yield_quantile(y, threshold = 5)
#'
#' # Example 2: two cultivars, same mean, different risk
#' set.seed(6)
#' bayes_estimand_yield_quantile(
#'   cbind(stable = rnorm(4000, 7, .6), risky = rnorm(4000, 7, 1.8)),
#'   threshold = 5)
#'
#' # Example 3: lower tail only
#' bayes_estimand_yield_quantile(y, tau = c(.05, .1))
bayes_estimand_yield_quantile <- function(draws, tau = c(.1, .25, .5, .75, .9),
                                          threshold = NULL) {
  if (is.numeric(draws) && is.null(dim(draws))) draws <- matrix(draws, ncol = 1)
  if (!is.matrix(draws)) .baf_stop("'draws' must be a numeric vector or matrix.")
  if (is.null(colnames(draws))) colnames(draws) <- paste0("profile", seq_len(ncol(draws)))
  rows <- list()
  for (j in seq_len(ncol(draws))) {
    v <- draws[, j]
    q <- stats::quantile(v, tau)
    rows[[length(rows) + 1]] <- data.frame(
      profile = colnames(draws)[j], tau = tau, quantile = unname(q),
      stringsAsFactors = FALSE)
    if (!is.null(threshold))
      rows[[length(rows) + 1]] <- data.frame(
        profile = colnames(draws)[j], tau = NA_real_,
        quantile = mean(v < threshold), stringsAsFactors = FALSE)
  }
  tab <- do.call(rbind, rows)
  if (!is.null(threshold))
    tab$estimand <- ifelse(is.na(tab$tau),
                           paste0("P(yield < ", threshold, ")"),
                           paste0("q", tab$tau))
  out <- list(table = tab)
  .baf150_new(out, "bayes_yield_quantile_estimand", "prediction",
    paste("Quantiles of the predictive distribution, not parameters of",
          "a quantile regression; they inherit the parent model's",
          "assumptions."))
}
