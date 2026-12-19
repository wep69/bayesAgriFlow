# Flexible Bayesian response models introduced in 0.4.0 and consolidated in 1.0.0.

.baf_nonlinear_models <- function() {
  data.frame(
    model = c("michaelis_menten", "mitscherlich", "logistic4", "gompertz"),
    parameters = c("asym, half", "lower, asym, rate", "lower, upper, ed50, scale", "lower, upper, rate, inflection"),
    agronomic_use = c(
      "Saturating response to a positive quantitative input",
      "Diminishing-return response with an asymptote",
      "Sigmoidal dose or growth response with lower and upper asymptotes",
      "Asymmetric sigmoidal growth or dose response"
    ),
    stringsAsFactors = FALSE
  )
}

#' Describe built-in nonlinear response templates
#'
#' @param model Optional template name used to filter the table.
#' @return A data frame.
#' @export
#' @examples
#' # Example 1: all templates
#' bayes_nonlinear_models()
#' # Example 2: Mitscherlich template
#' bayes_nonlinear_models("mitscherlich")
#' # Example 3: inspect parameter names
#' bayes_nonlinear_models()$parameters
bayes_nonlinear_models <- function(model = NULL) {
  z <- .baf_nonlinear_models()
  if (!is.null(model)) z <- z[z$model %in% model, , drop = FALSE]
  z
}

#' Specify a nonlinear Bayesian agronomic response model
#'
#' Creates a nonlinear design that is fitted through `brms` and Stan. Version
#' 1.0.0 provides four transparent response templates and requires explicit or
#' scale-aware priors for every nonlinear parameter.
#'
#' @param data A data frame.
#' @param response Numeric response column.
#' @param quantitative Numeric predictor column.
#' @param model One of the templates returned by `bayes_nonlinear_models()`.
#' @param family Gaussian or Student-t likelihood.
#' @param parameter_priors Optional named character vector or list of brms prior
#'   strings for nonlinear parameters. Missing entries receive documented
#'   scale-aware defaults.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: Mitscherlich nitrogen response
#' d <- bayes_teaching_data("nonlinear")
#' bayes_nonlinear(d, "yield", "nitrogen", model = "mitscherlich")
#' # Example 2: Michaelis-Menten saturating response
#' bayes_nonlinear(d, "yield", "nitrogen", model = "michaelis_menten")
#' # Example 3: inspect the Stan analysis plan
#' bayes_plan(bayes_nonlinear(d, "yield", "nitrogen", model = "logistic4"))
bayes_nonlinear <- function(data, response, quantitative,
                            model = c("mitscherlich", "michaelis_menten",
                                      "logistic4", "gompertz"),
                            family = c("gaussian", "student"),
                            parameter_priors = NULL) {
  model <- match.arg(model); family <- match.arg(family)
  d <- bayes_design(data, response, quantitative = quantitative,
                    family = family, type = "nonlinear")
  x <- d$data[[d$roles$quantitative]]
  if (model %in% c("michaelis_menten", "mitscherlich") && any(x < 0, na.rm = TRUE)) {
    .baf_stop("The selected nonlinear template requires a non-negative quantitative predictor.")
  }
  if (!is.null(parameter_priors)) {
    if (is.list(parameter_priors)) parameter_priors <- unlist(parameter_priors, use.names = TRUE)
    if (is.null(names(parameter_priors)) || any(!nzchar(names(parameter_priors)))) {
      .baf_stop("'parameter_priors' must be named by nonlinear parameter.")
    }
  }
  expected <- trimws(unlist(strsplit(.baf_nonlinear_models()$parameters[.baf_nonlinear_models()$model == model], ",")))
  bad <- setdiff(names(parameter_priors %||% character()), expected)
  if (length(bad)) .baf_stop("Unknown nonlinear prior parameter(s): ", paste(bad, collapse = ", "))
  d$model_options$nonlinear_model <- model
  d$model_options$nonlinear_parameter_priors <- parameter_priors
  d$design_label <- .baf_design_label("nonlinear")
  d$version <- "1.1.0"
  d
}

