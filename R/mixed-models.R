#' Specify a general Bayesian mixed-effects model
#'
#' This wrapper keeps fixed effects and grouping structure explicit while
#' delegating posterior sampling to the brms/Stan backend.
#'
#' @param data A data frame.
#' @param response Response column.
#' @param fixed One-sided fixed-effects formula or character vector.
#' @param group Character vector of random-intercept grouping factors.
#' @param random_slopes Named list mapping grouping factors to slope predictors.
#' @param nested Optional list of nested grouping chains.
#' @param crossed Optional character vector of crossed grouping factors.
#' @param residual_group Optional factor defining heterogeneous residual SDs.
#' @param family `"gaussian"` or `"student"` for this convenience wrapper.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: random intercept and random slope by block
#' d <- bayes_teaching_data("mixed")
#' bayes_mixed(d, "yield", ~ nitrogen, group = "block",
#'             random_slopes = list(block = "nitrogen"))
#'
#' # Example 2: Student-t mixed model
#' bayes_mixed(d, "yield", ~ nitrogen, group = "block", family = "student")
#'
#' # Example 3: heterogeneous residual variation by nitrogen class
#' dh <- bayes_teaching_data("heterogeneous")
#' bayes_mixed(dh, "yield", ~ treatment, group = "block",
#'             residual_group = "treatment")
bayes_mixed <- function(data, response, fixed, group = NULL,
                        random_slopes = NULL, nested = NULL, crossed = NULL,
                        residual_group = NULL,
                        family = c("gaussian", "student")) {
  family <- match.arg(family)
  bayes_design(
    data = data, response = response, fixed = fixed, group = group,
    random_slopes = random_slopes, nested = nested, crossed = crossed,
    residual_group = residual_group, family = family, type = "mixed"
  )
}

#' Specify a repeated-measures Bayesian mixed model
#'
#' @param data A data frame.
#' @param response Response column.
#' @param subject Repeated experimental-unit identifier.
#' @param time Numeric time variable.
#' @param treatment Optional between- or within-unit treatment factor.
#' @param fixed Optional one-sided fixed-effects formula. When omitted, the
#'   wrapper uses `time` alone or `treatment * time`.
#' @param block Optional block factor added as a random intercept.
#' @param random_slope Include a subject-specific time slope.
#' @param residual_group Optional factor defining heterogeneous residual SDs.
#' @param correlation `"none"` or `"ar1"`.
#' @param family `"gaussian"` or `"student"`. AR(1) is restricted to Gaussian
#'   models in version 1.3.0.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: random-intercept repeated-measures model
#' d <- bayes_teaching_data("repeated")
#' bayes_repeated(d, "height", "plot_id", "time", "treatment",
#'                random_slope = FALSE)
#'
#' # Example 2: subject-specific time slopes
#' bayes_repeated(d, "height", "plot_id", "time", "treatment",
#'                random_slope = TRUE)
#'
#' # Example 3: AR(1) residual dependence
#' bayes_repeated(d, "height", "plot_id", "time", "treatment",
#'                correlation = "ar1")
bayes_repeated <- function(data, response, subject, time, treatment = NULL,
                           fixed = NULL, block = NULL, random_slope = TRUE,
                           residual_group = NULL,
                           correlation = c("none", "ar1"),
                           family = c("gaussian", "student")) {
  correlation <- match.arg(correlation)
  family <- match.arg(family)
  if (is.null(fixed)) {
    rhs <- if (is.null(treatment)) time else paste0(treatment, " * ", time)
    fixed <- stats::as.formula(paste("~", rhs))
  }
  groups <- unique(Filter(Negate(is.null), c(subject, block)))
  slopes <- if (isTRUE(random_slope)) stats::setNames(list(time), subject) else NULL
  bayes_design(
    data = data, response = response, treatment = treatment, block = block,
    fixed = fixed, group = groups, random_slopes = slopes,
    subject = subject, time = time, residual_group = residual_group,
    correlation = correlation, family = family, type = "repeated"
  )
}

