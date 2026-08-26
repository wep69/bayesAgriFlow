# brms nonlinear-formula and prior helpers.

.baf_nonlinear_brms_formula <- function(design) {
  .baf_require("brms", "to construct a nonlinear brms formula")
  r <- design$response; x <- design$roles$quantitative
  model <- design$model_options$nonlinear_model
  if (model == "michaelis_menten") {
    main <- stats::as.formula(paste(r, "~ asym *", x, "/ (half +", x, ")"))
    return(brms::bf(main, asym ~ 1, half ~ 1, nl = TRUE))
  }
  if (model == "mitscherlich") {
    main <- stats::as.formula(paste(r, "~ lower + (asym - lower) * (1 - exp(-rate *", x, "))"))
    return(brms::bf(main, lower ~ 1, asym ~ 1, rate ~ 1, nl = TRUE))
  }
  if (model == "logistic4") {
    main <- stats::as.formula(paste(r, "~ lower + (upper - lower) / (1 + exp((ed50 -", x, ") / scale))"))
    return(brms::bf(main, lower ~ 1, upper ~ 1, ed50 ~ 1, scale ~ 1, nl = TRUE))
  }
  if (model == "gompertz") {
    main <- stats::as.formula(paste(r, "~ lower + (upper - lower) * exp(-exp(-rate * (", x, " - inflection)))"))
    return(brms::bf(main, lower ~ 1, upper ~ 1, rate ~ 1, inflection ~ 1, nl = TRUE))
  }
  .baf_stop("Unknown nonlinear template: ", model)
}

.baf_nonlinear_default_strings <- function(design, prior) {
  y <- design$data[[design$response]]; x <- design$data[[design$roles$quantitative]]
  sy <- .baf_make_response_sd(y); ymin <- min(y); ymax <- max(y); xr <- diff(range(x)); if (!is.finite(xr) || xr <= 0) xr <- 1
  xm <- stats::median(x)
  model <- design$model_options$nonlinear_model
  if (model == "michaelis_menten") return(c(
    asym = sprintf("normal(%.10g, %.10g)", ymax, 2 * sy),
    half = sprintf("lognormal(%.10g, 1)", log(max(xm, xr/10, 1e-6)))
  ))
  if (model == "mitscherlich") return(c(
    lower = sprintf("normal(%.10g, %.10g)", ymin, sy),
    asym = sprintf("normal(%.10g, %.10g)", ymax, 2 * sy),
    rate = sprintf("lognormal(%.10g, 1)", log(1 / xr))
  ))
  if (model == "logistic4") return(c(
    lower = sprintf("normal(%.10g, %.10g)", ymin, sy),
    upper = sprintf("normal(%.10g, %.10g)", ymax, 2 * sy),
    ed50 = sprintf("normal(%.10g, %.10g)", xm, xr / 2),
    scale = sprintf("lognormal(%.10g, 0.8)", log(max(xr / 5, 1e-6)))
  ))
  if (model == "gompertz") return(c(
    lower = sprintf("normal(%.10g, %.10g)", ymin, sy),
    upper = sprintf("normal(%.10g, %.10g)", ymax, 2 * sy),
    rate = sprintf("lognormal(%.10g, 1)", log(1 / xr)),
    inflection = sprintf("normal(%.10g, %.10g)", xm, xr / 2)
  ))
  .baf_stop("Unknown nonlinear template.")
}

.baf_nonlinear_brms_prior <- function(design, prior) {
  defaults <- .baf_nonlinear_default_strings(design, prior)
  custom <- design$model_options$nonlinear_parameter_priors
  if (length(custom)) defaults[names(custom)] <- as.character(custom)
  positive <- c("half", "rate", "scale")
  # Empty brmsprior seed keeps the accumulated object in class 'brmsprior'.
  out <- brms::empty_prior()
  for (nm in names(defaults)) {
    if (nm %in% positive) out <- c(out, brms::set_prior(defaults[[nm]], class = "b", nlpar = nm, lb = 0)) else
      out <- c(out, brms::set_prior(defaults[[nm]], class = "b", nlpar = nm))
  }
  sy <- .baf_make_response_sd(design$data[[design$response]])
  out <- c(out, brms::set_prior(sprintf("student_t(3, 0, %.10g)", sy), class = "sigma"))
  if (design$family == "student") out <- c(out, brms::set_prior("gamma(2, 0.1)", class = "nu"))
  out
}
