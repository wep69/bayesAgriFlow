\name{bayes_loo}
\alias{bayes_loo}
\title{Compute PSIS-LOO for a brms-backed model}
\description{
Compute PSIS-LOO for a brms-backed model
}
\usage{
bayes_loo(fit, ...)
}
\arguments{
  \item{fit}{A brms-backed `bayes_fit`.}
  \item{...}{Passed to `brms::loo()`.}
}
\value{
A `loo` object.
}
\examples{
# Example 1: compute LOO after a local mixed-model fit
if (FALSE) bayes_loo(mixed_fit)
# Example 2: save pointwise information
if (FALSE) bayes_loo(mixed_fit, pointwise = TRUE)
# Example 3: inspect Pareto-k diagnostics
if (FALSE) loo::pareto_k_table(bayes_loo(mixed_fit))
}
