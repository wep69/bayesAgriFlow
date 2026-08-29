# Complex-system models introduced in 0.5.0 and consolidated in 1.0.0 -----

.baf_new_design05 <- function(data, type, response, family, roles = list(),
                              model_options = list(), random_structure = list()) {
  if (!is.data.frame(data)) .baf_stop("'data' must be a data frame.")
  rs <- utils::modifyList(list(random_slopes = list(), nested = list()), random_structure)
  out <- list(
    data = data,
    type = type,
    response = response,
    family = family,
    link = model_options$link %||% NULL,
    roles = utils::modifyList(list(
      treatment = NULL, block = NULL, row = NULL, column = NULL,
      factors = NULL, whole_plot = NULL, subplot = NULL, whole_plot_id = NULL,
      subsubplot = NULL, subplot_id = NULL, strip_row = NULL,
      strip_column = NULL, strip_row_id = NULL, strip_column_id = NULL,
      quantitative = NULL, covariate = NULL, fixed = NULL, group = NULL,
      crossed = NULL, subject = NULL, time = NULL, residual_group = NULL,
      trials = NULL, exposure = NULL
    ), roles),
    random_structure = rs,
    model_options = model_options,
    future_roles = list(),
    design_label = .baf_design_label(type),
    version = "1.3.0"
  )
  class(out) <- "bayes_design"
  out
}

.baf_factorize <- function(data, vars) {
  vars <- unique(vars[!is.na(vars) & nzchar(vars)])
  for (v in vars) if (!is.factor(data[[v]])) data[[v]] <- factor(data[[v]])
  data
}

.baf_rhs_with_random <- function(design, rhs = NULL) {
  rhs <- rhs %||% design$model_options$fixed_rhs %||% "1"
  re <- .baf_random_terms(design)
  if (length(re)) rhs <- paste(c(rhs, re), collapse = " + ")
  rhs
}

.baf_replace_variable_term <- function(rhs, variable, replacement) {
  pat <- paste0("(?<![[:alnum:]_.])", gsub("([.])", "\\\\\\1", variable), "(?![[:alnum:]_.])")
  gsub(pat, replacement, rhs, perl = TRUE)
}

#' Specify a Bayesian spatial field-trial model
#'
#' Uses a two-dimensional Gaussian process over explicit field coordinates and
#' may additionally include fixed agronomic predictors and hierarchical block
#' effects. Coordinates remain distinct from treatment and blocking roles.
#'
#' @param data A data frame.
#' @param response Continuous response column.
#' @param x_coord Numeric east-west or column coordinate.
#' @param y_coord Numeric north-south or row coordinate.
#' @param fixed Optional one-sided fixed-effects formula or character vector.
#' @param block Optional block factor.
#' @param group Optional additional grouping factors.
#' @param family `"gaussian"` or `"student"`.
#' @param cov Gaussian-process covariance kernel.
#' @param k Optional approximate GP basis size.
#' @param scale Logical; scale coordinates before the GP calculation.
#' @return A `bayes_design` routed to brms/Stan.
#' @export
#' @examples
#' # Example 1: spatial adjustment plus treatment effect
#' d <- bayes_teaching_data("spatial")
#' bayes_spatial_field(d, "yield", "x", "y", ~ treatment, block = "block")
#' # Example 2: robust Student-t spatial model
#' bayes_spatial_field(d, "yield", "x", "y", ~ treatment, family = "student")
#' # Example 3: approximate GP plan
#' bayes_plan(bayes_spatial_field(d, "yield", "x", "y", ~ treatment, k = 30))
bayes_spatial_field <- function(data, response, x_coord, y_coord, fixed = NULL,
                                block = NULL, group = NULL,
                                family = c("gaussian", "student"),
                                cov = c("exp_quad", "matern32", "matern52", "exponential"),
                                k = NULL, scale = TRUE) {
  family <- match.arg(family); cov <- match.arg(cov)
  response <- .baf_resolve_name(data, response, "response")
  x_coord <- .baf_resolve_name(data, x_coord, "x_coord")
  y_coord <- .baf_resolve_name(data, y_coord, "y_coord")
  block <- .baf_resolve_name(data, block, "block")
  group <- .baf_validate_columns(data, group, "group")
  if (!is.numeric(data[[x_coord]]) || !is.numeric(data[[y_coord]])) .baf_stop("Spatial coordinates must be numeric.")
  if (any(!is.finite(data[[x_coord]])) || any(!is.finite(data[[y_coord]]))) .baf_stop("Spatial coordinates must be finite.")
  .baf_validate_family_response(data, response, family)
  fx <- .baf_fixed_spec(data, fixed)
  data <- .baf_factorize(data, unique(c(block, group)))
  groups <- unique(c(block, group)); groups <- groups[!is.na(groups) & nzchar(groups)]
  .baf_new_design05(data, "spatial", response, family,
    roles = list(fixed = fx$variables, group = groups, block = block,
                 x_coord = x_coord, y_coord = y_coord),
    model_options = list(fixed_rhs = fx$rhs, spatial_cov = cov,
                         spatial_k = if (is.null(k)) NULL else as.integer(k),
                         spatial_scale = isTRUE(scale)))
}