#' Specify a Bayesian split-split-plot design
#'
#' @param data A data frame.
#' @param response Response column.
#' @param block Block factor.
#' @param whole_plot Whole-plot treatment factor.
#' @param subplot Subplot treatment factor.
#' @param subsubplot Sub-subplot treatment factor.
#' @param whole_plot_id Unique whole-plot experimental-unit identifier.
#' @param subplot_id Unique subplot experimental-unit identifier.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: create the teaching split-split plot
#' d <- bayes_teaching_data("split_split")
#' bayes_split_split_plot(d, "yield", "block", "irrigation", "cultivar",
#'                       "bioinput", "whole_plot_id", "subplot_id")
#'
#' # Example 2: inspect the experimental-unit audit
#' des <- bayes_split_split_plot(d, "yield", "block", "irrigation", "cultivar",
#'                              "bioinput", "whole_plot_id", "subplot_id")
#' bayes_design_audit(des)
#'
#' # Example 3: inspect backend routing
#' bayes_plan(des)
bayes_split_split_plot <- function(data, response, block, whole_plot, subplot,
                                   subsubplot, whole_plot_id, subplot_id) {
  bayes_design(
    data = data, response = response, block = block, whole_plot = whole_plot,
    subplot = subplot, subsubplot = subsubplot, whole_plot_id = whole_plot_id,
    subplot_id = subplot_id, type = "split_split"
  )
}

#' Specify a Bayesian strip-plot design
#'
#' @param data A data frame.
#' @param response Response column.
#' @param block Block factor.
#' @param strip_row Treatment factor assigned to row-oriented strips.
#' @param strip_column Treatment factor assigned to column-oriented strips.
#' @param strip_row_id Unique row-strip experimental-unit identifier.
#' @param strip_column_id Unique column-strip experimental-unit identifier.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: create a strip-plot design
#' d <- bayes_teaching_data("strip_plot")
#' bayes_strip_plot(d, "yield", "block", "nitrogen", "irrigation",
#'                  "row_strip_id", "column_strip_id")
#'
#' # Example 2: audit strip randomization
#' des <- bayes_strip_plot(d, "yield", "block", "nitrogen", "irrigation",
#'                         "row_strip_id", "column_strip_id")
#' bayes_design_audit(des)
#'
#' # Example 3: inspect the compiled plan
#' bayes_plan(des)
bayes_strip_plot <- function(data, response, block, strip_row, strip_column,
                             strip_row_id, strip_column_id) {
  bayes_design(
    data = data, response = response, block = block,
    strip_row = strip_row, strip_column = strip_column,
    strip_row_id = strip_row_id, strip_column_id = strip_column_id,
    type = "strip_plot"
  )
}

#' Specify a generalized linear mixed model
#'
#' @param data A data frame.
#' @param response Response column.
#' @param fixed One-sided fixed-effects formula or character vector.
#' @param group Character vector of random-intercept grouping factors.
#' @param family One of `"bernoulli"`, `"binomial"`, `"poisson"`,
#'   `"negbinomial"`, `"gamma"`, `"lognormal"`, or `"beta"`.
#' @param random_slopes Optional named list of random slopes.
#' @param nested Optional nested grouping chains.
#' @param crossed Optional crossed grouping factors.
#' @param trials Binomial trials column.
#' @param exposure Positive exposure column for count-rate models.
#' @param link Optional link override.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: negative-binomial insect counts with random block effects
#' dc <- bayes_teaching_data("glmm_count")
#' bayes_glmm(dc, "insects", ~ treatment, "block", family = "negbinomial")
#'
#' # Example 2: binomial disease incidence
#' db <- bayes_teaching_data("glmm_binomial")
#' bayes_glmm(db, "infected", ~ treatment, "block", family = "binomial",
#'            trials = "plants")
#'
#' # Example 3: Poisson model with an exposure offset
#' dc$exposure <- 10
#' bayes_glmm(dc, "insects", ~ treatment, "block", family = "poisson",
#'            exposure = "exposure")
bayes_glmm <- function(data, response, fixed, group,
                       family = c("bernoulli", "binomial", "poisson",
                                  "negbinomial", "gamma", "lognormal", "beta",
                                  "zero_inflated_negbinomial",
                                  "hurdle_negbinomial", "hurdle_gamma",
                                  "beta_binomial"),
                       random_slopes = NULL, nested = NULL, crossed = NULL,
                       trials = NULL, exposure = NULL, link = NULL) {
  family <- match.arg(family)
  bayes_design(
    data = data, response = response, fixed = fixed, group = group,
    random_slopes = random_slopes, nested = nested, crossed = crossed,
    trials = trials, exposure = exposure, family = family, link = link,
    type = "glmm"
  )
}

