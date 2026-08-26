#' Specify a quantitative-factor regression
#'
#' @param data A data frame.
#' @param response Numeric response column.
#' @param quantitative Numeric predictor column.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: simple dose regression
#' bayes_regression(bayes_teaching_data("dose"), "yield", "nitrogen")
#' # Example 2: inspect the design audit
#' bayes_design_audit(bayes_regression(bayes_teaching_data("dose"), "yield", "nitrogen"))
#' # Example 3: fit with the native teaching engine
#' bayes_fit(bayes_regression(bayes_teaching_data("dose"), "yield", "nitrogen"), draws = 500)
bayes_regression <- function(data, response, quantitative) {
  bayes_design(data, response, quantitative = quantitative, type = "regression")
}

#' Specify polynomial regression for a quantitative factor
#'
#' @param data A data frame.
#' @param response Numeric response column.
#' @param quantitative Numeric predictor column.
#' @param degree Polynomial degree from 1 to 3.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: quadratic dose response
#' bayes_polynomial(bayes_teaching_data("dose"), "yield", "nitrogen", degree = 2)
#' # Example 2: cubic model
#' bayes_polynomial(bayes_teaching_data("dose"), "yield", "nitrogen", degree = 3)
#' # Example 3: fit a quadratic model
#' bayes_fit(bayes_polynomial(bayes_teaching_data("dose"), "yield", "nitrogen", 2), draws = 500)
bayes_polynomial <- function(data, response, quantitative, degree = 2L) {
  bayes_design(data, response, quantitative = quantitative, degree = degree,
               type = "polynomial")
}

#' Specify a Bayesian ANCOVA design
#'
#' @param data A data frame.
#' @param response Numeric response column.
#' @param treatment Qualitative treatment factor.
#' @param covariate Numeric covariate.
#' @param block Optional block factor.
#' @param interaction Include treatment-by-covariate interaction.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: common-slope ANCOVA
#' bayes_ancova(bayes_teaching_data("ancova"), "yield", "treatment", "initial_p")
#' # Example 2: treatment-specific slopes
#' bayes_ancova(bayes_teaching_data("ancova"), "yield", "treatment", "initial_p", interaction = TRUE)
#' # Example 3: posterior fit
#' bayes_fit(bayes_ancova(bayes_teaching_data("ancova"), "yield", "treatment", "initial_p"), draws = 500)
bayes_ancova <- function(data, response, treatment, covariate, block = NULL,
                         interaction = FALSE) {
  bayes_design(data, response, treatment = treatment, block = block,
               covariate = covariate, ancova_interaction = interaction,
               type = "ancova")
}

#' Specify a qualitative-by-quantitative regression
#'
#' @param data A data frame.
#' @param response Numeric response column.
#' @param factor Qualitative factor.
#' @param quantitative Numeric predictor.
#' @param block Optional block factor.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1: cultivar-specific dose curves
#' bayes_qual_quant(bayes_teaching_data("qual_quant"), "yield", "cultivar", "nitrogen")
#' # Example 2: inspect the generated analysis plan
#' bayes_plan(bayes_qual_quant(bayes_teaching_data("qual_quant"), "yield", "cultivar", "nitrogen"))
#' # Example 3: fit the interaction model
#' bayes_fit(bayes_qual_quant(bayes_teaching_data("qual_quant"), "yield", "cultivar", "nitrogen"), draws = 500)
bayes_qual_quant <- function(data, response, factor, quantitative, block = NULL) {
  bayes_design(data, response, treatment = factor, quantitative = quantitative,
               block = block, type = "qual_quant")
}

.baf_curve_draws <- function(fit, x, factor_level = NULL) {
  des <- fit$design
  var <- des$roles$quantitative
  if (is.null(var)) .baf_stop("This model does not define a quantitative predictor.")
  nd <- data.frame(x)
  names(nd) <- var
  if (des$type == "qual_quant") {
    fac <- des$roles$treatment
    lev <- levels(des$data[[fac]])
    if (is.null(factor_level)) factor_level <- lev[1]
    if (!factor_level %in% lev) .baf_stop("Unknown factor level: ", factor_level)
    nd[[fac]] <- factor(rep(factor_level, nrow(nd)), levels = lev)
  }
  if (!is.null(des$roles$block)) {
    b <- des$roles$block
    nd[[b]] <- factor(rep(levels(des$data[[b]])[1], nrow(nd)), levels = levels(des$data[[b]]))
  }
  if (fit$engine == "native") {
    beta <- fit$backend_fit$coefficient_draws
    tt <- stats::delete.response(stats::terms(fit$backend_fit$formula))
    X <- stats::model.matrix(tt, nd, contrasts.arg = fit$backend_fit$contrasts)
    X <- X[, colnames(beta), drop = FALSE]
    return(beta %*% t(X))
  }
  if (fit$engine == "brms") {
    .baf_require("brms", "for posterior dose-response predictions")
    return(brms::posterior_epred(fit$backend_fit$fit, newdata = nd,
                                 re_formula = NA, allow_new_levels = TRUE))
  }
  .baf_stop("Posterior curve draws require a posterior-estimation engine.")
}