#' Summarize posterior spatial-process parameters
#'
#' @param fit A brms-backed spatial `bayes_fit`.
#' @param level Credible interval mass.
#' @return A data frame containing GP standard deviations and length scales.
#' @export
#' @examples
#' # Example 1: after a local spatial fit
#' if (FALSE) bayes_spatial_parameters(spatial_fit)
#' # Example 2: use a 90 percent interval
#' if (FALSE) bayes_spatial_parameters(spatial_fit, level = 0.90)
#' # Example 3: inspect the model before fitting
#' d <- bayes_teaching_data("spatial")
#' bayes_plan(bayes_spatial_field(d, "yield", "x", "y", ~ treatment))
bayes_spatial_parameters <- function(fit, level = 0.95) {
  if (!inherits(fit, "bayes_fit") || fit$engine != "brms" || fit$design$type != "spatial") {
    .baf_stop("'fit' must be a brms-backed spatial bayes_fit.")
  }
  dr <- .baf_parameter_draws(fit)
  keep <- grepl("(^|_)sdgp|(^|_)lscale", colnames(dr))
  if (!any(keep)) .baf_stop("No Gaussian-process scale parameters were found.")
  .baf_summarize_parameter_matrix(dr[, keep, drop = FALSE], level)
}

#' Specify a hierarchical genotype-by-environment model
#'
#' @param data A multi-environment data frame.
#' @param response Response column.
#' @param genotype Genotype factor.
#' @param environment Environment factor.
#' @param block Optional block factor nested within environment.
#' @param genotype_effect `"random"` or `"fixed"`.
#' @param environment_effect `"fixed"` or `"random"`.
#' @param interaction_effect `"random"` or `"fixed"`.
#' @param family `"gaussian"` or `"student"`.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: random genotype and G x E, fixed environments
#' d <- bayes_teaching_data("gxe")
#' bayes_gxe(d, "yield", "genotype", "environment", "block")
#' # Example 2: fixed genotype effects
#' bayes_gxe(d, "yield", "genotype", "environment", "block", genotype_effect = "fixed")
#' # Example 3: inspect hierarchical routing
#' bayes_plan(bayes_gxe(d, "yield", "genotype", "environment", "block"))
bayes_gxe <- function(data, response, genotype, environment, block = NULL,
                      genotype_effect = c("random", "fixed"),
                      environment_effect = c("fixed", "random"),
                      interaction_effect = c("random", "fixed"),
                      family = c("gaussian", "student")) {
  genotype_effect <- match.arg(genotype_effect); environment_effect <- match.arg(environment_effect)
  interaction_effect <- match.arg(interaction_effect); family <- match.arg(family)
  response <- .baf_resolve_name(data, response, "response")
  genotype <- .baf_resolve_name(data, genotype, "genotype")
  environment <- .baf_resolve_name(data, environment, "environment")
  block <- .baf_resolve_name(data, block, "block")
  .baf_validate_family_response(data, response, family)
  data <- .baf_factorize(data, c(genotype, environment, block))
  .baf_new_design05(data, "gxe", response, family,
    roles = list(genotype = genotype, environment = environment, block = block),
    model_options = list(genotype_effect = genotype_effect,
                         environment_effect = environment_effect,
                         interaction_effect = interaction_effect,
                         fixed_rhs = "1"))
}

