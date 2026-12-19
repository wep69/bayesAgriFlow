#' Declare a time-to-event design (emergence, disease onset, phenology)
#'
#' Generic event-time design with right or interval censoring and an
#' optional cure (never-event) fraction. Scope boundary: this module
#' is deliberately generic. Seed-germination-specific workflows
#' (hydrothermal time, germination indices, seed-lot design) belong to
#' the companion germinaFlow package and are not duplicated here.
#'
#' @param data Data frame.
#' @param lower Lower bound column of the event interval.
#' @param upper Upper bound column; equal to `lower` for exact times.
#' @param event Event indicator column (1 = event observed in
#'   (lower, upper], 0 = censored at `upper`).
#' @param group Optional grouping column (e.g. treatment).
#' @param cure Logical; include a never-event fraction.
#' @return A `bayes_event_design`.
#' @export
#' @examples
#' # Example 1: emergence with daily interval censoring and cure
#' d <- bayes_teaching_data("event")
#' bayes_design_event(d, "day_lower", "day_upper", "event", "treatment")
#'
#' # Example 2: no cure fraction
#' bayes_design_event(d, "day_lower", "day_upper", "event", "treatment",
#'                    cure = FALSE)
#'
#' # Example 3: pooled (no group)
#' bayes_design_event(d, "day_lower", "day_upper", "event")
bayes_design_event <- function(data, lower, upper, event, group = NULL,
                               cure = TRUE) {
  cols <- c(lower, upper, event, group)
  if (!all(cols %in% names(data))) .baf_stop("Design columns not found in 'data'.")
  lo <- data[[lower]]; up <- data[[upper]]; ev <- data[[event]]
  if (anyNA(lo) || anyNA(up) || anyNA(ev)) .baf_stop("Event data must be complete.")
  if (any(up < lo) || any(lo < 0)) .baf_stop("Require 0 <= lower <= upper.")
  if (!all(ev %in% c(0, 1))) .baf_stop("'event' must be coded 0/1.")
  out <- list(data = data, lower = lower, upper = upper, event = event,
              group = group, cure = cure)
  .baf150_new(out, "bayes_event_design", "estimation",
    paste("Cure fraction and a long-tailed latency distribution are",
          "weakly separated with a short observation window; report",
          "sensitivity to the window length."))
}

