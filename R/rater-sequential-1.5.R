#' Declare a visual scoring design (raters and ordinal severity)
#'
#' @param data Data frame.
#' @param score Ordinal score column (integer categories from 0).
#' @param treatment Treatment column name.
#' @param rater Rater column name.
#' @param scale_max Maximum of the underlying percentage scale.
#' @return A `bayes_scoring_design`.
#' @export
#' @examples
#' # Example 1: disease severity scored by three raters
#' d <- bayes_teaching_data("scoring")
#' bayes_design_scoring(d, "score", "treatment", "rater")
#'
#' # Example 2: percentage scale declared explicitly
#' bayes_design_scoring(d, "score", "treatment", "rater", scale_max = 100)
#'
#' # Example 3: single rater (limitation case: rater effect unidentified)
#' bayes_design_scoring(d[d$rater == "R1", ], "score", "treatment", "rater")
bayes_design_scoring <- function(data, score, treatment, rater,
                                 scale_max = 100) {
  cols <- c(score, treatment, rater)
  if (!all(cols %in% names(data))) .baf_stop("Design columns not found in 'data'.")
  s <- data[[score]]
  if (anyNA(s) || any(s < 0) || any(s != floor(s)))
    .baf_stop("Scores must be non-negative integer categories.")
  out <- list(data = data, score = score, treatment = treatment,
              rater = rater, scale_max = scale_max,
              categories = sort(unique(s)))
  .baf150_new(out, "bayes_scoring_design", "estimation",
    paste("Ordinal categories are not percentages; the latent",
          "severity mapping assumes the declared scale and ordered",
          "thresholds."))
}

#' Fit a many-facet ordinal rater model (base-R Metropolis)
#'
#' Cumulative-logit model with treatment effects, rater severity
#' effects and ordered thresholds (hurdle incidence is the first
#' threshold: score 0 vs. above). Fitted by random-walk Metropolis.
#' For crossed random rater/plot structures at scale, brms
#' `hurdle_cumulative` through the explicit backend is the
#' confirmatory route.
#'
#' @param design A `bayes_scoring_design`.
#' @param draws Posterior draws after burn-in.
#' @param seed Seed.
#' @return A `bayes_rater_fit`.
#' @export
#' @examples
#' # Example 1: treatment and rater effects on severity scores
#' d <- bayes_teaching_data("scoring")
#' fit <- bayes_fit_rater(bayes_design_scoring(d, "score", "treatment",
#'                                             "rater"), draws = 2000)
#' bayes_estimand_severity(fit)
#'
#' # Example 2: rater severity estimands
#' bayes_estimand_rater(fit)
#'
#' # Example 3: incidence (score > 0) is part of the severity table
#' bayes_estimand_severity(fit)$table
bayes_fit_rater <- function(design, draws = 4000, seed = 1) {
  if (!inherits(design, "bayes_scoring_design"))
    .baf_stop("'design' must be a bayes_scoring_design.")
  d <- design$data
  y <- d[[design$score]] + 1L           # 1..K
  K <- max(y)
  trt <- factor(d[[design$treatment]]); rat <- factor(d[[design$rater]])
  ti <- as.integer(trt); ri <- as.integer(rat)
  Tt <- nlevels(trt); Rr <- nlevels(rat)
  # Params: treatment effects (first = 0 via prior centring, all free
  # with sum-to-zero soft prior), rater effects, threshold increments
  np <- Tt + Rr + (K - 1)
  logpost <- function(th) {
    if (any(!is.finite(th)) || any(abs(th) > 50)) return(-Inf)
    beta <- th[seq_len(Tt)]; gamma <- th[Tt + seq_len(Rr)]
    inc <- exp(th[Tt + Rr + seq_len(K - 1)])
    cuts <- cumsum(c(-2, inc[-1]))[seq_len(K - 1)]
    eta <- beta[ti] + gamma[ri]
    # P(Y <= k) = plogis(cuts[k] - eta)
    upper <- ifelse(y == K, 1, stats::plogis(cuts[pmin(y, K - 1)] - eta))
    lower <- ifelse(y == 1, 0, stats::plogis(cuts[y - 1] - eta))
    sum(log(pmax(upper - lower, 1e-12))) +
      sum(stats::dnorm(beta, 0, 2, log = TRUE)) +
      sum(stats::dnorm(gamma, 0, 1, log = TRUE)) +
      stats::dnorm(sum(beta), 0, 0.1, log = TRUE) +
      stats::dnorm(sum(gamma), 0, 0.1, log = TRUE) +
      sum(stats::dnorm(th[Tt + Rr + seq_len(K - 1)], 0, 1, log = TRUE))
  }
  init <- c(rep(0, Tt + Rr), rep(0, K - 1))
  names(init) <- c(paste0("trt[", levels(trt), "]"),
                   paste0("rater[", levels(rat), "]"),
                   paste0("cut_inc", seq_len(K - 1)))
  draws_m <- .baf150_metropolis(logpost, init, draws = draws, seed = seed,
                                step = 0.1)
  out <- list(draws = draws_m, design = design,
              treatments = levels(trt), raters = levels(rat), K = K)
  .baf150_new(out, "bayes_rater_fit", "estimation",
    paste("Fixed rater effects with soft sum-to-zero identification;",
          "rater drift over time is not modelled in this module."))
}