#' Extract genotype-by-environment variance components
#'
#' @param fit A brms-backed G x E fit.
#' @param level Credible interval mass.
#' @return A filtered variance-component table.
#' @export
#' @examples
#' # Example 1: after a local G x E fit
#' if (FALSE) bayes_gxe_components(gxe_fit)
#' # Example 2: use 90 percent intervals
#' if (FALSE) bayes_gxe_components(gxe_fit, 0.90)
#' # Example 3: inspect G x E design before fitting
#' d <- bayes_teaching_data("gxe")
#' bayes_plan(bayes_gxe(d, "yield", "genotype", "environment", "block"))
bayes_gxe_components <- function(fit, level = 0.95) {
  if (!inherits(fit, "bayes_fit") || fit$design$type != "gxe") .baf_stop("'fit' must be a G x E bayes_fit.")
  z <- bayes_variance_components(fit, level = level)
  g <- fit$design$roles$genotype; e <- fit$design$roles$environment
  keep <- grepl(g, z$parameter, fixed = TRUE) | grepl(e, z$parameter, fixed = TRUE) | z$parameter == "sigma"
  z[keep, , drop = FALSE]
}

#' Specify a multivariate Bayesian model
#'
#' @param data A data frame.
#' @param responses Character vector containing at least two response columns.
#' @param fixed Shared one-sided fixed-effects formula or character vector.
#' @param group Optional random-intercept grouping factors.
#' @param families Response family name or one name per response.
#' @param rescor Logical; estimate residual response correlation where supported.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: two correlated continuous plant traits
#' d <- bayes_teaching_data("multivariate")
#' bayes_multivariate(d, c("biomass", "nitrogen_uptake"), ~ treatment, group = "block")
#' # Example 2: disable residual correlation
#' bayes_multivariate(d, c("biomass", "nitrogen_uptake"), ~ treatment, rescor = FALSE)
#' # Example 3: inspect model routing
#' bayes_plan(bayes_multivariate(d, c("biomass", "nitrogen_uptake"), ~ treatment))
bayes_multivariate <- function(data, responses, fixed = NULL, group = NULL,
                               families = "gaussian", rescor = TRUE) {
  responses <- .baf_validate_columns(data, responses, "responses", allow_null = FALSE)
  if (length(responses) < 2L) .baf_stop("A multivariate model requires at least two responses.")
  if (anyDuplicated(responses)) .baf_stop("Multivariate response names must be unique.")
  fx <- .baf_fixed_spec(data, fixed); group <- .baf_validate_columns(data, group, "group")
  families <- rep(as.character(families), length.out = length(responses))
  allowed <- c("gaussian", "student", "bernoulli", "poisson", "negbinomial", "gamma", "lognormal", "beta")
  if (any(!families %in% allowed)) .baf_stop("Unsupported multivariate family in version 1.3.0.")
  # Compatibility gate first: otherwise the response-vs-family validator fires
  # first and the documented residual-correlation constraint becomes
  # unreachable for count families paired with continuous data.
  # Fixed during local runtime validation 2026-08-25 (test-complex-0.5.R).
  if (isTRUE(rescor) && any(!families %in% c("gaussian", "student"))) {
    .baf_stop("Residual correlation is enabled only for Gaussian/Student multivariate responses in version 1.3.0.")
  }
  for (i in seq_along(responses)) .baf_validate_family_response(data, responses[i], families[i])
  data <- .baf_factorize(data, group)
  .baf_new_design05(data, "multivariate", responses, "multivariate",
    roles = list(fixed = fx$variables, group = group),
    model_options = list(fixed_rhs = fx$rhs, families = families,
                         response_links = rep(NA_character_, length(responses)),
                         rescor = isTRUE(rescor)))
}

#' Summarize multivariate residual correlations
#'
#' @param fit A brms-backed multivariate fit.
#' @param level Credible interval mass.
#' @return A data frame of residual correlations.
#' @export
#' @examples
#' # Example 1: after a local multivariate fit
#' if (FALSE) bayes_multivariate_correlations(multivariate_fit)
#' # Example 2: use 90 percent intervals
#' if (FALSE) bayes_multivariate_correlations(multivariate_fit, 0.90)
#' # Example 3: inspect design with residual correlation enabled
#' d <- bayes_teaching_data("multivariate")
#' bayes_plan(bayes_multivariate(d, c("biomass", "nitrogen_uptake"), ~ treatment))
bayes_multivariate_correlations <- function(fit, level = 0.95) {
  if (!inherits(fit, "bayes_fit") || fit$engine != "brms" || fit$design$type != "multivariate") {
    .baf_stop("'fit' must be a brms-backed multivariate bayes_fit.")
  }
  dr <- .baf_parameter_draws(fit); keep <- grepl("^rescor__|^rescor_", colnames(dr))
  if (!any(keep)) .baf_stop("No residual-correlation parameters were found; the model may have rescor = FALSE.")
  .baf_summarize_parameter_matrix(dr[, keep, drop = FALSE], level)
}

