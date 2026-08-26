\name{bayes_decision_sensitivity}
\alias{bayes_decision_sensitivity}
\title{Evaluate treatment decisions over an outcome-value grid}
\description{
Recompute treatment-level linear-utility decisions over a grid of output values while holding the fitted posterior and action costs fixed.
}
\usage{
bayes_decision_sensitivity(fit, factor, value_grid, costs = 0)
}
\arguments{
  \item{fit}{A compatible \code{bayes_fit} object.}
  \item{factor}{Treatment factor defining actions.}
  \item{value_grid}{Numeric vector of outcome values to evaluate.}
  \item{costs}{Scalar or one action cost per treatment.}
}
\value{
A data frame showing the recommended action and associated decision summaries at each value in the grid.
}
\examples{
# Example 1
fit <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
                 draws = 500, seed = 1)
bayes_decision_sensitivity(fit, "treatment", c(500, 1000, 1500))
# Example 2
bayes_decision_sensitivity(fit,"treatment",c(750,1000),costs=c(0,120,240,360))
# Example 3
head(bayes_decision_sensitivity(fit,"treatment",seq(500,1500,250)))
}