#' Latent severity estimands by treatment
#'
#' Maps the latent scale to an approximate severity percentage and
#' reports incidence P(score > 0) separately from severity, so a
#' treatment that only reduces incidence is not read as reducing
#' severity among diseased plots.
#'
#' @param fit A `bayes_rater_fit`.
#' @param prob Interval probability.
#' @return A `bayes_estimand150` object.
#' @export
#' @examples
#' # Example 1: incidence and latent severity by treatment
#' d <- bayes_teaching_data("scoring")
#' fit <- bayes_fit_rater(bayes_design_scoring(d, "score", "treatment",
#'                                             "rater"), draws = 2000)
#' bayes_estimand_severity(fit)
#'
#' # Example 2: 90% intervals
#' bayes_estimand_severity(fit, prob = 0.9)
#'
#' # Example 3: compare with raw score means (limitation illustration)
#' aggregate(score ~ treatment, d, mean)
bayes_estimand_severity <- function(fit, prob = 0.95) {
  if (!inherits(fit, "bayes_rater_fit"))
    .baf_stop("'fit' must be a bayes_rater_fit.")
  Tt <- length(fit$treatments); Rr <- length(fit$raters); K <- fit$K
  th <- fit$draws
  draws_list <- list()
  for (t in seq_len(Tt)) {
    beta <- th[, t]
    inc <- exp(th[, Tt + Rr + seq_len(K - 1), drop = FALSE])
    cut1 <- rep(-2, nrow(th))
    draws_list[[paste0(fit$treatments[t], ": incidence P(score>0)")]] <-
      1 - stats::plogis(cut1 - beta)
    draws_list[[paste0(fit$treatments[t], ": latent severity %")]] <-
      stats::plogis(beta) * fit$design$scale_max
  }
  out <- list(table = .baf150_table(draws_list, prob))
  .baf150_new(out, "bayes_severity_estimand", "estimation",
    paste("Latent severity % is a model-based mapping of the ordinal",
          "scale, calibrated only by the declared scale_max; validate",
          "against image-based severity before regulatory use."))
}

#' Rater severity estimands
#'
#' @param fit A `bayes_rater_fit`.
#' @param prob Interval probability.
#' @return A `bayes_estimand150` object; positive values mean the
#'   rater scores more severely than average.
#' @export
#' @examples
#' # Example 1: which rater is harshest?
#' d <- bayes_teaching_data("scoring")
#' fit <- bayes_fit_rater(bayes_design_scoring(d, "score", "treatment",
#'                                             "rater"), draws = 2000)
#' bayes_estimand_rater(fit)
#'
#' # Example 2: 90% intervals
#' bayes_estimand_rater(fit, prob = 0.9)
#'
#' # Example 3: raw means by rater for contrast
#' aggregate(score ~ rater, d, mean)
bayes_estimand_rater <- function(fit, prob = 0.95) {
  if (!inherits(fit, "bayes_rater_fit"))
    .baf_stop("'fit' must be a bayes_rater_fit.")
  Tt <- length(fit$treatments)
  draws_list <- lapply(seq_along(fit$raters), function(r)
    fit$draws[, Tt + r])
  names(draws_list) <- paste0(fit$raters, ": severity effect")
  out <- list(table = .baf150_table(draws_list, prob))
  .baf150_new(out, "bayes_rater_estimand", "estimation",
    "Effects are relative to the average rater in this panel only.")
}

#' Declare a sequential monitoring design with a pre-registered rule
#'
#' Simulation and rule application only: this module does not
#' reallocate treatments in the field (adaptive field trials remain a
#' later line; agronomic evidence is still thin).
#'
#' @param looks Cumulative sample sizes at each interim look.
#' @param threshold Posterior probability threshold for declaring an
#'   effect, e.g. 0.975.
#' @param rope Optional ROPE half-width in effect units; the rule then
#'   requires P(effect > rope) >= threshold.
#' @param prior_sd Prior SD for the effect.
#' @return A `bayes_sequential_design`.
#' @export
#' @examples
#' # Example 1: three looks, declare at posterior probability 0.975
#' bayes_design_sequential(c(20, 40, 60), threshold = 0.975)
#'
#' # Example 2: with a practical-relevance ROPE
#' bayes_design_sequential(c(20, 40, 60), threshold = 0.95, rope = 0.25)
#'
#' # Example 3: single look equals the fixed design
#' bayes_design_sequential(60, threshold = 0.975)
bayes_design_sequential <- function(looks, threshold = 0.975, rope = 0,
                                    prior_sd = 2) {
  if (any(diff(looks) <= 0) || any(looks < 2))
    .baf_stop("'looks' must be increasing cumulative sample sizes >= 2.")
  if (threshold <= 0.5 || threshold >= 1)
    .baf_stop("'threshold' must lie in (0.5, 1).")
  out <- list(looks = looks, threshold = threshold, rope = rope,
              prior_sd = prior_sd)
  .baf150_new(out, "bayes_sequential_design", "decision",
    paste("The rule must be registered before the first look;",
          "unplanned peeking inflates error rates and invalidates",
          "the simulation below."))
}

