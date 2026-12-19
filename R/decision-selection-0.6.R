# Model uncertainty and decision analysis introduced in 1.0.0; stable in 1.0.0 -

.baf_named_fit_list <- function(fits) {
  if (inherits(fits, "bayes_fit")) fits <- list(model1 = fits)
  if (!is.list(fits) || !length(fits)) .baf_stop("'fits' must be a non-empty list of bayes_fit objects.")
  ok <- vapply(fits, inherits, logical(1), what = "bayes_fit")
  if (!all(ok)) .baf_stop("Every element of 'fits' must inherit from bayes_fit.")
  nm <- names(fits)
  if (is.null(nm)) nm <- rep("", length(fits))
  empty <- !nzchar(nm)
  nm[empty] <- paste0("model", which(empty))
  if (anyDuplicated(nm)) .baf_stop("Model names must be unique.")
  names(fits) <- nm
  fits
}

.baf_normalize_weights <- function(weights, model_names) {
  if (inherits(weights, "bayes_model_weights")) weights <- weights$weights
  if (!is.numeric(weights) || length(weights) != length(model_names)) {
    .baf_stop("'weights' must contain one numeric value per model.")
  }
  if (any(!is.finite(weights)) || any(weights < 0)) .baf_stop("Model weights must be finite and non-negative.")
  if (!is.null(names(weights))) {
    miss <- setdiff(model_names, names(weights))
    if (length(miss)) .baf_stop("Named weights are missing model(s): ", paste(miss, collapse = ", "))
    weights <- weights[model_names]
  }
  if (sum(weights) <= 0) .baf_stop("At least one model weight must be positive.")
  weights <- weights / sum(weights)
  names(weights) <- model_names
  weights
}

.baf_prediction_summary <- function(draws, level = 0.95) {
  if (!is.matrix(draws)) draws <- as.matrix(draws)
  alpha <- (1 - level) / 2
  out <- lapply(seq_len(ncol(draws)), function(j) {
    x <- draws[, j]
    q <- stats::quantile(x, c(alpha, 0.5, 1 - alpha), names = FALSE)
    data.frame(row = j, mean = mean(x), median = q[2], lower = q[1], upper = q[3], stringsAsFactors = FALSE)
  })
  do.call(rbind, out)
}

#' Compute predictive model weights from PSIS-LOO
#'
#' Computes stacking, pseudo-BMA+, or pseudo-BMA weights for a set of
#' compatible brms-backed models. These are predictive-combination weights,
#' not posterior model probabilities. Formal marginal-likelihood Bayesian model
#' averaging is handled separately by [bayes_bma_weights()].
#' Models must use the same response columns, row order, shared data columns,
#' and trials/exposure definitions. Predictor sets can differ. Include stable
#' observation IDs as shared columns when rows could otherwise be ambiguous.
#' Verify response scale and likelihood support before comparing models.
#'
#' @param fits Named list of two or more compatible `bayes_fit` objects.
#' @param method Weighting method: `"stacking"`, `"pseudobma+"`, or
#'   `"pseudobma"`.
#' @param cores Number of CPU cores passed to `loo::loo_model_weights()`.
#' @param moment_match Request brms moment matching for problematic LOO observations.
#' @param bb_n Number of Bayesian-bootstrap replicates for pseudo-BMA+.
#' @param seed Seed used for pseudo-BMA+ Bayesian-bootstrap weighting.
#' @return A `bayes_model_weights` object.
#' @export
#' @examples
#' # Example 1: stacking after fitting compatible brms models
#' if (FALSE) bayes_model_weights(list(linear = fit1, quadratic = fit2))
#' # Example 2: pseudo-BMA+ predictive weights
#' if (FALSE) bayes_model_weights(list(m1 = fit1, m2 = fit2), method = "pseudobma+")
#' # Example 3: plain pseudo-BMA without the Bayesian bootstrap
#' if (FALSE) bayes_model_weights(list(m1 = fit1, m2 = fit2), method = "pseudobma", cores = 4)
bayes_model_weights <- function(fits, method = c("stacking", "pseudobma+", "pseudobma"),
                                cores = 1L, bb_n = 1000L, seed = 20260824, moment_match = FALSE) {
  fits <- .baf_named_fit_list(fits)
  if (length(fits) < 2L) .baf_stop("Supply at least two models.")
  method <- match.arg(method)
  engines <- unique(vapply(fits, `[[`, character(1), "engine"))
  if (!identical(engines, "brms")) {
    .baf_stop("Predictive model weights in version 1.3.0 require brms-backed bayes_fit objects so pointwise likelihoods are comparable through loo.")
  }
  nobs <- vapply(fits, function(x) nrow(x$design$data), integer(1))
  if (length(unique(nobs)) != 1L) .baf_stop("Candidate models must describe the same number of observations.")
  cores <- as.integer(cores)
  if (!is.finite(cores) || cores < 1L) .baf_stop("'cores' must be a positive integer.")
  bb_n <- as.integer(bb_n)
  if (!is.finite(bb_n) || bb_n < 100L) .baf_stop("'bb_n' must be at least 100.")
   .baf_same_target(fits)
  .baf_require("loo", "for predictive model weighting")
  loos <- lapply(fits, bayes_loo, moment_match = moment_match)
  names(loos) <- names(fits)
  if (method == "stacking") {
    w <- loo::loo_model_weights(loos, method = "stacking", cores = cores)
  } else {
    set.seed(seed)
    w <- loo::loo_model_weights(
      loos, method = "pseudobma", BB = identical(method, "pseudobma+"),
      BB_n = bb_n, cores = cores
    )
  }
  w <- as.numeric(w)
  names(w) <- names(fits)
  out <- list(weights = w / sum(w), method = method, model_names = names(fits),
              loo = loos, cores = cores, bb_n = if (method == "pseudobma+") bb_n else NA_integer_,
              seed = seed, interpretation = "Predictive distribution weights; not posterior model probabilities.")
  class(out) <- "bayes_model_weights"
  out
}

