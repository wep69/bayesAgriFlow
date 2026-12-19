#' Elicit a prior by quantile matching (base R)
#'
#' Matches a two-parameter family to two expert quantiles. This is the
#' base-R route; the SHELF package (Suggests) offers interactive
#' elicitation and pooling when installed, and is never activated
#' silently.
#'
#' @param quantiles Named numeric vector of two quantiles, e.g.
#'   `c("0.25" = 4, "0.75" = 8)`.
#' @param family Prior family.
#' @return A `bayes_prior_elicited` object with parameters and a
#'   quantile check table.
#' @export
#' @examples
#' # Example 1: normal prior for a yield effect from quartiles
#' bayes_prior_elicit(c("0.25" = 0.2, "0.75" = 0.8), "normal")
#'
#' # Example 2: lognormal prior for a positive rate
#' bayes_prior_elicit(c("0.1" = 2, "0.9" = 9), "lognormal")
#'
#' # Example 3: beta prior for a control proportion
#' bayes_prior_elicit(c("0.25" = 0.6, "0.75" = 0.85), "beta")
bayes_prior_elicit <- function(quantiles,
                               family = c("normal", "lognormal",
                                          "gamma", "beta")) {
  family <- match.arg(family)
  if (length(quantiles) != 2 || is.null(names(quantiles)))
    .baf_stop("'quantiles' must be a named vector of two quantiles.")
  p <- as.numeric(names(quantiles)); q <- as.numeric(quantiles)
  if (any(p <= 0 | p >= 1) || p[1] >= p[2] || q[1] >= q[2])
    .baf_stop("Quantiles must be increasing in both probability and value.")
  z <- stats::qnorm(p)
  pars <- switch(family,
    normal = {
      sd <- (q[2] - q[1]) / (z[2] - z[1])
      c(mean = q[1] - z[1] * sd, sd = sd)
    },
    lognormal = {
      if (any(q <= 0)) .baf_stop("Lognormal quantiles must be positive.")
      sd <- (log(q[2]) - log(q[1])) / (z[2] - z[1])
      c(meanlog = log(q[1]) - z[1] * sd, sdlog = sd)
    },
    gamma = {
      obj <- function(th) {
        sum((stats::qgamma(p, shape = exp(th[1]), rate = exp(th[2])) - q)^2)
      }
      o <- stats::optim(c(0, 0), obj)
      c(shape = exp(o$par[1]), rate = exp(o$par[2]))
    },
    beta = {
      if (any(q <= 0 | q >= 1)) .baf_stop("Beta quantiles must lie in (0, 1).")
      obj <- function(th) {
        sum((stats::qbeta(p, exp(th[1]), exp(th[2])) - q)^2)
      }
      o <- stats::optim(c(0, 0), obj)
      c(shape1 = exp(o$par[1]), shape2 = exp(o$par[2]))
    })
  fitted <- switch(family,
    normal = stats::qnorm(p, pars[["mean"]], pars[["sd"]]),
    lognormal = stats::qlnorm(p, pars[["meanlog"]], pars[["sdlog"]]),
    gamma = stats::qgamma(p, pars[["shape"]], pars[["rate"]]),
    beta = stats::qbeta(p, pars[["shape1"]], pars[["shape2"]]))
  out <- list(family = family, parameters = pars,
              table = data.frame(prob = p, elicited = q,
                                 fitted = fitted))
  .baf150_new(out, "bayes_prior_elicited", "estimation",
    paste("Two quantiles identify two parameters exactly; they do not",
          "validate the family shape in the tails. Check prior",
          "predictive draws before use."))
}

