\name{bayes_economic_optimum}
\alias{bayes_economic_optimum}
\title{Bayesian economic optimum from posterior response curves}
\description{
Bayesian economic optimum from posterior response curves
}
\usage{
bayes_economic_optimum(fit, domain, output_price, input_cost_per_unit,
                                    fixed_cost = 0, grid = 401L,
                                    factor_level = NULL, level = 0.95)
}
\arguments{
  \item{fit}{A fitted quantitative response-curve model.}
  \item{domain}{Numeric optimization domain.}
  \item{output_price}{Revenue per response unit.}
  \item{input_cost_per_unit}{Linear cost per unit of the quantitative input.}
  \item{fixed_cost}{Optional fixed cost.}
  \item{grid}{Number of grid points.}
  \item{factor_level}{Optional qualitative-factor level.}
  \item{level}{Credible interval mass.}
}
\value{
A `bayes_optimum` object whose response field is net return.
}
\examples{
# Example 1: economic nitrogen optimum
f <- bayes_fit(bayes_polynomial(bayes_teaching_data("dose"),
    "yield",
    "nitrogen",
    2),
    draws = 600)
bayes_economic_optimum(f, c(0, 200), output_price = 1.2, input_cost_per_unit = 0.8)
# Example 2: include a fixed operational cost
bayes_economic_optimum(f, c(0, 200), 1.2, 0.8, fixed_cost = 20)
# Example 3: use a finer grid
bayes_economic_optimum(f, c(0, 200), 1.2, 0.8, grid = 501)
}