#' Compute formal Bayesian model-averaging weights
#'
#' Converts model log marginal likelihoods and prior model probabilities into
#' posterior model probabilities. This is classical Bayesian model averaging
#' under the supplied candidate-model set and priors.
#'
#' @param log_marginal Named numeric vector of model log marginal likelihoods.
#' @param prior_weights Optional prior model probabilities. Defaults to equal
#'   probabilities.
#' @return A `bayes_model_weights` object whose weights are posterior model probabilities.
#' @export
#' @examples
#' # Example 1: equal prior model probabilities
#' bayes_bma_weights(c(linear = -120.4, quadratic = -116.1, cubic = -117.8))
#' # Example 2: informative prior model probabilities
#' bayes_bma_weights(c(m1 = -20, m2 = -19), prior_weights = c(m1 = 0.8, m2 = 0.2))
#' # Example 3: inspect posterior probabilities
#' bayes_bma_weights(c(simple = -50, complex = -48))$weights
bayes_bma_weights <- function(log_marginal, prior_weights = NULL) {
  if (!is.numeric(log_marginal) || length(log_marginal) < 2L || any(!is.finite(log_marginal))) {
    .baf_stop("'log_marginal' must contain at least two finite numeric values.")
  }
  nm <- names(log_marginal)
  if (is.null(nm) || any(!nzchar(nm)) || anyDuplicated(nm)) nm <- paste0("model", seq_along(log_marginal))
  names(log_marginal) <- nm
  if (is.null(prior_weights)) prior_weights <- rep(1 / length(log_marginal), length(log_marginal))
  prior_weights <- .baf_normalize_weights(prior_weights, nm)
  log_post <- log_marginal + log(prior_weights)
  z <- max(log_post)
  post <- exp(log_post - z)
  post <- post / sum(post)
  names(post) <- nm
  out <- list(weights = post, method = "marginal-likelihood BMA",
              model_names = nm, log_marginal = log_marginal,
              prior_weights = prior_weights,
              interpretation = "Posterior model probabilities conditional on the candidate set, marginal likelihoods, and prior model probabilities.")
  class(out) <- "bayes_model_weights"
  out
}

