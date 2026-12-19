#' Declare a dose-response design
#'
#' Checks dose bracketing: if the observed response range does not
#' span the mid-point between asymptotes, ED estimates rely on prior
#' extrapolation and the design object says so.
#'
#' @param data Data frame.
#' @param dose Dose column name.
#' @param response Response column name.
#' @param group Optional curve identifier column.
#' @return A `bayes_dose_design`.
#' @export
#' @examples
#' # Example 1: herbicide dose-response with hormesis
#' d <- bayes_teaching_data("dose_response")
#' bayes_design_dose(d, "dose", "biomass")
#'
#' # Example 2: truncated dose range (bracketing warning case)
#' bayes_design_dose(d[d$dose <= 1, ], "dose", "biomass")
#'
#' # Example 3: grouped curves declaration
#' d$curve <- "A"
#' bayes_design_dose(d, "dose", "biomass", group = "curve")
bayes_design_dose <- function(data, dose, response, group = NULL) {
  cols <- c(dose, response, group)
  if (!all(cols %in% names(data))) .baf_stop("Design columns not found in 'data'.")
  x <- data[[dose]]; y <- data[[response]]
  if (anyNA(x) || anyNA(y) || any(x < 0)) .baf_stop("Doses must be non-negative and complete.")
  if (length(unique(x)) < 4) .baf_stop("At least four distinct doses are required.")
  y0 <- mean(y[x == min(x)]); ytop <- mean(y[x == max(x)])
  mid <- (y0 + ytop) / 2
  bracketed <- any(y > mid) && any(y < mid) && x[which.min(abs(y - mid))] > min(x)
  out <- list(data = data, dose = dose, response = response,
              group = group, bracketed = bracketed)
  .baf150_new(out, "bayes_dose_design", "estimation",
    if (bracketed) "Dose range brackets the response mid-point."
    else paste("WARNING: doses do not bracket the response mid-point;",
               "ED estimates will be prior-driven extrapolation."))
}

.baf150_dose_curve <- function(x, th, model) {
  # th: b (slope), c (lower), d (upper), log_e (log ED50), f (hormesis)
  b <- th[1]; cc <- th[2]; dd <- th[3]; e <- exp(th[4]); f <- th[5]
  denom <- 1 + (x / e)^b
  switch(model,
    ll4 = cc + (dd - cc) / denom,
    brain_cousens = cc + (dd - cc + f * x) / denom,
    cedergreen = cc + (dd - cc + f * exp(-1 / pmax(x, 1e-9))) / denom)
}