#' Add or replace a heterogeneous residual-variance structure
#'
#' @param design A Gaussian or Student-t `bayes_design`.
#' @param variance_by Factor defining groups with distinct residual SDs. Use
#'   `NULL` to remove the heterogeneous structure.
#' @return An updated `bayes_design`.
#' @export
#' @examples
#' # Example 1: treatment-specific residual SDs
#' d <- bayes_teaching_data("heterogeneous")
#' des <- bayes_mixed(d, "yield", ~ treatment, group = "block")
#' bayes_residual_structure(des, "treatment")
#'
#' # Example 2: remove the residual grouping
#' des2 <- bayes_residual_structure(des, "treatment")
#' bayes_residual_structure(des2, NULL)
#'
#' # Example 3: inspect the resulting routing
#' bayes_plan(bayes_residual_structure(des, "treatment"))
bayes_residual_structure <- function(design, variance_by = NULL) {
  if (!inherits(design, "bayes_design")) .baf_stop("'design' must be a bayes_design.")
  if (!design$family %in% c("gaussian", "student")) {
    .baf_stop("Heterogeneous residual sigma requires a Gaussian or Student-t design in version 1.3.0.")
  }
  if (!is.null(variance_by)) {
    variance_by <- .baf_resolve_name(design$data, variance_by, "variance_by")
    if (!is.factor(design$data[[variance_by]])) design$data[[variance_by]] <- factor(design$data[[variance_by]])
  }
  design$roles$residual_group <- variance_by
  design$version <- "1.1.0"
  design
}

#' Describe response families available in version 1.3.0
#'
#' @param family Optional family name used to filter the table.
#' @return A data frame describing response support and default links.
#' @export
#' @examples
#' # Example 1: all families
#' bayes_family_info()
#' # Example 2: count families
#' subset(bayes_family_info(), family %in% c("poisson", "negbinomial"))
#' # Example 3: inspect the binomial route
#' bayes_family_info("binomial")
bayes_family_info <- function(family = NULL) {
  out <- data.frame(
    family = c("gaussian", "student", "bernoulli", "binomial", "poisson",
               "negbinomial", "gamma", "lognormal", "beta"),
    default_link = c("identity", "identity", "logit", "logit", "log", "log",
                     "log", "identity", "logit"),
    response = c(
      "continuous real", "continuous real with heavier tails", "binary 0/1",
      "successes out of trials", "non-negative counts", "overdispersed non-negative counts",
      "positive continuous", "positive continuous", "continuous proportion in (0,1)"
    ),
    engine = c("native or brms", rep("brms", 8)),
    stringsAsFactors = FALSE
  )
  if (!is.null(family)) out <- out[out$family %in% family, , drop = FALSE]
  rownames(out) <- NULL
  out
}