#' Compute BMA posterior model probabilities from fitted brms models
#'
#' Repeats bridge sampling for each compatible brms-backed model, records the
#' resulting log marginal likelihood estimates, summarizes numerical stability,
#' and converts the mean log marginal likelihoods to posterior model
#' probabilities with [bayes_bma_weights()]. Repeated bridge estimates are
#' retained so numerical sensitivity is visible rather than hidden.
#'
#' @param fits Named list of two or more brms-backed `bayes_fit` objects.
#' @param prior_weights Optional prior model probabilities.
#' @param repetitions Number of independent bridge-sampling repetitions per model.
#' @param seed Base random seed; repetition-specific seeds are derived from it.
#' @param ... Passed to `brms::bridge_sampler()`.
#' @return A list containing BMA weights, repeated log marginal likelihoods,
#'   per-model stability summaries, and bridge-sampling objects.
#' @export
#' @examples
#' # Example 1: fit-level BMA after local brms fitting
#' if (FALSE) bayes_bma_from_fits(list(linear = fit1, quadratic = fit2))
#' # Example 2: repeat bridge sampling five times
#' if (FALSE) bayes_bma_from_fits(list(m1 = fit1, m2 = fit2), repetitions = 5)
#' # Example 3: supply prior model probabilities
#' if (FALSE) bayes_bma_from_fits(list(simple = fit1, complex = fit2),
#'                                prior_weights = c(simple = .7, complex = .3))
bayes_bma_from_fits <- function(fits, prior_weights = NULL,
                                repetitions = 3L, seed = 20260824, ...) {
  fits <- .baf_named_fit_list(fits)
  if (length(fits) < 2L) .baf_stop("Supply at least two models.")
  engines <- unique(vapply(fits, `[[`, character(1), "engine"))
  if (!identical(engines, "brms")) {
    .baf_stop("Fit-level BMA in version 1.3.0 requires brms-backed bayes_fit objects.")
  }
  nobs <- vapply(fits, function(x) nrow(x$design$data), integer(1))
  if (length(unique(nobs)) != 1L) .baf_stop("Candidate models must describe the same number of observations.")
  repetitions <- as.integer(repetitions)
  if (!is.finite(repetitions) || repetitions < 2L) {
    .baf_stop("Use at least two bridge-sampling repetitions so numerical stability can be assessed.")
  }
  .baf_require("brms", "for fit-level Bayesian model averaging")
  .baf_require("bridgesampling", "for fit-level Bayesian model averaging")
  bridge <- vector("list", length(fits)); names(bridge) <- names(fits)
  logml <- matrix(NA_real_, nrow = repetitions, ncol = length(fits),
                  dimnames = list(paste0("rep", seq_len(repetitions)), names(fits)))
  for (j in seq_along(fits)) {
    bridge[[j]] <- vector("list", repetitions)
    for (r in seq_len(repetitions)) {
      set.seed(as.integer(seed) + 1000L * j + r)
      z <- brms::bridge_sampler(fits[[j]]$backend_fit$fit, ...)
      if (is.null(z$logml) || length(z$logml) != 1L || !is.finite(z$logml)) {
        .baf_stop("Bridge sampling did not return a finite log marginal likelihood for model '", names(fits)[j], "'.")
      }
      bridge[[j]][[r]] <- z
      logml[r, j] <- as.numeric(z$logml)
    }
  }
  mean_logml <- colMeans(logml)
  sd_logml <- apply(logml, 2, stats::sd)
  range_logml <- apply(logml, 2, function(x) diff(range(x)))
  weights <- bayes_bma_weights(mean_logml, prior_weights = prior_weights)
  stability <- data.frame(
    model = names(fits), mean_log_marginal = as.numeric(mean_logml),
    sd_log_marginal = as.numeric(sd_logml), range_log_marginal = as.numeric(range_logml),
    repetitions = repetitions, stringsAsFactors = FALSE
  )
  out <- list(weights = weights, log_marginal_repetitions = logml,
              stability = stability, bridge = bridge, fits = fits,
              seed = seed,
              interpretation = "Posterior model probabilities conditional on the candidate set and priors; inspect repeated bridge estimates before interpreting weights.")
  class(out) <- "bayes_bma"
  out
}

#' Average posterior predictive distributions across Bayesian models
#'
#' Forms a mixture of model-specific posterior predictive distributions using
#' either supplied weights, PSIS-LOO predictive weights, or formal BMA weights
#' computed elsewhere. Mixture draws retain between-model uncertainty.
#'
#' @param fits Named list of compatible `bayes_fit` objects.
#' @param newdata Optional common prediction data.
#' @param weights Optional numeric weights or a `bayes_model_weights` object.
#' @param method Predictive weighting method used when `weights = NULL`.
#' @param type Passed to [bayes_predict()].
#' @param level Credible interval mass.
#' @param ndraws Maximum number of mixture draws.
#' @param seed Random seed for mixture-component sampling.
#' @param ... Passed to [bayes_model_weights()] when weights are computed.
#' @return A `bayes_model_average` object.
#' @export
#' @examples
#' # Example 1: stacking-weighted predictive average
#' if (FALSE) bayes_model_average(list(linear = fit1, quadratic = fit2))
#' # Example 2: use externally computed BMA weights
#' if (FALSE) {
#'   w <- bayes_bma_weights(c(linear = -120, quadratic = -116))
#'   bayes_model_average(list(linear = fit1, quadratic = fit2), weights = w)
#' }
#' # Example 3: posterior predictive rather than expected-response averaging
#' if (FALSE) bayes_model_average(list(m1 = fit1, m2 = fit2), type = "predictive", ndraws = 1000)
bayes_model_average <- function(fits, newdata = NULL, weights = NULL,
                                method = c("stacking", "pseudobma+", "pseudobma"),
                                type = c("mean", "predictive"), level = 0.95,
                                ndraws = NULL, seed = 20260824, ...) {
  fits <- .baf_named_fit_list(fits)
  if (length(fits) < 2L) .baf_stop("Supply at least two models.")
  method <- match.arg(method); type <- match.arg(type)
  if (is.null(weights)) weights <- bayes_model_weights(fits, method = method, seed = seed, ...)
  w <- .baf_normalize_weights(weights, names(fits))
  pred <- lapply(fits, function(x) bayes_predict(x, newdata = newdata, type = type, ndraws = ndraws, seed = seed))
  mats <- lapply(pred, function(x) x$draws)
  if (!all(vapply(mats, function(x) length(dim(x)) == 2L, logical(1)))) {
    .baf_stop("Version 1.1.0 model averaging currently requires two-dimensional prediction-draw matrices.")
  }
  nr <- vapply(mats, nrow, integer(1)); nc <- vapply(mats, ncol, integer(1))
  if (length(unique(nc)) != 1L) .baf_stop("All candidate models must predict the same number of rows.")
  S <- min(nr)
  if (!is.null(ndraws)) S <- min(S, as.integer(ndraws))
  if (!is.finite(S) || S < 2L) .baf_stop("At least two posterior draws are required from every model.")
  mats <- lapply(mats, function(x) x[seq_len(S), , drop = FALSE])
  weighted_mean_draws <- matrix(0, S, nc[1])
  for (i in seq_along(mats)) weighted_mean_draws <- weighted_mean_draws + w[i] * mats[[i]]
  set.seed(seed)
  component <- sample.int(length(mats), size = S, replace = TRUE, prob = w)
  mixture <- matrix(NA_real_, S, nc[1])
  for (i in seq_len(S)) mixture[i, ] <- mats[[component[i]]][i, ]
  summary <- .baf_prediction_summary(mixture, level = level)
  out <- list(summary = summary, draws = mixture, weighted_mean_draws = weighted_mean_draws,
              component = component, weights = w, model_names = names(fits),
              method = if (inherits(weights, "bayes_model_weights")) weights$method else "user-supplied",
              type = type, newdata = pred[[1]]$newdata, credible_mass = level,
              seed = seed, fits = fits)
  class(out) <- "bayes_model_average"
  out
}