#' Fit a cure-fraction AFT event-time model (base-R Metropolis)
#'
#' Weibull or lognormal accelerated failure time latency with a
#' group-specific cure fraction, fitted by random-walk Metropolis in
#' base R (no backend required). Interval censoring is handled in the
#' likelihood. For large hierarchical event models, an explicit
#' brms/Stan route remains the confirmatory option.
#'
#' @param design A `bayes_event_design`.
#' @param family Latency family.
#' @param draws Posterior draws after burn-in.
#' @param seed Seed.
#' @return A `bayes_event_fit` with posterior draws.
#' @export
#' @examples
#' # Example 1: emergence, primed vs control
#' d <- bayes_teaching_data("event")
#' des <- bayes_design_event(d, "day_lower", "day_upper", "event",
#'                           "treatment")
#' fit <- bayes_fit_time_to_event(des, draws = 2000)
#' bayes_estimand_event_time(fit)
#'
#' # Example 2: lognormal latency
#' fit2 <- bayes_fit_time_to_event(des, family = "lognormal", draws = 2000)
#' bayes_estimand_event_time(fit2)
#'
#' # Example 3: prediction by a horizon (decision layer)
#' bayes_predict_event_by(fit, horizon = 7, threshold = 0.7)
bayes_fit_time_to_event <- function(design,
                                    family = c("weibull", "lognormal"),
                                    draws = 4000, seed = 1) {
  if (!inherits(design, "bayes_event_design"))
    .baf_stop("'design' must be a bayes_event_design.")
  family <- match.arg(family)
  d <- design$data
  lo <- d[[design$lower]]; up <- d[[design$upper]]; ev <- d[[design$event]]
  groups <- if (is.null(design$group)) factor(rep("all", nrow(d)))
            else factor(d[[design$group]])
  lev <- levels(groups); gi <- as.integer(groups); G <- length(lev)
  # Parameters: log scale per group, log shape (shared), logit cure per group
  np <- 2 * G + 1
  logpost <- function(th) {
    if (any(!is.finite(th)) || any(abs(th) > 50)) return(-Inf)
    log_scale <- th[seq_len(G)]
    log_shape <- th[G + 1]
    logit_cure <- if (design$cure) th[G + 1 + seq_len(G)] else rep(-20, G)
    shape <- exp(log_shape)
    scale_i <- exp(log_scale[gi])
    cure_i <- stats::plogis(logit_cure[gi])
    cdf <- function(t, idx) {
      if (family == "weibull") 1 - exp(-(t / scale_i[idx])^shape)
      else stats::plnorm(t, log_scale[gi[idx]], 1 / shape)
    }
    ll <- numeric(length(lo))
    is_ev <- ev == 1
    p_ev <- (1 - cure_i[is_ev]) *
      pmax(cdf(up[is_ev], which(is_ev)) - cdf(lo[is_ev], which(is_ev)), 1e-12)
    ll[is_ev] <- log(pmax(p_ev, 1e-300))
    p_cen <- cure_i[!is_ev] + (1 - cure_i[!is_ev]) * (1 - cdf(up[!is_ev], which(!is_ev)))
    ll[!is_ev] <- log(pmax(p_cen, 1e-300))
    prior <- sum(stats::dnorm(log_scale, log(7), 1.5, log = TRUE)) +
      stats::dnorm(log_shape, log(1.5), 0.7, log = TRUE) +
      if (design$cure) sum(stats::dnorm(logit_cure, -1, 1.5, log = TRUE)) else 0
    sum(ll) + prior
  }
  init <- c(rep(log(7), G), log(1.5),
            if (design$cure) rep(-1, G) else numeric(0))
  if (!design$cure) init <- init[seq_len(G + 1)]
  names(init) <- c(paste0("log_scale[", lev, "]"), "log_shape",
                   if (design$cure) paste0("logit_cure[", lev, "]"))
  # Pad parameter vector handling when cure = FALSE
  lp <- if (design$cure) logpost else function(th) logpost(c(th, rep(-20, G)))
  draws_m <- .baf150_metropolis(lp, init, draws = draws, seed = seed)
  out <- list(draws = draws_m, design = design, family = family,
              groups = lev)
  .baf150_new(out, "bayes_event_fit", "estimation",
    paste("Random-walk Metropolis teaching engine; check acceptance",
          "and run longer chains for confirmatory use."))
}

.baf150_event_cdf_draws <- function(fit, t) {
  # Unconditional P(event by t) per group, per draw
  G <- length(fit$groups)
  th <- fit$draws
  shape <- exp(th[, G + 1])
  res <- list()
  for (g in seq_len(G)) {
    scale <- exp(th[, g])
    cure <- if (fit$design$cure)
      stats::plogis(th[, G + 1 + g]) else rep(0, nrow(th))
    F_lat <- if (fit$family == "weibull") 1 - exp(-(t / scale)^shape)
             else stats::plnorm(t, th[, g], 1 / shape)
    res[[fit$groups[g]]] <- (1 - cure) * F_lat
  }
  res
}

