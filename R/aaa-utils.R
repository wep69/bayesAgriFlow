.baf_stop <- function(...) stop(..., call. = FALSE)
.baf_warn <- function(...) warning(..., call. = FALSE)

.baf_require <- function(pkg, why = NULL) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    msg <- paste0("Optional package '", pkg, "' is required")
    if (!is.null(why)) msg <- paste0(msg, " ", why)
    .baf_stop(msg, ".")
  }
  invisible(TRUE)
}

.baf_chr <- function(x) {
  if (is.null(x)) return(NULL)
  as.character(substitute(x))
}

.baf_resolve_name <- function(data, x, arg) {
  if (is.null(x)) return(NULL)
  if (is.character(x) && length(x) == 1L) nm <- x else nm <- deparse(substitute(x))
  if (!nm %in% names(data)) .baf_stop("'", arg, "' must name a column in data: ", nm)
  nm
}

.baf_validate_columns <- function(data, x, arg, allow_null = TRUE) {
  if (is.null(x)) {
    if (allow_null) return(NULL)
    .baf_stop("'", arg, "' must be supplied.")
  }
  x <- as.character(x)
  miss <- setdiff(x, names(data))
  if (length(miss)) .baf_stop("Unknown column(s) in '", arg, "': ", paste(miss, collapse = ", "))
  x
}

.baf_fixed_spec <- function(data, fixed) {
  if (is.null(fixed)) return(list(rhs = "1", variables = character()))
  if (inherits(fixed, "formula")) {
    if (length(fixed) != 2L) .baf_stop("'fixed' must be a one-sided formula or a character vector.")
    vars <- all.vars(fixed)
    miss <- setdiff(vars, names(data))
    if (length(miss)) .baf_stop("Unknown fixed-effect column(s): ", paste(miss, collapse = ", "))
    rhs <- paste(deparse(fixed[[2]], width.cutoff = 500L), collapse = "")
    return(list(rhs = rhs, variables = vars))
  }
  vars <- .baf_validate_columns(data, fixed, "fixed", allow_null = FALSE)
  list(rhs = paste(vars, collapse = " + "), variables = vars)
}

.baf_validate_random_slopes <- function(data, random_slopes) {
  if (is.null(random_slopes)) return(list())
  if (!is.list(random_slopes) || is.null(names(random_slopes)) || any(!nzchar(names(random_slopes)))) {
    .baf_stop("'random_slopes' must be a named list such as list(block = 'dose').")
  }
  groups <- names(random_slopes)
  miss_g <- setdiff(groups, names(data))
  if (length(miss_g)) .baf_stop("Unknown random-slope grouping column(s): ", paste(miss_g, collapse = ", "))
  out <- lapply(random_slopes, function(x) {
    x <- as.character(x)
    miss <- setdiff(x, names(data))
    if (length(miss)) .baf_stop("Unknown random-slope predictor(s): ", paste(miss, collapse = ", "))
    x
  })
  names(out) <- groups
  out
}

.baf_validate_nested <- function(data, nested) {
  if (is.null(nested)) return(list())
  if (!is.list(nested)) nested <- list(nested)
  out <- lapply(nested, function(x) {
    x <- as.character(x)
    if (length(x) < 2L) .baf_stop("Each nested specification must contain at least two grouping columns.")
    miss <- setdiff(x, names(data))
    if (length(miss)) .baf_stop("Unknown nested grouping column(s): ", paste(miss, collapse = ", "))
    x
  })
  out
}

.baf_quant <- function(x, probs = c(0.025, 0.5, 0.975)) {
  stats::quantile(x, probs = probs, na.rm = TRUE, names = FALSE)
}

.baf_summarize_draws_vector <- function(x) {
  q <- .baf_quant(x)
  data.frame(
    mean = mean(x),
    median = q[2],
    sd = stats::sd(x),
    q2.5 = q[1],
    q97.5 = q[3],
    stringsAsFactors = FALSE
  )
}

.baf_make_response_sd <- function(y) {
  s <- stats::sd(y, na.rm = TRUE)
  if (!is.finite(s) || s <= 0) s <- 1
  s
}

.baf_model_matrix <- function(formula, data) {
  tt <- stats::delete.response(stats::terms(formula))
  stats::model.matrix(tt, data = data)
}

.baf_draw_mvn <- function(n, mu, Sigma) {
  p <- length(mu)
  ev <- eigen((Sigma + t(Sigma)) / 2, symmetric = TRUE)
  vals <- pmax(ev$values, 0)
  A <- ev$vectors %*% diag(sqrt(vals), nrow = p)
  Z <- matrix(stats::rnorm(n * p), nrow = n, ncol = p)
  sweep(Z %*% t(A), 2, mu, "+")
}

.baf_match_factor <- function(data, factor) {
  if (is.null(factor)) .baf_stop("A factor name must be supplied.")
  if (!factor %in% names(data)) .baf_stop("Unknown factor: ", factor)
  if (!is.factor(data[[factor]])) data[[factor]] <- factor(data[[factor]])
  data
}

.baf_effect_label <- function(a, b) paste0(a, " - ", b)

.baf_formula_text <- function(f) paste(deparse(f, width.cutoff = 500L), collapse = "")