#' Run projection predictive variable selection
#'
#' Uses `projpred` with a brms reference model. Cross-validated search is the
#' default because it separates model reduction from optimistic in-sample
#' performance assessment more effectively than a single-data search.
#'
#' @param fit A brms-backed reference `bayes_fit`.
#' @param cross_validate Logical; use `projpred::cv_varsel()` if `TRUE`.
#' @param cv_method `"LOO"` or `"kfold"` for cross-validated selection.
#' @param K Number of folds when `cv_method = "kfold"`.
#' @param method Search method, `"forward"` or `"L1"`.
#' @param nterms_max Optional maximum number of predictor terms.
#' @param validate_search Logical; cross-validate the search path when possible.
#' @param seed Random seed passed to projpred.
#' @param ... Additional arguments passed to `varsel()` or `cv_varsel()`.
#' @return A `bayes_projection` object.
#' @export
#' @examples
#' # Example 1: cross-validated forward projection search
#' if (FALSE) bayes_projection_select(reference_fit)
#' # Example 2: K-fold projection selection
#' if (FALSE) bayes_projection_select(reference_fit, cv_method = "kfold", K = 5)
#' # Example 3: faster non-cross-validated L1 search for exploration
#' if (FALSE) bayes_projection_select(reference_fit, cross_validate = FALSE, method = "L1", nterms_max = 8)
bayes_projection_select <- function(fit, cross_validate = TRUE,
                                    cv_method = c("LOO", "kfold"), K = 10L,
                                    method = c("forward", "L1"), nterms_max = NULL,
                                    validate_search = TRUE, seed = 20260824, ...) {
  if (!inherits(fit, "bayes_fit") || fit$engine != "brms") {
    .baf_stop("Projection predictive selection requires a brms-backed bayes_fit reference model.")
  }
  .baf_require("projpred", "for projection predictive variable selection")
  cv_method <- match.arg(cv_method); method <- match.arg(method)
  ref <- projpred::get_refmodel(fit$backend_fit$fit)
  if (isTRUE(cross_validate)) {
    args <- list(object = ref, cv_method = cv_method, method = method,
                 nterms_max = nterms_max, validate_search = isTRUE(validate_search), seed = seed)
    if (identical(cv_method, "kfold")) args$K <- as.integer(K)
    sel <- do.call(projpred::cv_varsel, c(args, list(...)))
  } else {
    sel <- projpred::varsel(ref, method = method, nterms_max = nterms_max, seed = seed, ...)
  }
  ranking <- tryCatch(projpred::ranking(sel), error = function(e) character())
  suggested <- tryCatch(projpred::suggest_size(sel), error = function(e) NA_real_)
  out <- list(selection = sel, reference = ref, reference_fit = fit,
              ranking = ranking, suggested_size = suggested,
              cross_validate = isTRUE(cross_validate), cv_method = if (cross_validate) cv_method else NA_character_,
              K = if (cross_validate && cv_method == "kfold") as.integer(K) else NA_integer_,
              method = method, nterms_max = nterms_max, validate_search = isTRUE(validate_search), seed = seed)
  class(out) <- "bayes_projection"
  out
}