#' Specify a continuous predictor measurement-error model
#'
#' Uses the current brms `mi()` formulation to jointly model the latent true
#' predictor and its known observation-level standard error.
#'
#' @param data A data frame.
#' @param response Main continuous response.
#' @param fixed One-sided formula containing the error-prone predictor.
#' @param measured_predictor Error-prone continuous predictor.
#' @param predictor_se Column of known positive standard errors.
#' @param auxiliary_fixed One-sided formula for the latent predictor model.
#' @param group Optional grouping factors in the main response model.
#' @param family Main response family, Gaussian or Student-t.
#' @return A joint `bayes_design`.
#' @export
#' @examples
#' # Example 1: soil nitrogen measured with laboratory error
#' d <- bayes_teaching_data("measurement_error")
#' bayes_measurement_error(d, "yield", ~ soil_n + cultivar, "soil_n", "soil_n_se")
#' # Example 2: add an auxiliary predictor model
#' bayes_measurement_error(d, "yield", ~ soil_n + cultivar, "soil_n", "soil_n_se", ~ organic_matter)
#' # Example 3: inspect Stan routing
#' bayes_plan(bayes_measurement_error(d, "yield", ~ soil_n + cultivar, "soil_n", "soil_n_se"))
bayes_measurement_error <- function(data, response, fixed, measured_predictor,
                                    predictor_se, auxiliary_fixed = NULL,
                                    group = NULL, family = c("gaussian", "student")) {
  family <- match.arg(family)
  response <- .baf_resolve_name(data, response, "response")
  measured_predictor <- .baf_resolve_name(data, measured_predictor, "measured_predictor")
  predictor_se <- .baf_resolve_name(data, predictor_se, "predictor_se")
  fx <- .baf_fixed_spec(data, fixed); aux <- .baf_fixed_spec(data, auxiliary_fixed)
  group <- .baf_validate_columns(data, group, "group")
  if (!measured_predictor %in% fx$variables) .baf_stop("The measured predictor must appear in 'fixed'.")
  if (!is.numeric(data[[measured_predictor]]) || anyNA(data[[measured_predictor]])) .baf_stop("The measured predictor must be observed and numeric; use bayes_missing() when values are missing.")
  if (!is.numeric(data[[predictor_se]]) || any(!is.finite(data[[predictor_se]]) | data[[predictor_se]] <= 0)) .baf_stop("Known predictor standard errors must be positive and finite.")
  .baf_validate_family_response(data, response, family)
  data <- .baf_factorize(data, group)
  .baf_new_design05(data, "measurement_error", response, family,
    roles = list(fixed = fx$variables, group = group, measured_predictor = measured_predictor,
                 measurement_sd = predictor_se),
    model_options = list(fixed_rhs = fx$rhs, auxiliary_rhs = aux$rhs,
                         auxiliary_family = "gaussian", rescor = FALSE))
}