#' Linear pooling of elicited priors
#'
#' @param priors List of `bayes_prior_elicited` objects of one family,
#'   or a list of parameter vectors.
#' @param weights Pooling weights (normalised internally).
#' @param draws Monte Carlo draws from the pooled mixture.
#' @param seed Seed.
#' @return A `bayes_estimand150` object with pooled quantiles.
#' @export
#' @examples
#' # Example 1: pool two experts on a yield effect
#' a <- bayes_prior_elicit(c("0.25" = 0.2, "0.75" = 0.8), "normal")
#' b <- bayes_prior_elicit(c("0.25" = 0.0, "0.75" = 0.5), "normal")
#' bayes_prior_pool(list(a, b))
#'
#' # Example 2: unequal weights
#' bayes_prior_pool(list(a, b), weights = c(3, 1))
#'
#' # Example 3: disagreement widens the pooled prior (limitation case)
#' c2 <- bayes_prior_elicit(c("0.25" = 1.5, "0.75" = 2.0), "normal")
#' bayes_prior_pool(list(a, c2))
bayes_prior_pool <- function(priors, weights = NULL, draws = 20000,
                             seed = 1) {
  if (!is.list(priors) || length(priors) < 2)
    .baf_stop("'priors' must be a list of at least two elicited priors.")
  fams <- vapply(priors, function(x) x$family, character(1))
  if (length(unique(fams)) > 1)
    .baf_stop("Pooling requires a single prior family.")
  if (is.null(weights)) weights <- rep(1, length(priors))
  weights <- weights / sum(weights)
  set.seed(seed)
  comp <- sample(seq_along(priors), draws, replace = TRUE, prob = weights)
  sims <- numeric(draws)
  for (i in seq_along(priors)) {
    idx <- comp == i; n <- sum(idx); par <- priors[[i]]$parameters
    sims[idx] <- switch(fams[1],
      normal = stats::rnorm(n, par[["mean"]], par[["sd"]]),
      lognormal = stats::rlnorm(n, par[["meanlog"]], par[["sdlog"]]),
      gamma = stats::rgamma(n, par[["shape"]], par[["rate"]]),
      beta = stats::rbeta(n, par[["shape1"]], par[["shape2"]]))
  }
  qs <- stats::quantile(sims, c(.05, .25, .5, .75, .95))
  out <- list(table = data.frame(prob = as.numeric(sub("%", "", names(qs))) / 100,
                                 quantile = unname(qs)),
              weights = weights, draws = sims)
  .baf150_new(out, "bayes_prior_pooled", "estimation",
    paste("Linear pooling preserves disagreement as extra width; it",
          "does not resolve it. Report individual priors alongside."))
}

#' Prior-data conflict and sensitivity check (base R)
#'
#' Compares prior and posterior draws: standardised mean shift,
#' overlap coefficient and the posterior mass outside the prior 95%
#' interval. When the `priorsense` package is installed, its
#' power-scaling diagnostics (Kallioinen et al., 2024) are the
#' reference route; this base-R check is the always-available screen
#' and never activates priorsense silently.
#'
#' @param prior_draws Numeric vector of prior draws.
#' @param posterior_draws Numeric vector of posterior draws.
#' @return A `bayes_estimand150` object with the conflict table.
#' @export
#' @examples
#' # Example 1: compatible prior and posterior
#' set.seed(1)
#' bayes_check_prior_conflict(rnorm(4000, 0, 1), rnorm(4000, .3, .4))
#'
#' # Example 2: conflicting prior (posterior far in the prior tail)
#' set.seed(2)
#' bayes_check_prior_conflict(rnorm(4000, 0, .3), rnorm(4000, 2, .3))
#'
#' # Example 3: uninformative prior, likelihood dominates
#' set.seed(3)
#' bayes_check_prior_conflict(rnorm(4000, 0, 10), rnorm(4000, .5, .2))
bayes_check_prior_conflict <- function(prior_draws, posterior_draws) {
  if (!is.numeric(prior_draws) || !is.numeric(posterior_draws))
    .baf_stop("Draws must be numeric vectors.")
  grid <- seq(min(prior_draws, posterior_draws),
              max(prior_draws, posterior_draws), length.out = 512)
  d1 <- stats::density(prior_draws, n = 512, from = grid[1], to = grid[512])$y
  d2 <- stats::density(posterior_draws, n = 512, from = grid[1], to = grid[512])$y
  dx <- grid[2] - grid[1]
  overlap <- sum(pmin(d1, d2)) * dx
  prior_ci <- stats::quantile(prior_draws, c(.025, .975))
  outside <- mean(posterior_draws < prior_ci[1] |
                  posterior_draws > prior_ci[2])
  shift <- (mean(posterior_draws) - mean(prior_draws)) /
    sqrt(stats::var(prior_draws) + stats::var(posterior_draws))
  tab <- data.frame(
    statistic = c("standardised_shift", "overlap", "posterior_outside_prior95"),
    value = c(shift, overlap, outside), stringsAsFactors = FALSE)
  verdict <- if (outside > 0.5 || abs(shift) > 1) "conflict suspected"
             else if (outside > 0.2) "moderate tension" else "compatible"
  out <- list(table = tab, verdict = verdict,
              priorsense_available =
                requireNamespace("priorsense", quietly = TRUE))
  .baf150_new(out, "bayes_prior_conflict", "evidence",
    paste("Screening diagnostic on marginal draws. For power-scaling",
          "sensitivity of the joint posterior, use priorsense when",
          "installed; report conclusions under sceptical/weak/",
          "informative priors."))
}