#' Summarize a projection predictive selection path
#'
#' @param object A `bayes_projection` object.
#' @param stat Performance statistic passed to `projpred::suggest_size()`.
#' @param pct Permitted utility sacrifice used by the projpred heuristic.
#' @param ... Passed to projpred summary and suggestion methods.
#' @return A list with ranking, suggested size, and projpred summary.
#' @export
#' @examples
#' # Example 1: summarize a local projection-selection object
#' if (FALSE) bayes_projection_summary(projection)
#' # Example 2: use a different performance statistic
#' if (FALSE) bayes_projection_summary(projection, stat = "rmse")
#' # Example 3: allow a small predictive sacrifice for simplicity
#' if (FALSE) bayes_projection_summary(projection, pct = 0.05)
bayes_projection_summary <- function(object, stat = "elpd", pct = 0, ...) {
  if (!inherits(object, "bayes_projection")) .baf_stop("'object' must be a bayes_projection.")
  .baf_require("projpred", "for projection predictive summaries")
  sug <- tryCatch(projpred::suggest_size(object$selection, stat = stat, pct = pct, ...), error = function(e) NA_real_)
  sm <- summary(object$selection, ...)
  list(ranking = object$ranking, suggested_size = sug, performance = sm,
       note = "suggest_size() is a heuristic; inspect the full predictive performance path and scientific measurement costs before fixing model size.")
}

#' Predict from a projection-selected submodel
#'
#' @param object A `bayes_projection` object.
#' @param newdata New predictor data accepted by projpred.
#' @param nterms Number of selected terms. Defaults to the stored suggested size.
#' @param ndraws Number of projected posterior draws.
#' @param seed Random seed.
#' @param ... Passed to `projpred::project()` or `projpred::proj_predict()`.
#' @return A list containing the projection object and predictive draws.
#' @export
#' @examples
#' # Example 1: predict from the suggested submodel size
#' if (FALSE) bayes_projection_predict(projection, newdata = new_x)
#' # Example 2: explicitly project to five terms
#' if (FALSE) bayes_projection_predict(projection, newdata = new_x, nterms = 5)
#' # Example 3: retain more projected draws
#' if (FALSE) bayes_projection_predict(projection, newdata = new_x, ndraws = 1000)
bayes_projection_predict <- function(object, newdata, nterms = NULL,
                                     ndraws = 400L, seed = 20260824, ...) {
  if (!inherits(object, "bayes_projection")) .baf_stop("'object' must be a bayes_projection.")
  if (!is.data.frame(newdata)) .baf_stop("'newdata' must be a data frame.")
  .baf_require("projpred", "for projected prediction")
  if (is.null(nterms)) nterms <- object$suggested_size
  if (!is.finite(nterms) || nterms < 0) .baf_stop("A finite non-negative 'nterms' is required; choose it after inspecting the selection path.")
  prj <- projpred::project(object$selection, nterms = as.integer(nterms), ndraws = as.integer(ndraws), seed = seed, ...)
  pred <- projpred::proj_predict(prj, newdata = newdata)
  list(projection = prj, draws = pred, nterms = as.integer(nterms), newdata = newdata, seed = seed)
}

.baf_as_utility_matrix <- function(x, actions = NULL) {
  if (inherits(x, "bayes_utility")) return(x$draws)
  if (is.data.frame(x)) x <- as.matrix(x)
  if (!is.matrix(x) || !is.numeric(x) || nrow(x) < 2L || ncol(x) < 2L) {
    .baf_stop("Utility input must be a numeric draws-by-actions matrix with at least two rows and two actions.")
  }
  if (any(!is.finite(x))) .baf_stop("Utility draws must be finite.")
  if (!is.null(actions)) {
    if (length(actions) != ncol(x)) .baf_stop("'actions' must have one label per utility column.")
    colnames(x) <- as.character(actions)
  }
  if (is.null(colnames(x))) colnames(x) <- paste0("action", seq_len(ncol(x)))
  x
}