#' Specify a one-step joint missing-data model
#'
#' Continuous predictors with missing values are modeled as additional responses
#' and enter the scientific model through `mi()` terms. This is not a generic
#' automatic imputation engine: each imputation model is explicit and auditable.
#'
#' @param data A data frame.
#' @param response Main continuous response.
#' @param fixed Main one-sided formula.
#' @param impute Character vector of continuous predictors to model jointly.
#' @param imputation_models Optional named list of one-sided formulas, one per imputed predictor.
#' @param group Optional grouping factors in the main model.
#' @param family Gaussian or Student-t main family.
#' @param impute_response Logical; model missing values in the main response as well.
#' @return A joint `bayes_design`.
#' @export
#' @examples
#' # Example 1: one missing soil predictor
#' d <- bayes_teaching_data("missing")
#' bayes_missing(d, "yield", ~ soil_n + organic_matter, "soil_n")
#' # Example 2: explicit imputation submodel
#' bayes_missing(d, "yield", ~ soil_n + organic_matter, "soil_n", list(soil_n = ~ organic_matter))
#' # Example 3: inspect joint-model routing
#' bayes_plan(bayes_missing(d, "yield", ~ soil_n + organic_matter, "soil_n"))
bayes_missing <- function(data, response, fixed, impute,
                          imputation_models = NULL, group = NULL,
                          family = c("gaussian", "student"),
                          impute_response = FALSE) {
  family <- match.arg(family); response <- .baf_resolve_name(data, response, "response")
  fx <- .baf_fixed_spec(data, fixed); impute <- .baf_validate_columns(data, impute, "impute", allow_null = FALSE)
  group <- .baf_validate_columns(data, group, "group")
  if (!all(impute %in% fx$variables)) .baf_stop("All imputed predictors must appear in the main 'fixed' formula.")
  for (v in impute) {
    if (!is.numeric(data[[v]])) .baf_stop("Joint missing-data predictors must be continuous numeric variables in version 1.3.0.")
    if (!anyNA(data[[v]])) .baf_warn("Imputation variable '", v, "' contains no missing values.")
    if (all(is.na(data[[v]]))) .baf_stop("Imputation variable '", v, "' has no observed values.")
  }
  if (anyNA(data[[response]]) && !isTRUE(impute_response)) .baf_stop("The response contains missing values; set impute_response = TRUE to model them jointly.")
  if (!is.numeric(data[[response]])) .baf_stop("Joint response imputation in version 1.3.0 requires a continuous response.")
  if (is.null(imputation_models)) imputation_models <- stats::setNames(replicate(length(impute), ~1, simplify = FALSE), impute)
  if (!is.list(imputation_models) || is.null(names(imputation_models))) .baf_stop("'imputation_models' must be a named list of one-sided formulas.")
  rhs <- stats::setNames(character(length(impute)), impute)
  for (v in impute) {
    fm <- imputation_models[[v]] %||% ~1
    rhs[v] <- .baf_fixed_spec(data, fm)$rhs
  }
  data <- .baf_factorize(data, group)
  .baf_new_design05(data, "missing", response, family,
    roles = list(fixed = fx$variables, group = group, impute = impute),
    model_options = list(fixed_rhs = fx$rhs, imputation_rhs = rhs,
                         impute_response = isTRUE(impute_response), rescor = FALSE))
}

#' Specify a censored-response Bayesian model
#'
#' @param data A data frame.
#' @param response Continuous response or censoring boundary.
#' @param fixed One-sided fixed-effects formula or character vector.
#' @param censor Censoring indicator with `none`, `left`, `right`, or `interval`.
#' @param censor_upper Optional upper-bound column required for interval censoring.
#' @param group Optional grouping factors.
#' @param family Continuous response family.
#' @return A censored `bayes_design`.
#' @export
#' @examples
#' # Example 1: laboratory detection-limit data
#' d <- bayes_teaching_data("censored")
#' bayes_censored(d, "residue", ~ treatment, "censor", group = "block", family = "lognormal")
#' # Example 2: Gaussian sensitivity model
#' bayes_censored(d, "residue", ~ treatment, "censor", family = "gaussian")
#' # Example 3: inspect censoring counts
#' bayes_censoring_summary(bayes_censored(d, "residue", ~ treatment, "censor", family = "lognormal"))
bayes_censored <- function(data, response, fixed = NULL, censor,
                           censor_upper = NULL, group = NULL,
                           family = c("gaussian", "student", "lognormal", "gamma", "weibull")) {
  family <- match.arg(family); response <- .baf_resolve_name(data, response, "response")
  censor <- .baf_resolve_name(data, censor, "censor"); censor_upper <- .baf_resolve_name(data, censor_upper, "censor_upper")
  fx <- .baf_fixed_spec(data, fixed); group <- .baf_validate_columns(data, group, "group")
  cc <- as.character(data[[censor]]); map <- c(`-1`="left", `0`="none", `1`="right", `2`="interval")
  cc[cc %in% names(map)] <- map[cc[cc %in% names(map)]]
  if (any(!cc %in% c("left", "none", "right", "interval"))) .baf_stop("Censoring indicators must be left, none, right, or interval.")
  data[[censor]] <- cc
  if (any(cc == "interval")) {
    if (is.null(censor_upper)) .baf_stop("Interval censoring requires 'censor_upper'.")
    if (anyNA(data[[censor_upper]][cc == "interval"]) || any(data[[censor_upper]][cc == "interval"] <= data[[response]][cc == "interval"])) {
      .baf_stop("Interval-censoring upper bounds must be observed and exceed lower bounds.")
    }
  }
  .baf_validate_family_response(data, response, family)
  data <- .baf_factorize(data, group)
  .baf_new_design05(data, "censored", response, family,
    roles = list(fixed = fx$variables, group = group, censor = censor, censor_upper = censor_upper),
    model_options = list(fixed_rhs = fx$rhs))
}