#' Specify Bayesian smoothing-spline regression
#'
#' @param data A data frame.
#' @param response Numeric response column.
#' @param quantitative Numeric predictor used in the smooth.
#' @param by Optional factor for separate factor-specific smooths.
#' @param k Basis dimension supplied to the brms/mgcv smooth term.
#' @param basis Basis code supplied to `mgcv::s()`, such as `"tp"` or `"cr"`.
#' @param group Optional random-intercept grouping factor.
#' @param family Gaussian or Student-t likelihood.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: one-dimensional Bayesian smooth
#' d <- bayes_teaching_data("smooth")
#' bayes_smooth(d, "biomass", "soil_moisture")
#' # Example 2: smaller basis dimension
#' bayes_smooth(d, "biomass", "soil_moisture", k = 8)
#' # Example 3: inspect the brms route
#' bayes_plan(bayes_smooth(d, "biomass", "soil_moisture"))
bayes_smooth <- function(data, response, quantitative, by = NULL, k = 10L,
                         basis = "tp", group = NULL,
                         family = c("gaussian", "student")) {
  family <- match.arg(family); k <- as.integer(k)
  if (!is.finite(k) || k < 4L) .baf_stop("'k' must be an integer of at least 4.")
  d <- bayes_design(data, response, quantitative = quantitative, group = group,
                    family = family, type = "smooth")
  if (!is.null(by)) {
    by <- .baf_resolve_name(d$data, by, "by")
    if (!is.factor(d$data[[by]])) d$data[[by]] <- factor(d$data[[by]])
  }
  d$model_options$smooth_by <- by
  d$model_options$smooth_k <- k
  d$model_options$smooth_basis <- as.character(basis)[1]
  d$version <- "1.1.0"
  d
}

#' Specify Gaussian-process regression
#'
#' @param data A data frame.
#' @param response Numeric response column.
#' @param predictors One or more numeric Gaussian-process predictors.
#' @param by Optional factor defining separate Gaussian processes.
#' @param cov Covariance kernel: `"exp_quad"`, `"matern32"`, `"matern52"`,
#'   `"exponential"`, or `"matern12"`.
#' @param k Optional Hilbert-space basis dimension. `NULL` requests an exact GP.
#' @param iso Use an isotropic kernel when more than one predictor is supplied.
#' @param scale Scale predictors as recommended by the brms GP implementation.
#' @param group Optional random-intercept grouping factor.
#' @param family Gaussian or Student-t likelihood.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: one-dimensional GP
#' d <- bayes_teaching_data("gp")
#' bayes_gp(d, "yield", "nitrogen")
#' # Example 2: two-dimensional Matern GP
#' bayes_gp(d, "yield", c("nitrogen", "water"), cov = "matern32")
#' # Example 3: approximate GP with 20 basis functions
#' bayes_gp(d, "yield", c("nitrogen", "water"), k = 20)
bayes_gp <- function(data, response, predictors, by = NULL,
                     cov = c("exp_quad", "matern32", "matern52", "exponential", "matern12"),
                     k = NULL, iso = TRUE, scale = TRUE, group = NULL,
                     family = c("gaussian", "student")) {
  cov <- match.arg(cov); family <- match.arg(family)
  predictors <- .baf_validate_columns(data, predictors, "predictors", allow_null = FALSE)
  bad <- predictors[!vapply(data[predictors], is.numeric, logical(1))]
  if (length(bad)) .baf_stop("Gaussian-process predictors must be numeric: ", paste(bad, collapse = ", "))
  d <- bayes_design(data, response, fixed = predictors, group = group,
                    family = family, type = "gp")
  if (length(predictors) == 1L) d$roles$quantitative <- predictors
  if (!is.null(by)) {
    by <- .baf_resolve_name(d$data, by, "by")
    if (!is.factor(d$data[[by]])) d$data[[by]] <- factor(d$data[[by]])
  }
  if (!is.null(k)) {
    k <- as.integer(k)
    if (!is.finite(k) || k < 5L) .baf_stop("Approximate GP 'k' must be at least 5.")
  }
  d$model_options$gp_by <- by
  d$model_options$gp_cov <- cov
  d$model_options$gp_k <- k
  d$model_options$gp_iso <- isTRUE(iso)
  d$model_options$gp_scale <- isTRUE(scale)
  d$version <- "1.1.0"
  d
}