#' Targeted posterior predictive check
#'
#' Checks statistics tied to the estimand (zero proportion, quantiles,
#' maximum, block means) rather than a generic discrepancy. Returns
#' Bayesian predictive p-values per statistic; values near 0 or 1 flag
#' misfit in that specific aspect.
#'
#' @param y Observed response vector.
#' @param yrep Matrix of replicated responses (draws x observations).
#' @param stats Statistics to check.
#' @param group Optional grouping vector for group-mean checks.
#' @return A `bayes_estimand150` object.
#' @export
#' @examples
#' # Example 1: zero proportion check catches a missing hurdle part
#' set.seed(1); y <- rpois(80, 3); y[sample(80, 30)] <- 0
#' yrep <- matrix(rpois(2000 * 80, 2), nrow = 2000)
#' bayes_check_ppc_targeted(y, yrep, stats = "zero_prop")
#'
#' # Example 2: well-specified replicates pass
#' set.seed(2); y2 <- rnorm(60, 7, 1)
#' bayes_check_ppc_targeted(y2, matrix(rnorm(2000 * 60, 7, 1), nrow = 2000))
#'
#' # Example 3: group means
#' set.seed(3); g <- rep(c("A", "B"), each = 30)
#' y3 <- rnorm(60, ifelse(g == "A", 6, 8), 1)
#' bayes_check_ppc_targeted(y3, matrix(rnorm(2000 * 60, 7, 1), nrow = 2000),
#'                          stats = "group_means", group = g)
bayes_check_ppc_targeted <- function(y, yrep,
                                     stats = c("zero_prop", "mean", "sd",
                                               "q10", "q90", "max"),
                                     group = NULL) {
  stats <- match.arg(stats, c("zero_prop", "mean", "sd", "q10", "q90",
                              "max", "group_means"), several.ok = TRUE)
  if (!is.matrix(yrep) || ncol(yrep) != length(y))
    .baf_stop("'yrep' must be a draws x observations matrix matching 'y'.")
  funs <- list(
    zero_prop = function(v) mean(v == 0),
    mean = mean, sd = stats::sd,
    q10 = function(v) unname(stats::quantile(v, .1)),
    q90 = function(v) unname(stats::quantile(v, .9)),
    max = max)
  rows <- list()
  for (s in setdiff(stats, "group_means")) {
    obs <- funs[[s]](y)
    repv <- apply(yrep, 1, funs[[s]])
    rows[[length(rows) + 1]] <- data.frame(
      statistic = s, observed = obs,
      replicated_median = stats::median(repv),
      p_bayes = mean(repv >= obs), stringsAsFactors = FALSE)
  }
  if ("group_means" %in% stats) {
    if (is.null(group)) .baf_stop("'group' is required for group_means.")
    for (g in unique(group)) {
      idx <- group == g
      obs <- mean(y[idx])
      repv <- rowMeans(yrep[, idx, drop = FALSE])
      rows[[length(rows) + 1]] <- data.frame(
        statistic = paste0("mean[", g, "]"), observed = obs,
        replicated_median = stats::median(repv),
        p_bayes = mean(repv >= obs), stringsAsFactors = FALSE)
    }
  }
  out <- list(table = do.call(rbind, rows))
  .baf150_new(out, "bayes_ppc_targeted", "evidence",
    paste("Predictive p-values are diagnostics, not error rates; a",
          "value near 0.5 does not prove the model, and checking many",
          "statistics invites false alarms. Pre-declare the statistics",
          "tied to your estimand."))
}