.baf_design_label <- function(type) {
  switch(type,
    crd = "Completely randomized design",
    rcbd = "Randomized complete block design",
    latin_square = "Latin square design",
    factorial = "Qualitative factorial design",
    split_plot = "Split-plot design",
    regression = "Quantitative-factor regression",
    polynomial = "Polynomial regression",
    ancova = "Analysis of covariance",
    qual_quant = "Qualitative-by-quantitative regression",
    mixed = "General mixed-effects model",
    repeated = "Repeated-measures mixed model",
    split_split = "Split-split-plot design",
    strip_plot = "Strip-plot design",
    glmm = "Generalized linear mixed model",
    nonlinear = "Nonlinear Bayesian response model",
    smooth = "Bayesian smoothing-spline model",
    gp = "Gaussian-process regression model",
    bart = "Bayesian additive regression trees",
    spatial = "Spatial field-trial model",
    spatiotemporal = "Spatiotemporal agricultural model",
    remote_sensing = "Bayesian remote-sensing model",
    gxe = "Hierarchical genotype-by-environment model",
    multivariate = "Multivariate Bayesian model",
    measurement_error = "Measurement-error model",
    missing = "Joint missing-data model",
    censored = "Censored-response model",
    ordinal = "Ordinal-response model",
    mixture = "Finite mixture model",
    distributional = "Distributional regression model",
    rsm = "Bayesian response-surface model",
    rsm_pseudo = "Bayesian pseudoquadratic response-surface model",
    type
  )
}

.baf_family_label <- function(family) {
  switch(family,
    gaussian = "Gaussian",
    student = "Student-t",
    bernoulli = "Bernoulli",
    binomial = "Binomial",
    poisson = "Poisson",
    negbinomial = "Negative binomial",
    gamma = "Gamma",
    lognormal = "Lognormal",
    beta = "Beta",
    weibull = "Weibull",
    skew_normal = "Skew normal",
    cumulative = "Cumulative ordinal",
    cratio = "Continuation-ratio ordinal",
    sratio = "Stopping-ratio ordinal",
    acat = "Adjacent-category ordinal",
    zero_inflated_poisson = "Zero-inflated Poisson",
    zero_inflated_negbinomial = "Zero-inflated negative binomial",
    hurdle_poisson = "Hurdle Poisson",
    hurdle_negbinomial = "Hurdle negative binomial",
    zero_one_inflated_beta = "Zero-one-inflated Beta",
    multivariate = "Multivariate",
    mixture = "Finite mixture",
    family
  )
}

.baf_is_integerish <- function(x, tol = 1e-8) {
  all(is.na(x) | abs(x - round(x)) < tol)
}

.baf_validate_family_response <- function(data, response, family, trials = NULL) {
  y <- data[[response]]
  if (family %in% c("gaussian", "student", "gamma", "lognormal", "beta", "weibull", "skew_normal") && !is.numeric(y)) {
    .baf_stop("Family '", family, "' requires a numeric response.")
  }
  if (family == "bernoulli") {
    ok <- is.logical(y) || (is.numeric(y) && all(is.na(y) | y %in% c(0, 1)))
    if (!ok) .baf_stop("Bernoulli responses must contain only 0 and 1.")
  }
  if (family %in% c("poisson", "negbinomial")) {
    if (!is.numeric(y) || any(y < 0, na.rm = TRUE) || !.baf_is_integerish(y)) {
      .baf_stop("Count responses must be non-negative integers.")
    }
  }
  if (family %in% c("gamma", "lognormal", "weibull") && any(y <= 0, na.rm = TRUE)) {
    .baf_stop("Family '", family, "' requires strictly positive responses.")
  }
  if (family == "beta" && any(y <= 0 | y >= 1, na.rm = TRUE)) {
    .baf_stop("Beta responses must lie strictly between 0 and 1 in version 1.3.0.")
  }
  if (family == "binomial") {
    if (is.null(trials)) .baf_stop("A binomial model requires a 'trials' column.")
    n <- data[[trials]]
    if (!is.numeric(y) || !is.numeric(n) || any(y < 0 | n <= 0 | y > n, na.rm = TRUE) ||
        !.baf_is_integerish(y) || !.baf_is_integerish(n)) {
      .baf_stop("Binomial response and trials must be integer counts with 0 <= response <= trials.")
    }
  }
  invisible(TRUE)
}

.baf_future_roles <- c(
  "row_coordinate", "column_coordinate", "genotype", "environment",
  "cluster", "replicate", "coordinates", "measurement_error", "censoring",
  "weights", "spatial_group", "multivariate_response", "smooth_by",
  "gp_by", "bart_predictors", "nonlinear_parameter", "x_coordinate",
  "y_coordinate", "response_se", "censoring_upper", "imputation_model",
  "distributional_parameter", "mixture_component"
)

`%||%` <- function(x, y) if (is.null(x)) y else x

.baf_summarize_parameter_matrix <- function(x, level = 0.95) {
  x <- as.matrix(x)
  if (!ncol(x)) return(data.frame())
  if (!is.finite(level) || level <= 0 || level >= 1) .baf_stop("'level' must lie between 0 and 1.")
  a <- (1 - level) / 2
  out <- lapply(seq_len(ncol(x)), function(j) {
    q <- stats::quantile(x[, j], c(a, 0.5, 1-a), na.rm = TRUE, names = FALSE)
    data.frame(parameter = colnames(x)[j], mean = mean(x[,j], na.rm=TRUE),
               median = q[2], sd = stats::sd(x[,j], na.rm=TRUE),
               lower = q[1], upper = q[3], stringsAsFactors = FALSE)
  })
  z <- do.call(rbind, out); rownames(z) <- NULL; z
}
