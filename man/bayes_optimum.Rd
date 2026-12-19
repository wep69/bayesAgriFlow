\name{bayes_optimum}
\alias{bayes_optimum}
\title{Posterior optimum for a fitted quantitative response curve}
\description{
Posterior optimum for a fitted quantitative response curve
}
\usage{
bayes_optimum(fit, domain, grid = 401L, factor_level = NULL,
                          level = 0.95)
}
\arguments{
  \item{fit}{A fitted polynomial or qualitative-by-quantitative `bayes_fit`.}
  \item{domain}{Numeric length-two optimization domain.}
  \item{grid}{Number of grid points.}
  \item{factor_level}{Optional qualitative-factor level for a `qual_quant` model.}
  \item{level}{Credible interval mass.}
}
\value{
A `bayes_optimum` object with draw-level optima and summaries.
}
\examples{
# Example 1: quadratic biological optimum
f <- bayes_fit(bayes_polynomial(bayes_teaching_data("dose"),
    "yield",
    "nitrogen",
    2),
    draws = 600)
bayes_optimum(f, domain = c(0, 200))
# Example 2: a finer optimization grid
bayes_optimum(f, domain = c(0, 200), grid = 501)
# Example 3: 90 percent interval
bayes_optimum(f, domain = c(0, 200), level = 0.90)
}
