\name{bayes_variance_components}
\alias{bayes_variance_components}
\title{Summarize posterior variance components and dependence parameters}
\description{
Summarize posterior variance components and dependence parameters
}
\usage{
bayes_variance_components(fit, level = 0.95)
}
\arguments{
  \item{fit}{A `bayes_fit` from a posterior-estimation engine.}
  \item{level}{Credible interval mass.}
}
\value{
A data frame for group SDs, correlations, residual sigma, and AR parameters when they exist.
}
\examples{
# Example 1: function is intended for a local brms mixed fit
if (FALSE) bayes_variance_components(mixed_fit)
# Example 2: request 90 percent intervals
if (FALSE) bayes_variance_components(mixed_fit, level = 0.90)
# Example 3: repeated-measures dependence parameters
if (FALSE) bayes_variance_components(repeated_fit)
}