#' Convert posterior outcomes into utility draws
#'
#' Provides a transparent utility layer for agronomic decisions. By default,
#' utility is linear in outcome value minus action-specific cost. A custom
#' utility function may be supplied for risk aversion or nonlinear preferences.
#'
#' @param outcome_draws Numeric draws-by-actions matrix.
#' @param value_per_unit Numeric scalar converting the outcome to value.
#' @param action_costs Numeric scalar or one cost per action.
#' @param utility_fun Optional function receiving `(outcome, action, value_per_unit, cost)`.
#' @param actions Optional action labels.
#' @return A `bayes_utility` object.
#' @export
#' @examples
#' # Example 1: gross-margin utility from posterior yield draws
#' y <- cbind(Control = rnorm(1000, 5.0, .4), Fertilized = rnorm(1000, 6.0, .5))
#' bayes_utility(y, value_per_unit = 1200, action_costs = c(0, 650))
#' # Example 2: zero-cost scientific utility
#' bayes_utility(y, value_per_unit = 1, action_costs = 0)
#' # Example 3: risk-averse square-root utility on positive net returns
#' bayes_utility(y, 1200, c(0,650), utility_fun = function(outcome, action, value_per_unit, cost) sqrt(pmax(value_per_unit*outcome-cost, 0)))
bayes_utility <- function(outcome_draws, value_per_unit = 1, action_costs = 0,
                          utility_fun = NULL, actions = NULL) {
  x <- .baf_as_utility_matrix(outcome_draws, actions = actions)
  if (!is.numeric(value_per_unit) || length(value_per_unit) != 1L || !is.finite(value_per_unit)) .baf_stop("'value_per_unit' must be one finite numeric value.")
  if (length(action_costs) == 1L) action_costs <- rep(action_costs, ncol(x))
  if (!is.numeric(action_costs) || length(action_costs) != ncol(x) || any(!is.finite(action_costs))) .baf_stop("'action_costs' must be finite and have length 1 or one value per action.")
  if (is.null(utility_fun)) {
    u <- sweep(value_per_unit * x, 2, action_costs, "-")
  } else {
    if (!is.function(utility_fun)) .baf_stop("'utility_fun' must be a function.")
    u <- matrix(NA_real_, nrow(x), ncol(x), dimnames = dimnames(x))
    for (j in seq_len(ncol(x))) u[, j] <- utility_fun(x[, j], colnames(x)[j], value_per_unit, action_costs[j])
    if (any(!is.finite(u))) .baf_stop("The custom utility function returned non-finite values.")
  }
  colnames(u) <- colnames(x)
  out <- list(draws = u, outcome_draws = x, actions = colnames(x),
              value_per_unit = value_per_unit, action_costs = stats::setNames(action_costs, colnames(x)),
              custom_utility = !is.null(utility_fun))
  class(out) <- "bayes_utility"
  out
}

#' Choose an action from posterior utility draws
#'
#' Computes expected utility, probability that each action is optimal, and
#' expected regret. The action with the highest expected utility is the default
#' Bayes action under the supplied utility function.
#'
#' @param utility A `bayes_utility` object or numeric draws-by-actions matrix.
#' @param actions Optional action labels when `utility` is a plain matrix.
#' @return A `bayes_decision` object.
#' @export
#' @examples
#' # Example 1: choose between two treatment utilities
#' u <- cbind(A = rnorm(1000, 100, 15), B = rnorm(1000, 110, 30))
#' bayes_decision(u)
#' # Example 2: decision from a bayes_utility object
#' y <- cbind(Control = rnorm(1000,5,.4), N100 = rnorm(1000,6,.5))
#' bayes_decision(bayes_utility(y, 1200, c(0,500)))
#' # Example 3: extract the recommended action
#' bayes_decision(u)$recommended_action
bayes_decision <- function(utility, actions = NULL) {
  u <- .baf_as_utility_matrix(utility, actions = actions)
  eu <- colMeans(u)
  best_draw <- max.col(u, ties.method = "first")
  pbest <- tabulate(best_draw, nbins = ncol(u)) / nrow(u)
  best_u <- apply(u, 1, max)
  regret <- matrix(best_u, nrow(u), ncol(u)) - u
  er <- colMeans(regret)
  tab <- data.frame(action = colnames(u), expected_utility = as.numeric(eu),
                    probability_optimal = pbest, expected_regret = er,
                    stringsAsFactors = FALSE)
  tab <- tab[order(-tab$expected_utility), , drop = FALSE]
  out <- list(table = tab, recommended_action = tab$action[1],
              expected_utility = eu, probability_optimal = stats::setNames(pbest, colnames(u)),
              expected_regret = stats::setNames(er, colnames(u)), utility_draws = u,
              current_value = max(eu))
  class(out) <- "bayes_decision"
  out
}

#' Compute expected regret for each action
#'
#' @param object A `bayes_decision`, `bayes_utility`, or utility matrix.
#' @return A data frame ordered from smallest to largest expected regret.
#' @export
#' @examples
#' # Example 1: regret from a decision object
#' u <- cbind(A = rnorm(1000,10,2), B = rnorm(1000,11,4))
#' bayes_expected_regret(bayes_decision(u))
#' # Example 2: regret directly from a utility matrix
#' bayes_expected_regret(u)
#' # Example 3: confirm that the selected Bayes action minimizes expected regret
#' head(bayes_expected_regret(u), 1)
bayes_expected_regret <- function(object) {
  dec <- if (inherits(object, "bayes_decision")) object else bayes_decision(object)
  out <- data.frame(action = names(dec$expected_regret), expected_regret = as.numeric(dec$expected_regret), stringsAsFactors = FALSE)
  out[order(out$expected_regret), , drop = FALSE]
}