#' Simulate a sequential design under null and alternative
#'
#' Conjugate normal model for a standardised effect. Reports the
#' probability of ever declaring, expected sample size and stopping
#' distribution under each truth, so the cost of repeated looks is
#' visible before planting.
#'
#' @param design A `bayes_sequential_design`.
#' @param truth True effect values to simulate.
#' @param sigma Observation SD.
#' @param reps Simulation replicates.
#' @param seed Seed.
#' @return A `bayes_estimand150` object.
#' @export
#' @examples
#' # Example 1: error under H0 vs power under a 0.5 effect
#' des <- bayes_design_sequential(c(20, 40, 60), threshold = 0.975)
#' bayes_simulate_sequential(des, truth = c(0, 0.5), reps = 2000)
#'
#' # Example 2: stricter threshold controls repeated-look error
#' des2 <- bayes_design_sequential(c(20, 40, 60), threshold = 0.99)
#' bayes_simulate_sequential(des2, truth = c(0, 0.5), reps = 2000)
#'
#' # Example 3: ROPE rule needs larger effects (limitation case)
#' des3 <- bayes_design_sequential(c(20, 40, 60), threshold = 0.95,
#'                                 rope = 0.4)
#' bayes_simulate_sequential(des3, truth = c(0, 0.5), reps = 2000)
bayes_simulate_sequential <- function(design, truth = c(0, 0.5),
                                      sigma = 1, reps = 4000, seed = 1) {
  if (!inherits(design, "bayes_sequential_design"))
    .baf_stop("'design' must be a bayes_sequential_design.")
  set.seed(seed)
  rows <- lapply(truth, function(mu) {
    declared <- logical(reps); n_stop <- numeric(reps)
    for (r in seq_len(reps)) {
      y <- stats::rnorm(max(design$looks), mu, sigma)
      stopped <- FALSE
      for (n in design$looks) {
        post_var <- 1 / (1 / design$prior_sd^2 + n / sigma^2)
        post_mean <- post_var * sum(y[seq_len(n)]) / sigma^2
        p <- 1 - stats::pnorm(design$rope, post_mean, sqrt(post_var))
        if (p >= design$threshold) {
          declared[r] <- TRUE; n_stop[r] <- n; stopped <- TRUE; break
        }
      }
      if (!stopped) n_stop[r] <- max(design$looks)
    }
    data.frame(truth = mu, p_declare = mean(declared),
               expected_n = mean(n_stop),
               mc_se = sqrt(mean(declared) * (1 - mean(declared)) / reps),
               stringsAsFactors = FALSE)
  })
  out <- list(table = do.call(rbind, rows))
  .baf150_new(out, "bayes_sequential_simulation", "decision",
    paste("Conjugate normal teaching model with known sigma; real",
          "designs must simulate their own outcome model."))
}

#' Apply the pre-registered interim rule to observed data
#'
#' @param design A `bayes_sequential_design`.
#' @param y Observed effect-scale observations so far.
#' @param sigma Observation SD.
#' @return A `bayes_estimand150` object with the decision.
#' @export
#' @examples
#' # Example 1: interim look after 40 plots
#' des <- bayes_design_sequential(c(20, 40, 60), threshold = 0.975)
#' set.seed(1); bayes_monitor_interim(des, rnorm(40, 0.6, 1))
#'
#' # Example 2: weak data, continue
#' set.seed(2); bayes_monitor_interim(des, rnorm(40, 0.1, 1))
#'
#' # Example 3: unplanned look size is refused (limitation case)
#' try(bayes_monitor_interim(des, rnorm(33, 0.6, 1)))
bayes_monitor_interim <- function(design, y, sigma = 1) {
  if (!inherits(design, "bayes_sequential_design"))
    .baf_stop("'design' must be a bayes_sequential_design.")
  n <- length(y)
  if (!n %in% design$looks)
    .baf_stop("Interim look at n = ", n, " was not pre-registered; ",
              "registered looks: ", paste(design$looks, collapse = ", "), ".")
  post_var <- 1 / (1 / design$prior_sd^2 + n / sigma^2)
  post_mean <- post_var * sum(y) / sigma^2
  p <- 1 - stats::pnorm(design$rope, post_mean, sqrt(post_var))
  out <- list(table = data.frame(n = n, posterior_mean = post_mean,
                                 posterior_sd = sqrt(post_var),
                                 p_effect_gt_rope = p,
                                 threshold = design$threshold),
              decision = if (p >= design$threshold) "declare effect"
                         else "continue")
  .baf150_new(out, "bayes_sequential_monitor", "decision",
    "Decision follows the registered rule only; no discretionary stopping.")
}