#' Specify Bayesian additive regression trees
#'
#' BART is an optional PyMC/PyMC-BART backend. Predictor encoding is performed
#' in R with a fixed model-matrix schema so prediction data are checked against
#' the same columns used for fitting.
#'
#' @param data A data frame.
#' @param response Response column.
#' @param predictors Character vector of predictor columns.
#' @param family `"gaussian"` or `"bernoulli"` in version 1.3.0.
#' @param trees Number of BART trees.
#' @param alpha Tree-depth prior parameter.
#' @param beta Tree-depth prior exponent.
#' @param leaf_response PyMC-BART leaf response type. `"constant"` is the
#'   validated default; `"linear"` and `"mix"` are marked experimental upstream.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: continuous-yield BART
#' d <- bayes_teaching_data("bart")
#' bayes_bart(d, "yield", c("nitrogen", "water", "soil_p", "cultivar"))
#' # Example 2: more trees
#' bayes_bart(d, "yield", c("nitrogen", "water", "soil_p"), trees = 100)
#' # Example 3: inspect automatic PyMC routing
#' bayes_plan(bayes_bart(d, "yield", c("nitrogen", "water", "soil_p")))
bayes_bart <- function(data, response, predictors,
                       family = c("gaussian", "bernoulli"), trees = 50L,
                       alpha = 0.95, beta = 2,
                       leaf_response = c("constant", "linear", "mix")) {
  family <- match.arg(family); leaf_response <- match.arg(leaf_response)
  predictors <- .baf_validate_columns(data, predictors, "predictors", allow_null = FALSE)
  trees <- as.integer(trees)
  if (!is.finite(trees) || trees < 10L) .baf_stop("Use at least 10 BART trees.")
  if (!is.finite(alpha) || alpha <= 0 || alpha >= 1) .baf_stop("'alpha' must lie between 0 and 1.")
  if (!is.finite(beta) || beta <= 0) .baf_stop("'beta' must be positive.")
  d <- bayes_design(data, response, fixed = predictors, family = family, type = "bart")
  d$model_options$bart_trees <- trees
  d$model_options$bart_alpha <- alpha
  d$model_options$bart_beta <- beta
  d$model_options$bart_leaf_response <- leaf_response
  d$version <- "1.1.0"
  d
}

.baf_weighted_median <- function(x, w) {
  o <- order(x); x <- x[o]; w <- w[o] / sum(w)
  x[which(cumsum(w) >= 0.5)[1]]
}

#' Bayesian bootstrap for means or medians
#'
#' Implements Rubin's Bayesian bootstrap with independent Dirichlet(1,...,1)
#' posterior weights. It is intended as a transparent flexible sensitivity
#' analysis and is not presented as a generic replacement for every
#' nonparametric test.
#'
#' @param data A data frame.
#' @param response Numeric response column.
#' @param group Optional grouping factor.
#' @param statistic `"mean"` or `"median"`.
#' @param draws Number of posterior weight draws.
#' @param seed Random seed.
#' @param level Credible interval mass.
#' @return A `bayes_bootstrap` object.
#' @export
#' @examples
#' # Example 1: overall Bayesian-bootstrap mean
#' bayes_bootstrap(bayes_teaching_data("crd"), "yield", draws = 500)
#' # Example 2: treatment-specific posterior means
#' bb <- bayes_bootstrap(bayes_teaching_data("crd"), "yield", "treatment", draws = 500)
#' bb$summary
#' # Example 3: treatment-specific posterior medians
#' bayes_bootstrap(bayes_teaching_data("crd"), "yield", "treatment", statistic = "median", draws = 500)
bayes_bootstrap <- function(data, response, group = NULL,
                            statistic = c("mean", "median"), draws = 4000L,
                            seed = 20260824, level = 0.95) {
  if (!is.data.frame(data)) .baf_stop("'data' must be a data frame.")
  response <- .baf_resolve_name(data, response, "response")
  group <- .baf_resolve_name(data, group, "group")
  if (!is.numeric(data[[response]])) .baf_stop("The Bayesian bootstrap response must be numeric.")
  if (anyNA(data[[response]])) .baf_stop("Missing response values require an explicit missing-data workflow.")
  statistic <- match.arg(statistic); draws <- as.integer(draws)
  if (!is.finite(draws) || draws < 100L) .baf_stop("Use at least 100 Bayesian-bootstrap draws.")
  if (!is.finite(level) || level <= 0 || level >= 1) .baf_stop("'level' must lie between 0 and 1.")
  set.seed(seed)
  lev <- if (is.null(group)) "overall" else levels(factor(data[[group]]))
  out_draws <- matrix(NA_real_, nrow = draws, ncol = length(lev), dimnames = list(NULL, lev))
  for (j in seq_along(lev)) {
    y <- if (is.null(group)) data[[response]] else data[[response]][factor(data[[group]]) == lev[j]]
    n <- length(y)
    W <- matrix(stats::rexp(draws * n), nrow = draws, ncol = n)
    W <- W / rowSums(W)
    if (statistic == "mean") out_draws[, j] <- rowSums(W * rep(y, each = draws)) else {
      out_draws[, j] <- vapply(seq_len(draws), function(i) .baf_weighted_median(y, W[i, ]), numeric(1))
    }
  }
  a <- (1 - level) / 2
  sm <- do.call(rbind, lapply(seq_along(lev), function(j) {
    q <- stats::quantile(out_draws[, j], c(a, 0.5, 1-a), names = FALSE)
    data.frame(group = lev[j], mean = mean(out_draws[, j]), median = q[2],
               sd = stats::sd(out_draws[, j]), lower = q[1], upper = q[3],
               stringsAsFactors = FALSE)
  }))
  z <- list(summary = sm, draws = out_draws, statistic = statistic,
            response = response, group = group, seed = as.integer(seed),
            credible_mass = level, method = "Rubin Bayesian bootstrap")
  class(z) <- "bayes_bootstrap"
  z
}