#' Compute the expected value of perfect information
#'
#' EVPI is the expected utility with perfect knowledge of the uncertain state
#' minus the utility of the best action under current information. It therefore
#' places an upper bound on what a decision maker should pay for perfect
#' information under the specified utility function.
#'
#' @param utility A utility object or draws-by-actions utility matrix.
#' @param information_cost Optional cost of obtaining perfect information.
#' @return A one-row data frame with EVPI and net EVPI.
#' @export
#' @examples
#' # Example 1: EVPI for two uncertain actions
#' u <- cbind(A = rnorm(2000,100,20), B = rnorm(2000,105,25))
#' bayes_value_of_information(u)
#' # Example 2: net value after a proposed information cost
#' bayes_value_of_information(u, information_cost = 4)
#' # Example 3: EVPI from a bayes_utility object
#' bayes_value_of_information(bayes_utility(u))
bayes_value_of_information <- function(utility, information_cost = 0) {
  u <- .baf_as_utility_matrix(utility)
  if (!is.numeric(information_cost) || length(information_cost) != 1L || !is.finite(information_cost) || information_cost < 0) .baf_stop("'information_cost' must be one non-negative finite value.")
  current <- max(colMeans(u))
  perfect <- mean(apply(u, 1, max))
  evpi <- max(0, perfect - current)
  data.frame(current_expected_utility = current,
             expected_utility_with_perfect_information = perfect,
             evpi = evpi, information_cost = information_cost,
             net_evpi = evpi - information_cost,
             stringsAsFactors = FALSE)
}

#' Compute expected value of sample information from nested simulation output
#'
#' The input `conditional_expected_utility` must contain one row per simulated
#' future dataset and one column per action. Each cell is the expected utility
#' of that action after updating with the corresponding future dataset. This
#' explicit contract prevents raw posterior draws from being mistaken for EVSI
#' inputs.
#'
#' @param current_utility Current posterior utility draws by action.
#' @param conditional_expected_utility Matrix of conditional expected utilities
#'   after simulated future datasets.
#' @param information_cost Cost of the proposed sample or study.
#' @return A one-row data frame with EVSI and net EVSI.
#' @export
#' @examples
#' # Example 1: synthetic nested-simulation summary
#' cur <- cbind(A = rnorm(1000,100,12), B = rnorm(1000,103,16))
#' fut <- cbind(A = rnorm(300,100,4), B = rnorm(300,104,5))
#' bayes_evsi(cur, fut)
#' # Example 2: subtract a proposed sampling cost
#' bayes_evsi(cur, fut, information_cost = 1.5)
#' # Example 3: compare EVSI with the perfect-information upper bound
#' c(evsi = bayes_evsi(cur,fut)$evsi, evpi = bayes_value_of_information(cur)$evpi)
bayes_evsi <- function(current_utility, conditional_expected_utility,
                       information_cost = 0) {
  cur <- .baf_as_utility_matrix(current_utility)
  fut <- .baf_as_utility_matrix(conditional_expected_utility)
  if (ncol(cur) != ncol(fut)) .baf_stop("Current and future utility matrices must contain the same actions.")
  if (!identical(colnames(cur), colnames(fut))) {
    if (setequal(colnames(cur), colnames(fut))) fut <- fut[, colnames(cur), drop = FALSE]
    else .baf_stop("Current and future utility matrices must use the same action labels.")
  }
  if (!is.numeric(information_cost) || length(information_cost) != 1L || !is.finite(information_cost) || information_cost < 0) .baf_stop("'information_cost' must be one non-negative finite value.")
  current <- max(colMeans(cur))
  with_sample <- mean(apply(fut, 1, max))
  evsi <- max(0, with_sample - current)
  evpi <- bayes_value_of_information(cur)$evpi
  data.frame(current_expected_utility = current,
             expected_utility_with_sample_information = with_sample,
             evsi = evsi, evpi_upper_bound = evpi,
             information_cost = information_cost,
             net_evsi = evsi - information_cost,
             evsi_exceeds_evpi_flag = evsi > evpi + sqrt(.Machine$double.eps),
             stringsAsFactors = FALSE)
}