#' Summarize posterior variance components and dependence parameters
#'
#' @param fit A `bayes_fit` from a posterior-estimation engine.
#' @param level Credible interval mass.
#' @return A data frame for group SDs, correlations, residual sigma, and AR
#'   parameters when they exist.
#' @export
#' @examples
#' # Example 1: function is intended for a local brms mixed fit
#' if (FALSE) bayes_variance_components(mixed_fit)
#' # Example 2: request 90 percent intervals
#' if (FALSE) bayes_variance_components(mixed_fit, level = 0.90)
#' # Example 3: repeated-measures dependence parameters
#' if (FALSE) bayes_variance_components(repeated_fit)
bayes_variance_components <- function(fit, level = 0.95) {
  if (!inherits(fit, "bayes_fit")) .baf_stop("'fit' must be a bayes_fit.")
  if (fit$engine != "brms") .baf_stop("Variance-component summaries in version 1.3.0 require a brms fit.")
  dr <- .baf_parameter_draws(fit)
  keep <- grepl("^(sd_|cor_|ar|sigma$|b_sigma_|shape$|phi$|sdgp_|lscale_|rescor_)", colnames(dr))
  if (!any(keep)) .baf_stop("No variance or dependence parameters were found.")
  x <- dr[, keep, drop = FALSE]
  alpha <- (1 - level) / 2
  ans <- lapply(seq_len(ncol(x)), function(j) {
    q <- stats::quantile(x[, j], c(alpha, 0.5, 1 - alpha), names = FALSE)
    data.frame(parameter = colnames(x)[j], mean = mean(x[, j]), median = q[2],
               sd = stats::sd(x[, j]), lower = q[1], upper = q[3],
               stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, ans)
  rownames(out) <- NULL
  out
}

#' Extract group-level posterior effects from a brms model
#'
#' @param fit A brms-backed `bayes_fit`.
#' @param group Optional grouping-factor name.
#' @param level Credible interval mass.
#' @return The corresponding `brms::ranef()` summary.
#' @export
#' @examples
#' # Example 1: all grouping factors
#' if (FALSE) bayes_random_effects(mixed_fit)
#' # Example 2: one grouping factor
#' if (FALSE) bayes_random_effects(mixed_fit, "block")
#' # Example 3: 90 percent intervals
#' if (FALSE) bayes_random_effects(mixed_fit, level = 0.90)
bayes_random_effects <- function(fit, group = NULL, level = 0.95) {
  if (!inherits(fit, "bayes_fit") || fit$engine != "brms") {
    .baf_stop("'fit' must be a brms-backed bayes_fit.")
  }
  .baf_require("brms", "for group-level posterior summaries")
  probs <- c((1 - level) / 2, 1 - (1 - level) / 2)
  out <- brms::ranef(fit$backend_fit$fit, summary = TRUE, probs = probs)
  if (!is.null(group)) {
    if (!group %in% names(out)) .baf_stop("Unknown grouping factor: ", group)
    return(out[[group]])
  }
  out
}

#' Compute PSIS-LOO for a brms-backed model
#'
#' @param fit A brms-backed `bayes_fit`.
#' @param ... Passed to `brms::loo()`.
#' @return A `loo` object.
#' @export
#' @examples
#' # Example 1: compute LOO after a local mixed-model fit
#' if (FALSE) bayes_loo(mixed_fit)
#' # Example 2: save pointwise information
#' if (FALSE) bayes_loo(mixed_fit, pointwise = TRUE)
#' # Example 3: inspect Pareto-k diagnostics
#' if (FALSE) loo::pareto_k_table(bayes_loo(mixed_fit))
bayes_loo <- function(fit, ...) {
  if (!inherits(fit, "bayes_fit")) .baf_stop("'fit' must be a bayes_fit.")
  if (fit$engine == "brms") {
    .baf_require("brms", "for PSIS-LOO")
    .baf_require("loo", "for PSIS-LOO diagnostics")
    return(brms::loo(fit$backend_fit$fit, ...))
  }
  if (fit$engine == "pymc") {
    mod <- .baf_pymc_module()
    return(as.data.frame(mod$loo_summary(fit$backend_fit$python_fit)))
  }
  .baf_stop("PSIS-LOO requires a brms- or PyMC-backed bayes_fit in version 1.3.0.")
}

#' Compare brms-backed models by PSIS-LOO
#'
#' Models must use the same response columns, row order, shared data columns,
#' and trials/exposure definitions. Predictor sets can differ. Include stable
#' observation IDs as shared columns when rows could otherwise be ambiguous.
#' Verify response scale and likelihood support before comparing models.
#'
#' @param ... Two or more `bayes_fit` objects.
#' @return A `loo_compare` table.
#' @export
#' @examples
#' # Example 1: compare two locally fitted models
#' if (FALSE) bayes_compare_models(fit_random_intercept, fit_random_slope)
#' # Example 2: compare Gaussian and Student-t models
#' if (FALSE) bayes_compare_models(fit_gaussian, fit_student)
#' # Example 3: assign model names before comparison
#' if (FALSE) {
#'   x <- list(simple = fit1, complex = fit2)
#'   do.call(bayes_compare_models, x)
#' }
bayes_compare_models <- function(...) {
  fits <- list(...)
  if (length(fits) < 2L) .baf_stop("Supply at least two fitted models.")
  ok <- vapply(fits, function(x) inherits(x, "bayes_fit") && x$engine %in% c("brms", "pymc"), logical(1))
  if (!all(ok)) .baf_stop("All models must be brms- or PyMC-backed bayes_fit objects.")
  engines <- unique(vapply(fits, `[[`, character(1), "engine"))
  if (length(engines) != 1L) .baf_stop("Cross-engine LOO comparison is not automated because pointwise likelihood definitions must be verified explicitly.")
  .baf_same_target(fits)
  if (engines == "brms") {
    .baf_require("loo", "for model comparison")
    loos <- lapply(fits, bayes_loo)
    if (!is.null(names(fits))) names(loos) <- names(fits)
    # loo_compare() accepts the named list itself; do.call() with a named
    # list would bind model names as parameter names and leave 'x' missing.
    # Fixed during local runtime validation 2026-08-25.
    return(loo::loo_compare(loos))
  }
  mod <- .baf_pymc_module()
  nms <- names(fits); if (is.null(nms) || any(!nzchar(nms))) nms <- paste0("model", seq_along(fits))
  idatas <- lapply(fits, function(x) x$backend_fit$python_fit$idata)
  as.data.frame(mod$compare_models(idatas, nms))
}