#' Summarize censoring categories before or after model fitting
#'
#' @param x A censored `bayes_design` or `bayes_fit`.
#' @return A data frame with censoring counts and proportions.
#' @export
#' @examples
#' # Example 1: summarize teaching-data censoring
#' d <- bayes_teaching_data("censored")
#' des <- bayes_censored(d, "residue", ~ treatment, "censor", family = "lognormal")
#' bayes_censoring_summary(des)
#' # Example 2: grouped model has the same censoring ledger
#' bayes_censoring_summary(bayes_censored(d, "residue", ~ treatment, "censor", group = "block", family = "lognormal"))
#' # Example 3: after fitting locally
#' if (FALSE) bayes_censoring_summary(censored_fit)
bayes_censoring_summary <- function(x) {
  des <- if (inherits(x, "bayes_fit")) x$design else x
  if (!inherits(des, "bayes_design") || des$type != "censored") .baf_stop("'x' must represent a censored model.")
  cc <- des$data[[des$roles$censor]]; tt <- table(cc)
  data.frame(censoring = names(tt), n = as.integer(tt), proportion = as.integer(tt)/sum(tt), stringsAsFactors = FALSE)
}

#' Specify an ordinal Bayesian mixed model
#'
#' @param data A data frame.
#' @param response Ordered factor or integer-coded ordered response.
#' @param fixed One-sided fixed-effects formula or character vector.
#' @param group Optional grouping factors.
#' @param family Ordinal likelihood family.
#' @param link Ordinal link function.
#' @param threshold `"flexible"` or `"equidistant"`.
#' @return An ordinal `bayes_design`.
#' @export
#' @examples
#' # Example 1: cumulative-logit disease severity model
#' d <- bayes_teaching_data("ordinal")
#' bayes_ordinal(d, "severity", ~ treatment, group = "block")
#' # Example 2: cumulative-probit model
#' bayes_ordinal(d, "severity", ~ treatment, family = "cumulative", link = "probit")
#' # Example 3: continuation-ratio model plan
#' bayes_plan(bayes_ordinal(d, "severity", ~ treatment, family = "cratio"))
bayes_ordinal <- function(data, response, fixed = NULL, group = NULL,
                          family = c("cumulative", "cratio", "sratio", "acat"),
                          link = c("logit", "probit", "cloglog", "cauchit"),
                          threshold = c("flexible", "equidistant")) {
  family <- match.arg(family); link <- match.arg(link); threshold <- match.arg(threshold)
  response <- .baf_resolve_name(data, response, "response"); fx <- .baf_fixed_spec(data, fixed)
  group <- .baf_validate_columns(data, group, "group")
  y <- data[[response]]
  if (is.numeric(y)) {
    if (!.baf_is_integerish(y) || length(unique(y[!is.na(y)])) < 3L) .baf_stop("Ordinal numeric responses must contain at least three integer categories.")
    data[[response]] <- ordered(y, levels = sort(unique(y[!is.na(y)])))
  } else if (is.factor(y)) {
    if (nlevels(y) < 3L) .baf_stop("Ordinal responses require at least three categories.")
    if (!is.ordered(y)) data[[response]] <- ordered(y, levels = levels(y))
  } else .baf_stop("Ordinal responses must be ordered factors or integer-coded categories.")
  if (anyNA(data[[response]])) .baf_stop("Missing ordinal responses require a dedicated discrete-data missingness strategy and are not imputed in version 1.3.0.")
  data <- .baf_factorize(data, group)
  .baf_new_design05(data, "ordinal", response, family,
    roles = list(fixed = fx$variables, group = group),
    model_options = list(fixed_rhs = fx$rhs, link = link, threshold = threshold))
}