#' Event-time estimands: t10/t50/t90 and final fraction
#'
#' Unconditional quantiles of the event time (including the cure
#' fraction): if the cure fraction exceeds 1 - q, the q-quantile does
#' not exist and is reported as such rather than extrapolated.
#'
#' @param fit A `bayes_event_fit`.
#' @param q Quantile levels.
#' @param prob Interval probability.
#' @return A `bayes_estimand150` object.
#' @export
#' @examples
#' # Example 1: t50 and final emergence by treatment
#' d <- bayes_teaching_data("event")
#' fit <- bayes_fit_time_to_event(
#'   bayes_design_event(d, "day_lower", "day_upper", "event", "treatment"),
#'   draws = 2000)
#' bayes_estimand_event_time(fit)
#'
#' # Example 2: early quantiles only
#' bayes_estimand_event_time(fit, q = c(.1, .25))
#'
#' # Example 3: high quantile may not exist under cure (limitation case)
#' bayes_estimand_event_time(fit, q = .9)
bayes_estimand_event_time <- function(fit, q = c(.1, .5, .9),
                                      prob = 0.95) {
  if (!inherits(fit, "bayes_event_fit"))
    .baf_stop("'fit' must be a bayes_event_fit.")
  G <- length(fit$groups); th <- fit$draws
  shape <- exp(th[, G + 1])
  draws_list <- list()
  for (g in seq_len(G)) {
    scale <- exp(th[, g])
    cure <- if (fit$design$cure)
      stats::plogis(th[, G + 1 + g]) else rep(0, nrow(th))
    draws_list[[paste0(fit$groups[g], ": final fraction")]] <- 1 - cure
    for (qq in q) {
      # Solve (1-cure) F(t) = qq  =>  F(t) = qq/(1-cure)
      target <- qq / (1 - cure)
      tq <- ifelse(target >= 1, NA_real_,
                   if (fit$family == "weibull")
                     scale * (-log(1 - target))^(1 / shape)
                   else exp(th[, g] + stats::qnorm(target) / shape))
      draws_list[[paste0(fit$groups[g], ": t", round(100 * qq))]] <- tq
    }
  }
  tab <- do.call(rbind, lapply(names(draws_list), function(nm) {
    v <- draws_list[[nm]]; ok <- v[is.finite(v)]
    s <- if (length(ok)) .baf150_summ(ok, prob)
         else c(mean = NA, median = NA, lower = NA, upper = NA)
    data.frame(estimand = nm, mean = s[["mean"]], median = s[["median"]],
               lower = s[["lower"]], upper = s[["upper"]],
               frac_draws_existing = length(ok) / length(v),
               row.names = NULL, stringsAsFactors = FALSE)
  }))
  out <- list(table = tab)
  .baf150_new(out, "bayes_event_estimand", "estimation",
    paste("Quantiles are unconditional (cure included).",
          "frac_draws_existing < 1 means the quantile does not exist",
          "in part of the posterior; do not extrapolate it."))
}

#' Predict event probability by a horizon (decision layer)
#'
#' @param fit A `bayes_event_fit`.
#' @param horizon Time horizon (same units as the design).
#' @param threshold Optional required fraction; returns
#'   P(fraction by horizon >= threshold).
#' @return A `bayes_estimand150` object.
#' @export
#' @examples
#' # Example 1: emergence by day 7
#' d <- bayes_teaching_data("event")
#' fit <- bayes_fit_time_to_event(
#'   bayes_design_event(d, "day_lower", "day_upper", "event", "treatment"),
#'   draws = 2000)
#' bayes_predict_event_by(fit, horizon = 7)
#'
#' # Example 2: decision probability against a 70% stand threshold
#' bayes_predict_event_by(fit, horizon = 10, threshold = 0.7)
#'
#' # Example 3: very early horizon (limitation case: near-zero mass)
#' bayes_predict_event_by(fit, horizon = 2)
bayes_predict_event_by <- function(fit, horizon, threshold = NULL) {
  if (!inherits(fit, "bayes_event_fit"))
    .baf_stop("'fit' must be a bayes_event_fit.")
  cdf <- .baf150_event_cdf_draws(fit, horizon)
  draws_list <- stats::setNames(cdf, paste0(names(cdf), ": P(event by ",
                                            horizon, ")"))
  tab <- .baf150_table(draws_list)
  if (!is.null(threshold))
    tab$p_ge_threshold <- vapply(cdf, function(v) mean(v >= threshold),
                                 numeric(1))
  out <- list(table = tab, horizon = horizon, threshold = threshold)
  .baf150_new(out, "bayes_event_prediction", "prediction",
    "Population fraction by the horizon, not a per-unit guarantee.")
}
