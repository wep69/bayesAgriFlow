\name{bayesian-rsm-1.1}
\alias{bayes_rsm}
\alias{bayes_pseudoquadratic}
\alias{bayes_rsm_canonical}
\alias{bayes_rsm_optimum}
\alias{bayes_rsm_economic_optimum}
\alias{bayes_rsm_steepest}
\alias{bayes_rsm_ridge}
\alias{bayes_rsm_desirability}
\title{Bayesian Response-Surface Modeling, Geometry, and Optimization}
\description{Fit-ready first- and second-order Bayesian response surfaces, transformed pseudoquadratic fertilizer models, draw-by-draw canonical geometry, bounded biological and economic optima, steepest and ridge paths, and multiresponse desirability.}
\usage{
bayes_rsm(data, response, factors = NULL, order = 2L,
  family = c("gaussian", "student"))

bayes_pseudoquadratic(data, response, factors, powers = 0.5,
  family = c("gaussian", "student"))

bayes_rsm_canonical(fit, level = 0.95, tolerance = 1e-8,
  max_draws = 1000L)

bayes_rsm_optimum(fit, bounds, goal = c("max", "min"),
  max_draws = 500L, level = 0.95, start = NULL)

bayes_rsm_economic_optimum(fit, bounds, output_price, input_costs,
  fixed_cost = 0, max_draws = 500L, level = 0.95)

bayes_rsm_steepest(fit, direction = c("ascent", "descent"),
  start = NULL, step = 0.25, n_steps = 10L, level = 0.95)

bayes_rsm_ridge(fit, radii = seq(0, 1.5, length.out = 8),
  goal = c("max", "min"), directions = 1000L, seed = 20260826,
  level = 0.95)

bayes_rsm_desirability(fits, specs, bounds, weights = NULL,
  grid_n = 15L, max_draws = 300L, level = 0.95)
}
\arguments{
  \item{data}{Observed data frame or response-surface design carrying a response.}
  \item{response}{Response column.}
  \item{factors}{Quantitative factor columns.}
  \item{order}{Polynomial order 1 or 2.}
  \item{family}{Gaussian or Student-t response family.}
  \item{powers}{Positive fractional transformation powers.}
  \item{fit}{Fitted response-surface \code{bayes_fit}.}
  \item{level}{Credible interval mass.}
  \item{tolerance}{Canonical eigenvalue tolerance.}
  \item{max_draws}{Maximum posterior draws used by a derived analysis.}
  \item{bounds}{Named factor bounds for bounded optimization.}
  \item{goal}{Maximize or minimize.}
  \item{start}{Optional starting point.}
  \item{output_price}{Positive response-unit price.}
  \item{input_costs}{Named factor-unit costs.}
  \item{fixed_cost}{Constant cost.}
  \item{direction}{Steepest ascent or descent.}
  \item{step}{Path step length.}
  \item{n_steps}{Number of path steps.}
  \item{radii}{Radii used for ridge search.}
  \item{directions}{Number of sampled directions per nonzero radius.}
  \item{seed}{Random seed.}
  \item{fits}{Named list of compatible fitted RSM response models.}
  \item{specs}{Named response desirability specifications.}
  \item{weights}{Optional positive response weights.}
  \item{grid_n}{Grid resolution used by desirability optimization.}
}
\value{\code{bayes_rsm()} and \code{bayes_pseudoquadratic()} return fit-ready \code{bayes_design} objects. Derived functions return posterior geometry, path, or \code{bayes_rsm_optimum} objects.}
\details{Second-order geometry is computed for every retained posterior draw rather than only at the posterior mean. Pseudoquadratic models use an explicit transformed-quadratic definition, \eqn{z_j=x_j^{a_j}}, with linear, squared, and interaction terms in \eqn{z}. This avoids a non-identifiable literal duplication that appears in the printed equation of the 2002 source article. The source ambiguity is documented rather than silently reproduced.}
\references{Box, G. E. P. and Wilson, K. B. (1951). On the Experimental Attainment of Optimum Conditions. \emph{Journal of the Royal Statistical Society: Series B}, 13(1), 1--38. \doi{10.1111/j.2517-6161.1951.tb00067.x}.}
\examples{
d <- bayes_teaching_data("ccd")
des <- bayes_rsm(d, "yield", c("coded_N", "coded_P"))
fit <- bayes_fit(des, engine = "native", draws = 200)
bayes_rsm_canonical(fit)
bayes_rsm_optimum(fit, list(coded_N=c(-1.5,1.5), coded_P=c(-1.5,1.5)), max_draws=50)
}