#' Posterior contrasts from a grouped Bayesian bootstrap
#'
#' @param x A grouped `bayes_bootstrap` object.
#' @param rope Optional practical-equivalence interval on the contrast scale.
#' @param meaningful Optional absolute meaningful-effect threshold.
#' @param level Credible interval mass.
#' @return A data frame of all pairwise posterior contrasts.
#' @export
#' @examples
#' # Example 1: all treatment contrasts
#' bb <- bayes_bootstrap(bayes_teaching_data("crd"), "yield", "treatment", draws = 500)
#' bayes_bootstrap_contrasts(bb)
#' # Example 2: add a ROPE
#' bayes_bootstrap_contrasts(bb, rope = c(-0.2, 0.2))
#' # Example 3: add a meaningful-effect threshold
#' bayes_bootstrap_contrasts(bb, meaningful = 0.5)
bayes_bootstrap_contrasts <- function(x, rope = NULL, meaningful = NULL, level = 0.95) {
  if (!inherits(x, "bayes_bootstrap")) .baf_stop("'x' must be a bayes_bootstrap object.")
  if (ncol(x$draws) < 2L) .baf_stop("Contrasts require a grouped Bayesian bootstrap with at least two levels.")
  if (!is.null(rope) && (length(rope) != 2L || rope[1] >= rope[2])) .baf_stop("'rope' must contain two increasing values.")
  if (!is.null(meaningful) && (!is.finite(meaningful) || meaningful < 0)) .baf_stop("'meaningful' must be non-negative.")
  cmb <- utils::combn(colnames(x$draws), 2, simplify = FALSE); a <- (1-level)/2
  do.call(rbind, lapply(cmb, function(ab) {
    d <- x$draws[, ab[1]] - x$draws[, ab[2]]
    q <- stats::quantile(d, c(a, .5, 1-a), names = FALSE)
    data.frame(contrast = .baf_effect_label(ab[1], ab[2]), median = q[2],
               lower = q[1], upper = q[3], pd = max(mean(d > 0), mean(d < 0)),
               rope_pct = if (is.null(rope)) NA_real_ else mean(d >= rope[1] & d <= rope[2]),
               p_abs_gt_meaningful = if (is.null(meaningful)) NA_real_ else mean(abs(d) > meaningful),
               stringsAsFactors = FALSE)
  }))
}

#' @export
print.bayes_bootstrap <- function(x, ...) {
  cat("<bayes_bootstrap>\n")
  cat("  Statistic: ", x$statistic, "\n", sep = "")
  cat("  Draws: ", nrow(x$draws), "\n", sep = "")
  print(x$summary, row.names = FALSE)
  invisible(x)
}