#' Posterior optimum for a fitted quantitative response curve
#'
#' @param fit A fitted polynomial or qualitative-by-quantitative `bayes_fit`.
#' @param domain Numeric length-two optimization domain.
#' @param grid Number of grid points.
#' @param factor_level Optional qualitative-factor level for a `qual_quant` model.
#' @param level Credible interval mass.
#' @return A `bayes_optimum` object with draw-level optima and summaries.
#' @export
#' @examples
#' # Example 1: quadratic biological optimum
#' f <- bayes_fit(bayes_polynomial(bayes_teaching_data("dose"), "yield", "nitrogen", 2), draws = 600)
#' bayes_optimum(f, domain = c(0, 200))
#' # Example 2: a finer optimization grid
#' bayes_optimum(f, domain = c(0, 200), grid = 501)
#' # Example 3: 90 percent interval
#' bayes_optimum(f, domain = c(0, 200), level = 0.90)
bayes_optimum <- function(fit, domain, grid = 401L, factor_level = NULL,
                          level = 0.95) {
  if (!inherits(fit, "bayes_fit")) .baf_stop("'fit' must be a bayes_fit.")
  if (!fit$design$type %in% c("regression", "polynomial", "qual_quant", "nonlinear", "smooth", "gp"))
    .baf_stop("bayes_optimum() requires a quantitative response-curve model.")
  if (length(domain) != 2L || any(!is.finite(domain)) || domain[1] >= domain[2])
    .baf_stop("'domain' must contain two increasing finite values.")
  grid <- as.integer(grid); if (grid < 51L) .baf_stop("Use at least 51 grid points.")
  x <- seq(domain[1], domain[2], length.out = grid)
  mu <- .baf_curve_draws(fit, x, factor_level = factor_level)
  j <- max.col(mu, ties.method = "first")
  xopt <- x[j]
  yopt <- mu[cbind(seq_len(nrow(mu)), j)]
  a <- (1-level)/2
  qx <- stats::quantile(xopt, c(a, .5, 1-a), names = FALSE)
  qy <- stats::quantile(yopt, c(a, .5, 1-a), names = FALSE)
  out <- list(
    summary = data.frame(
      optimum_median = qx[2], optimum_lower = qx[1], optimum_upper = qx[3],
      response_median = qy[2], response_lower = qy[1], response_upper = qy[3],
      p_lower_boundary = mean(j == 1L), p_upper_boundary = mean(j == grid),
      p_interior = mean(j > 1L & j < grid), factor_level = factor_level %||% NA_character_,
      stringsAsFactors = FALSE),
    optimum_draws = xopt, response_draws = yopt, domain = domain, grid = x,
    factor_level = factor_level, level = level
  )
  class(out) <- "bayes_optimum"
  out
}

#' Bayesian economic optimum from posterior response curves
#'
#' @param fit A fitted quantitative response-curve model.
#' @param domain Numeric optimization domain.
#' @param output_price Revenue per response unit.
#' @param input_cost_per_unit Linear cost per unit of the quantitative input.
#' @param fixed_cost Optional fixed cost.
#' @param grid Number of grid points.
#' @param factor_level Optional qualitative-factor level.
#' @param level Credible interval mass.
#' @return A `bayes_optimum` object whose response field is net return.
#' @export
#' @examples
#' # Example 1: economic nitrogen optimum
#' f <- bayes_fit(bayes_polynomial(bayes_teaching_data("dose"), "yield", "nitrogen", 2), draws = 600)
#' bayes_economic_optimum(f, c(0, 200), output_price = 1.2, input_cost_per_unit = 0.8)
#' # Example 2: include a fixed operational cost
#' bayes_economic_optimum(f, c(0, 200), 1.2, 0.8, fixed_cost = 20)
#' # Example 3: use a finer grid
#' bayes_economic_optimum(f, c(0, 200), 1.2, 0.8, grid = 501)
bayes_economic_optimum <- function(fit, domain, output_price, input_cost_per_unit,
                                    fixed_cost = 0, grid = 401L,
                                    factor_level = NULL, level = 0.95) {
  if (!is.finite(output_price) || output_price <= 0) .baf_stop("'output_price' must be positive.")
  if (!is.finite(input_cost_per_unit) || input_cost_per_unit < 0) .baf_stop("'input_cost_per_unit' must be non-negative.")
  x <- seq(domain[1], domain[2], length.out = as.integer(grid))
  mu <- .baf_curve_draws(fit, x, factor_level = factor_level)
  net <- sweep(mu * output_price, 2, input_cost_per_unit * x + fixed_cost, "-")
  j <- max.col(net, ties.method = "first")
  xopt <- x[j]; nopt <- net[cbind(seq_len(nrow(net)), j)]
  a <- (1-level)/2; qx <- stats::quantile(xopt,c(a,.5,1-a),names=FALSE); qn <- stats::quantile(nopt,c(a,.5,1-a),names=FALSE)
  out <- list(summary=data.frame(optimum_median=qx[2], optimum_lower=qx[1], optimum_upper=qx[3],
                                 net_return_median=qn[2], net_return_lower=qn[1], net_return_upper=qn[3],
                                 p_positive_net_return=mean(nopt>0), factor_level=factor_level %||% NA_character_),
              optimum_draws=xopt, response_draws=nopt, domain=domain, grid=x,
              factor_level=factor_level, level=level,
              economics=list(output_price=output_price,input_cost_per_unit=input_cost_per_unit,fixed_cost=fixed_cost))
  class(out) <- "bayes_optimum"; out
}

#' @export
print.bayes_optimum <- function(x, ...) {
  cat("<bayes_optimum>\n")
  print(x$summary, row.names = FALSE)
  invisible(x)
}