#' Posterior category probabilities for an ordinal fit
#'
#' @param fit A brms-backed ordinal `bayes_fit`.
#' @param newdata Optional prediction data.
#' @param level Credible interval mass.
#' @param re_formula Group-level effects specification.
#' @param ndraws Optional posterior draw count.
#' @return A long data frame of category probabilities.
#' @export
#' @examples
#' # Example 1: after a local ordinal fit
#' if (FALSE) bayes_ordinal_probabilities(ordinal_fit)
#' # Example 2: population-level probabilities for new treatments
#' if (FALSE) bayes_ordinal_probabilities(ordinal_fit, newdata = ordinal_fit$design$data[1:3, ])
#' # Example 3: use 90 percent intervals
#' if (FALSE) bayes_ordinal_probabilities(ordinal_fit, level = 0.90)
bayes_ordinal_probabilities <- function(fit, newdata = NULL, level = 0.95,
                                        re_formula = NA, ndraws = NULL) {
  if (!inherits(fit, "bayes_fit") || fit$engine != "brms" || fit$design$type != "ordinal") .baf_stop("'fit' must be a brms-backed ordinal bayes_fit.")
  .baf_require("brms", "for ordinal posterior probabilities")
  if (is.null(newdata)) newdata <- fit$design$data
  a <- brms::posterior_epred(fit$backend_fit$fit, newdata = newdata,
                             re_formula = re_formula, allow_new_levels = TRUE)
  if (!is.null(ndraws) && dim(a)[1] > ndraws) a <- a[seq_len(as.integer(ndraws)), , , drop = FALSE]
  alpha <- (1-level)/2; cats <- dimnames(a)[[3]] %||% levels(fit$design$data[[fit$design$response]])
  out <- list(); k <- 1L
  for (i in seq_len(dim(a)[2])) for (j in seq_len(dim(a)[3])) {
    x <- a[,i,j]; q <- stats::quantile(x, c(alpha,.5,1-alpha), names=FALSE)
    out[[k]] <- data.frame(row=i, category=cats[j], mean=mean(x), median=q[2], lower=q[1], upper=q[3], stringsAsFactors=FALSE); k <- k+1L
  }
  do.call(rbind,out)
}

#' Specify a finite Bayesian mixture model
#'
#' @param data A data frame.
#' @param response Continuous response.
#' @param fixed Optional one-sided formula shared by component means.
#' @param group Optional grouping factors.
#' @param components Character vector of mixture component families.
#' @param order Component-identification order; `NULL`, `"mu"`, or `"none"`.
#' @return A mixture `bayes_design`.
#' @export
#' @examples
#' # Example 1: two-component Gaussian seed-weight mixture
#' d <- bayes_teaching_data("mixture")
#' bayes_mixture(d, "seed_weight", ~ treatment)
#' # Example 2: three-component Gaussian mixture
#' bayes_mixture(d, "seed_weight", ~ treatment, components = rep("gaussian", 3))
#' # Example 3: inspect Stan routing
#' bayes_plan(bayes_mixture(d, "seed_weight", ~ treatment))
bayes_mixture <- function(data, response, fixed = NULL, group = NULL,
                          components = c("gaussian", "gaussian"), order = NULL) {
  response <- .baf_resolve_name(data, response, "response"); fx <- .baf_fixed_spec(data, fixed)
  group <- .baf_validate_columns(data, group, "group"); components <- as.character(components)
  allowed <- c("gaussian", "student", "lognormal")
  if (length(components) < 2L || any(!components %in% allowed)) .baf_stop("Version 1.1.0 mixtures require at least two Gaussian, Student-t, or lognormal components.")
  if (!is.numeric(data[[response]]) || anyNA(data[[response]])) .baf_stop("Mixture responses must be complete numeric values.")
  if (any(components == "lognormal") && any(data[[response]] <= 0)) .baf_stop("Lognormal mixture components require a strictly positive response.")
  if (!is.null(order) && !order %in% c("mu", "none")) .baf_stop("'order' must be NULL, 'mu', or 'none'.")
  data <- .baf_factorize(data, group)
  .baf_new_design05(data, "mixture", response, "mixture",
    roles = list(fixed = fx$variables, group = group),
    model_options = list(fixed_rhs = fx$rhs, mixture_components = components,
                         mixture_order = order))
}

#' Posterior probabilities of finite-mixture component membership
#'
#' @param fit A brms-backed mixture fit.
#' @param summary Logical; request summarized probabilities.
#' @param probs Quantiles passed to `brms::pp_mixture()`.
#' @return An array of component-membership probabilities.
#' @export
#' @examples
#' # Example 1: after fitting a mixture locally
#' if (FALSE) bayes_mixture_membership(mixture_fit)
#' # Example 2: return posterior draws instead of summaries
#' if (FALSE) bayes_mixture_membership(mixture_fit, summary = FALSE)
#' # Example 3: custom credible probabilities
#' if (FALSE) bayes_mixture_membership(mixture_fit, probs = c(0.05, 0.5, 0.95))
bayes_mixture_membership <- function(fit, summary = TRUE, probs = c(0.025,0.5,0.975)) {
  if (!inherits(fit, "bayes_fit") || fit$engine != "brms" || fit$design$type != "mixture") .baf_stop("'fit' must be a brms-backed mixture bayes_fit.")
  .baf_require("brms", "for mixture membership probabilities")
  brms::pp_mixture(fit$backend_fit$fit, summary = summary, probs = probs)
}