#' Fit a Bayesian dose-response curve (base-R Metropolis)
#'
#' Four-parameter log-logistic, Brain-Cousens or Cedergreen hormesis
#' models with normal errors, fitted by random-walk Metropolis.
#' Priors are weakly informative and scaled to the response; the
#' prior-predictive bracket check from the design is carried into the
#' fit object.
#'
#' @param design A `bayes_dose_design` (single curve).
#' @param model Curve model.
#' @param draws Posterior draws after burn-in.
#' @param seed Seed.
#' @return A `bayes_dose_fit`.
#' @export
#' @examples
#' # Example 1: Brain-Cousens hormesis model
#' d <- bayes_teaching_data("dose_response")
#' fit <- bayes_fit_dose_response(bayes_design_dose(d, "dose", "biomass"),
#'                                model = "brain_cousens", draws = 2000)
#' bayes_estimand_ed(fit)
#'
#' # Example 2: plain log-logistic (no hormesis term)
#' fit2 <- bayes_fit_dose_response(bayes_design_dose(d, "dose", "biomass"),
#'                                 model = "ll4", draws = 2000)
#' bayes_estimand_ed(fit2)
#'
#' # Example 3: hormesis estimand
#' bayes_estimand_hormesis(fit, delta = 0.3)
bayes_fit_dose_response <- function(design,
                                    model = c("ll4", "brain_cousens",
                                              "cedergreen"),
                                    draws = 4000, seed = 1) {
  if (!inherits(design, "bayes_dose_design"))
    .baf_stop("'design' must be a bayes_dose_design.")
  model <- match.arg(model)
  x <- design$data[[design$dose]]; y <- design$data[[design$response]]
  sy <- stats::sd(y); yrange <- range(y)
  logpost <- function(th) {
    if (any(!is.finite(th)) || any(abs(th) > 50)) return(-Inf)
    mu <- .baf150_dose_curve(x, th, model)
    sigma <- exp(th[6])
    if (model == "ll4" && th[5] != 0) return(-Inf)
    sum(stats::dnorm(y, mu, sigma, log = TRUE)) +
      stats::dnorm(th[1], 1.5, 1, log = TRUE) +
      stats::dnorm(th[2], yrange[1], sy, log = TRUE) +
      stats::dnorm(th[3], yrange[2], sy, log = TRUE) +
      stats::dnorm(th[4], log(stats::median(x[x > 0])), 2, log = TRUE) +
      stats::dnorm(th[5], 0, sy, log = TRUE) +
      stats::dnorm(th[6], log(sy / 3), 1, log = TRUE)
  }
  init <- c(b = 1.5, c = yrange[1], d = yrange[2],
            log_e = log(stats::median(x[x > 0])), f = 0,
            log_sigma = log(sy / 3))
  if (model == "ll4") {
    lp <- function(th) logpost(c(th[1:4], 0, th[5]))
    draws_m <- .baf150_metropolis(lp, init[-5], draws = draws, seed = seed)
    draws_m <- cbind(draws_m[, 1:4], f = 0, draws_m[, 5])
  } else {
    draws_m <- .baf150_metropolis(logpost, init, draws = draws, seed = seed)
  }
  colnames(draws_m) <- c("b", "c", "d", "log_e", "f", "log_sigma")
  out <- list(draws = draws_m, design = design, model = model)
  .baf150_new(out, "bayes_dose_fit", "estimation",
    paste("Single-curve teaching engine (normal errors).",
          if (!design$bracketed)
            "Doses do not bracket the mid-point: ED is extrapolation."
          else ""))
}

.baf150_ed_one <- function(th, model, p) {
  # Dose where response = c + (1-p)(d-c) on the descending limb
  target <- th[2] + (1 - p) * (th[3] - th[2])
  f <- function(x) .baf150_dose_curve(x, th, model) - target
  lo <- 1e-6; hi <- exp(th[4]) * 100
  if (!is.finite(f(lo)) || !is.finite(f(hi)) || f(lo) * f(hi) > 0)
    return(NA_real_)
  stats::uniroot(f, c(lo, hi))$root
}