#' Make an agronomic treatment decision directly from a fitted model
#'
#' Converts posterior population-level treatment means into utility using a
#' value per response unit and treatment-specific costs, then computes expected
#' utility, probability of optimality, regret, and EVPI.
#'
#' @param fit Posterior-estimation `bayes_fit`.
#' @param factor Treatment factor to compare.
#' @param value_per_unit Value of one response unit.
#' @param costs Named or ordered treatment costs.
#' @return A `bayes_treatment_decision` object.
#' @export
#' @examples
#' # Example 1: native CRD teaching decision
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"), draws = 1000)
#' bayes_treatment_decision(f, "treatment", value_per_unit = 1000, costs = 0)
#' # Example 2: treatment-specific costs
#' bayes_treatment_decision(f, "treatment", 1000, costs = c(0, 120, 240, 360))
#' # Example 3: inspect expected regret
#' bayes_expected_regret(bayes_treatment_decision(f, "treatment", 1000, costs = 0)$decision)
bayes_treatment_decision <- function(fit, factor, value_per_unit = 1, costs = 0) {
  md <- .baf_population_draws(fit, factor)
  lev <- colnames(md)
  if (length(costs) == 1L) costs <- rep(costs, length(lev))
  if (!is.null(names(costs))) costs <- costs[lev]
  util <- bayes_utility(md, value_per_unit = value_per_unit, action_costs = costs, actions = lev)
  dec <- bayes_decision(util)
  voi <- bayes_value_of_information(util)
  out <- list(factor = factor, treatment_draws = md, utility = util,
              decision = dec, value_of_information = voi,
              recommended_action = dec$recommended_action,
              value_per_unit = value_per_unit, costs = stats::setNames(as.numeric(costs), lev))
  class(out) <- "bayes_treatment_decision"
  out
}

#' Sensitivity of treatment decisions to economic assumptions
#'
#' Repeats a linear-utility treatment decision over multiple values per response
#' unit. Treatment costs remain fixed, allowing the action boundary to be seen
#' directly rather than hidden inside a single price assumption.
#'
#' @param fit Posterior-estimation `bayes_fit`.
#' @param factor Treatment factor.
#' @param value_grid Numeric vector of response-unit values.
#' @param costs Treatment-specific costs.
#' @return A data frame of recommended action, expected utility, and EVPI by scenario.
#' @export
#' @examples
#' # Example 1: teaching sensitivity grid
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"), draws = 800)
#' bayes_decision_sensitivity(f, "treatment", c(500, 1000, 1500), costs = 0)
#' # Example 2: include differential treatment costs
#' bayes_decision_sensitivity(f, "treatment", c(500,1000), costs = c(0,100,200,300))
#' # Example 3: dense scenario grid
#' head(bayes_decision_sensitivity(f, "treatment", seq(400, 1600, by = 200), costs = 0))
bayes_decision_sensitivity <- function(fit, factor, value_grid, costs = 0) {
  if (!is.numeric(value_grid) || !length(value_grid) || any(!is.finite(value_grid))) .baf_stop("'value_grid' must contain finite numeric values.")
  out <- lapply(value_grid, function(v) {
    z <- bayes_treatment_decision(fit, factor, value_per_unit = v, costs = costs)
    top <- z$decision$table[1, ]
    data.frame(value_per_unit = v, recommended_action = top$action,
               expected_utility = top$expected_utility,
               probability_optimal = top$probability_optimal,
               expected_regret = top$expected_regret,
               evpi = z$value_of_information$evpi,
               stringsAsFactors = FALSE)
  })
  do.call(rbind, out)
}

# Print methods -------------------------------------------------------------

#' @export
print.bayes_model_weights <- function(x, ...) {
  cat("bayesAgriFlow model weights\n")
  cat("Method: ", x$method, "\n", sep = "")
  print(data.frame(model = names(x$weights), weight = as.numeric(x$weights), row.names = NULL), ...)
  invisible(x)
}

#' @export
print.bayes_model_average <- function(x, ...) {
  cat("bayesAgriFlow model-averaged prediction\n")
  cat("Weighting method: ", x$method, "\n", sep = "")
  print(data.frame(model = names(x$weights), weight = as.numeric(x$weights), row.names = NULL), ...)
  cat("Prediction rows: ", nrow(x$summary), "; mixture draws: ", nrow(x$draws), "\n", sep = "")
  invisible(x)
}

#' @export
print.bayes_projection <- function(x, ...) {
  cat("bayesAgriFlow projection predictive selection\n")
  cat("Search: ", x$method, "; cross-validated: ", x$cross_validate, "\n", sep = "")
  cat("Suggested size: ", x$suggested_size, "\n", sep = "")
  if (length(x$ranking)) print(x$ranking, ...)
  invisible(x)
}

#' @export
print.bayes_utility <- function(x, ...) {
  cat("bayesAgriFlow posterior utility draws\n")
  print(data.frame(action = colnames(x$draws), expected_utility = colMeans(x$draws), row.names = NULL), ...)
  invisible(x)
}

#' @export
print.bayes_decision <- function(x, ...) {
  cat("bayesAgriFlow Bayesian decision\n")
  cat("Recommended action: ", x$recommended_action, "\n", sep = "")
  print(x$table, row.names = FALSE, ...)
  invisible(x)
}

#' @export
print.bayes_treatment_decision <- function(x, ...) {
  cat("bayesAgriFlow agronomic treatment decision\n")
  cat("Factor: ", x$factor, "\n", sep = "")
  cat("Recommended action: ", x$recommended_action, "\n", sep = "")
  print(x$decision$table, row.names = FALSE, ...)
  cat("EVPI: ", signif(x$value_of_information$evpi, 5), "\n", sep = "")
  invisible(x)
}