#' Specify a distributional Bayesian regression
#'
#' Models predictors not only for the response location but also for supported
#' scale, shape, or precision parameters.
#'
#' @param data A data frame.
#' @param response Response column.
#' @param fixed Main one-sided fixed-effects formula or character vector.
#' @param distributional Named list of one-sided formulas, for example `list(sigma = ~ treatment)`.
#' @param group Optional grouping factors for the main location model.
#' @param family Supported response family.
#' @return A distributional `bayes_design`.
#' @export
#' @examples
#' # Example 1: treatment-dependent residual standard deviation
#' d <- bayes_teaching_data("distributional")
#' bayes_distributional(d, "yield", ~ irrigation + treatment, list(sigma = ~ treatment))
#' # Example 2: sigma depends on irrigation and treatment
#' bayes_distributional(d, "yield", ~ irrigation * treatment, list(sigma = ~ irrigation + treatment))
#' # Example 3: inspect routing
#' bayes_plan(bayes_distributional(d, "yield", ~ irrigation + treatment, list(sigma = ~ treatment)))
bayes_distributional <- function(data, response, fixed = NULL, distributional,
                                 group = NULL,
                                 family = c("gaussian", "student", "negbinomial", "gamma", "beta")) {
  family <- match.arg(family); response <- .baf_resolve_name(data, response, "response")
  fx <- .baf_fixed_spec(data, fixed); group <- .baf_validate_columns(data, group, "group")
  if (!is.list(distributional) || is.null(names(distributional)) || any(!nzchar(names(distributional)))) .baf_stop("'distributional' must be a named list of one-sided formulas.")
  allowed <- switch(family,
    gaussian = c("sigma"), student = c("sigma", "nu"), negbinomial = c("shape"),
    gamma = c("shape"), beta = c("phi"), character())
  bad <- setdiff(names(distributional), allowed)
  if (length(bad)) .baf_stop("Unsupported distributional parameter(s) for family '", family, "': ", paste(bad, collapse=", "))
  drhs <- vapply(distributional, function(f) .baf_fixed_spec(data, f)$rhs, character(1))
  .baf_validate_family_response(data, response, family)
  data <- .baf_factorize(data, group)
  .baf_new_design05(data, "distributional", response, family,
    roles = list(fixed = fx$variables, group = group),
    model_options = list(fixed_rhs = fx$rhs, distributional_rhs = drhs))
}

#' Summarize posterior coefficients for distributional parameters
#'
#' @param fit A brms-backed distributional fit.
#' @param dpar Optional distributional-parameter name such as `"sigma"`.
#' @param level Credible interval mass.
#' @return A data frame of distributional coefficients.
#' @export
#' @examples
#' # Example 1: all distributional coefficients after fitting locally
#' if (FALSE) bayes_distributional_effects(distributional_fit)
#' # Example 2: only sigma coefficients
#' if (FALSE) bayes_distributional_effects(distributional_fit, "sigma")
#' # Example 3: use 90 percent intervals
#' if (FALSE) bayes_distributional_effects(distributional_fit, level = 0.90)
bayes_distributional_effects <- function(fit, dpar = NULL, level = 0.95) {
  if (!inherits(fit, "bayes_fit") || fit$engine != "brms" || fit$design$type != "distributional") .baf_stop("'fit' must be a brms-backed distributional bayes_fit.")
  dr <- .baf_parameter_draws(fit); dps <- names(fit$design$model_options$distributional_rhs)
  if (!is.null(dpar)) {
    if (!dpar %in% dps) .baf_stop("Unknown distributional parameter: ", dpar)
    dps <- dpar
  }
  keep <- Reduce(`|`, lapply(dps, function(x) grepl(paste0("^b_", x, "_"), colnames(dr))))
  if (!any(keep)) .baf_stop("No requested distributional coefficients were found.")
  .baf_summarize_parameter_matrix(dr[, keep, drop=FALSE], level)
}