#' Effective-dose estimands (ED10/ED50/ED90)
#'
#' @param fit A `bayes_dose_fit`.
#' @param p Effect levels (proportion of the asymptote span).
#' @param prob Interval probability.
#' @return A `bayes_estimand150` object.
#' @export
#' @examples
#' # Example 1: ED50 with interval
#' d <- bayes_teaching_data("dose_response")
#' fit <- bayes_fit_dose_response(bayes_design_dose(d, "dose", "biomass"),
#'                                model = "brain_cousens", draws = 2000)
#' bayes_estimand_ed(fit, p = 0.5)
#'
#' # Example 2: ED10/50/90 profile
#' bayes_estimand_ed(fit)
#'
#' # Example 3: ED90 near the asymptote is fragile (limitation case)
#' bayes_estimand_ed(fit, p = 0.9)
bayes_estimand_ed <- function(fit, p = c(.1, .5, .9), prob = 0.95) {
  if (!inherits(fit, "bayes_dose_fit"))
    .baf_stop("'fit' must be a bayes_dose_fit.")
  draws_list <- list()
  for (pp in p) {
    vals <- apply(fit$draws, 1, .baf150_ed_one, model = fit$model, p = pp)
    draws_list[[paste0("ED", round(100 * pp))]] <- vals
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
  .baf150_new(out, "bayes_ed_estimand", "estimation",
    paste("ED is defined on the descending limb relative to the fitted",
          "asymptotes; with hormesis the same response level can occur",
          "at a low stimulatory dose, which is not the ED."))
}

#' Hormesis estimand: stimulation probability and peak dose
#'
#' @param fit A `bayes_dose_fit` with a hormesis model.
#' @param delta Minimum stimulation (response units) considered real.
#' @return A `bayes_estimand150` object.
#' @export
#' @examples
#' # Example 1: is the low-dose stimulation real?
#' d <- bayes_teaching_data("dose_response")
#' fit <- bayes_fit_dose_response(bayes_design_dose(d, "dose", "biomass"),
#'                                model = "brain_cousens", draws = 2000)
#' bayes_estimand_hormesis(fit, delta = 0.3)
#'
#' # Example 2: stricter delta
#' bayes_estimand_hormesis(fit, delta = 1)
#'
#' # Example 3: ll4 fit has no hormesis term (limitation case)
#' fit2 <- bayes_fit_dose_response(bayes_design_dose(d, "dose", "biomass"),
#'                                 model = "ll4", draws = 1000)
#' bayes_estimand_hormesis(fit2)
bayes_estimand_hormesis <- function(fit, delta = 0) {
  if (!inherits(fit, "bayes_dose_fit"))
    .baf_stop("'fit' must be a bayes_dose_fit.")
  grid <- exp(seq(log(1e-3), log(max(fit$design$data[[fit$design$dose]])),
                  length.out = 200))
  peak_gain <- numeric(nrow(fit$draws)); peak_dose <- numeric(nrow(fit$draws))
  for (i in seq_len(nrow(fit$draws))) {
    th <- fit$draws[i, ]
    resp <- .baf150_dose_curve(grid, th, fit$model)
    j <- which.max(resp)
    peak_gain[i] <- resp[j] - th[3]  # above upper asymptote (control)
    peak_dose[i] <- grid[j]
  }
  tab <- .baf150_table(list("peak stimulation" = peak_gain,
                            "peak dose" = peak_dose))
  out <- list(table = tab, delta = delta,
              p_stimulation_gt_delta = mean(peak_gain > delta))
  .baf150_new(out, "bayes_hormesis_estimand", "evidence",
    paste("Stimulation is measured above the fitted control asymptote;",
          "a positive f alone is not evidence without the delta",
          "threshold in response units."))
}

#' Dose decision under a declared loss (decision layer)
#'
#' Chooses the candidate dose minimising posterior expected loss,
#' where loss combines failure to reach a target effect and a
#' per-dose cost (e.g. phytotoxicity or input cost). The loss is
#' declared by the user; the function never invents one.
#'
#' @param fit A `bayes_dose_fit`.
#' @param candidates Candidate doses.
#' @param target_response Response level to reach (at or below).
#' @param cost_per_dose Loss per unit dose.
#' @param shortfall_weight Loss per unit of response above target.
#' @return A `bayes_estimand150` object with expected loss per dose.
#' @export
#' @examples
#' # Example 1: cheapest dose reaching biomass <= 4
#' d <- bayes_teaching_data("dose_response")
#' fit <- bayes_fit_dose_response(bayes_design_dose(d, "dose", "biomass"),
#'                                model = "brain_cousens", draws = 2000)
#' bayes_decide_dose(fit, candidates = c(1, 3, 10, 30),
#'                   target_response = 4, cost_per_dose = 0.05)
#'
#' # Example 2: no dose cost (pure efficacy)
#' bayes_decide_dose(fit, candidates = c(1, 3, 10, 30),
#'                   target_response = 4, cost_per_dose = 0)
#'
#' # Example 3: unreachable target (limitation case)
#' bayes_decide_dose(fit, candidates = c(0.1, 0.3),
#'                   target_response = 2, cost_per_dose = 0.05)
bayes_decide_dose <- function(fit, candidates, target_response,
                              cost_per_dose = 0, shortfall_weight = 1) {
  if (!inherits(fit, "bayes_dose_fit"))
    .baf_stop("'fit' must be a bayes_dose_fit.")
  rows <- lapply(candidates, function(x) {
    resp <- apply(fit$draws, 1, function(th)
      .baf150_dose_curve(x, th, fit$model))
    loss <- shortfall_weight * pmax(resp - target_response, 0) +
      cost_per_dose * x
    data.frame(dose = x, expected_loss = mean(loss),
               p_target_reached = mean(resp <= target_response),
               stringsAsFactors = FALSE)
  })
  tab <- do.call(rbind, rows)
  out <- list(table = tab,
              recommended_dose = tab$dose[which.min(tab$expected_loss)])
  .baf150_new(out, "bayes_dose_decision", "decision",
    paste("Recommendation is only as defensible as the declared loss;",
          "report cost_per_dose and shortfall_weight with it."))
}