#' Inspect the optional PyMC environment
#'
#' @return A named list describing Python, PyMC, PyMC-BART, ArviZ, and NumPy.
#' @export
#' @examples
#' # Example 1: inspect optional Python status
#' bayes_pymc_info()
#' # Example 2: inspect whether PyMC is available
#' bayes_pymc_info()$pymc
#' # Example 3: inspect whether PyMC-BART is available
#' bayes_pymc_info()$pymc_bart
bayes_pymc_info <- function() {
  if (!requireNamespace("reticulate", quietly = TRUE)) {
    return(list(available = FALSE, reticulate = FALSE, python = NA_character_,
                pymc = FALSE, pymc_bart = FALSE, arviz = FALSE, numpy = FALSE))
  }
  # Status checks must never provision a managed Python environment.
  keys <- c("RETICULATE_AUTOCONFIGURE", "RETICULATE_USE_MANAGED_VENV")
  old <- Sys.getenv(keys, unset = NA_character_)
  on.exit({
    missing <- is.na(old)
    if (any(missing)) Sys.unsetenv(keys[missing])
    if (any(!missing)) do.call(Sys.setenv, as.list(old[!missing]))
  }, add = TRUE)
  Sys.setenv(RETICULATE_AUTOCONFIGURE = "FALSE", RETICULATE_USE_MANAGED_VENV = "no")
  cfg <- tryCatch(reticulate::py_config(), error = function(e) NULL)
  mods <- function(x) tryCatch(reticulate::py_module_available(x), error = function(e) FALSE)
  ver <- function(x) {
    if (!mods(x)) return(NA_character_)
    tryCatch(as.character(reticulate::import(x, convert = TRUE)$`__version__`), error = function(e) NA_character_)
  }
  list(
    available = mods("pymc") && mods("pymc_bart"), reticulate = TRUE,
    python = if (is.null(cfg)) NA_character_ else cfg$python,
    python_version = if (is.null(cfg)) NA_character_ else cfg$version_string,
    pymc = mods("pymc"), pymc_version = ver("pymc"),
    pymc_bart = mods("pymc_bart"), pymc_bart_version = ver("pymc_bart"),
    arviz = mods("arviz"), arviz_version = ver("arviz"),
    numpy = mods("numpy"), numpy_version = ver("numpy")
  )
}

#' Explicitly prepare an optional PyMC virtual environment
#'
#' No Python environment is created unless `install = TRUE` is supplied.
#'
#' @param install Logical; perform installation only when explicitly `TRUE`.
#' @param envname Virtual-environment name.
#' @param python Optional Python interpreter used when creating the environment.
#' @param packages Python package specifications.
#' @return Environment information or installation result.
#' @export
#' @examples
#' # Example 1: status only; no installation
#' bayes_setup_pymc()
#' # Example 2: show the recommended environment name
#' bayes_setup_pymc(install = FALSE, envname = "bayesAgriFlow-pymc")
#' # Example 3: explicit installation is intentionally not run in examples
#' if (FALSE) bayes_setup_pymc(install = TRUE)
bayes_setup_pymc <- function(install = FALSE, envname = "bayesAgriFlow-pymc",
                             python = NULL,
                             packages = c("pymc>=6", "pymc-bart>=0.12", "arviz>=1.1", "numpy")) {
  if (!isTRUE(install)) {
    status <- bayes_pymc_info()
    if (!status$reticulate)
      message("Instale reticulate para verificar Python. / Install reticulate to inspect Python.")
    else if (!status$available || !status$arviz || !status$numpy)
      message("Confira o Python ativo e os pacotes ausentes. / Check active Python and missing packages. ",
              "reticulate::use_virtualenv('", envname, "', required = TRUE) ",
              "antes de iniciar Python / before starting Python.")
    return(status)
  }
  .baf_require("reticulate", "for explicit PyMC environment setup")
  envs <- tryCatch(reticulate::virtualenv_list(), error = function(e) character())
  if (!envname %in% envs) reticulate::virtualenv_create(envname, python = python)
  reticulate::py_install(packages, envname = envname, pip = TRUE)
  invisible(list(envname = envname, packages = packages))
}

#' Variable inclusion from a fitted PyMC-BART model
#'
#' @param fit A PyMC-backed BART `bayes_fit`.
#' @return A data frame of normalized variable-inclusion values.
#' @export
#' @examples
#' # Example 1: runtime use after fitting a local BART model
#' if (FALSE) bayes_bart_variable_importance(bart_fit)
#' # Example 2: inspect BART design before fitting
#' d <- bayes_bart(bayes_teaching_data("bart"), "yield", c("nitrogen", "water", "soil_p"))
#' bayes_plan(d)
#' # Example 3: inspect optional backend status
#' bayes_pymc_info()
bayes_bart_variable_importance <- function(fit) {
  if (!inherits(fit, "bayes_fit") || fit$engine != "pymc" || fit$design$type != "bart") {
    .baf_stop("'fit' must be a PyMC-backed BART bayes_fit.")
  }
  mod <- .baf_pymc_module()
  z <- mod$variable_inclusion(fit$backend_fit$python_fit,
                              as.character(fit$backend_fit$predictor_names))
  data.frame(variable = as.character(z$labels), inclusion = as.numeric(z$inclusion),
             stringsAsFactors = FALSE)
}
