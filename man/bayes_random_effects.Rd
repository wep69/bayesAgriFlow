\name{bayes_random_effects}
\alias{bayes_random_effects}
\title{Extract group-level posterior effects from a brms model}
\description{
Extract group-level posterior effects from a brms model
}
\usage{
bayes_random_effects(fit, group = NULL, level = 0.95)
}
\arguments{
  \item{fit}{A brms-backed `bayes_fit`.}
  \item{group}{Optional grouping-factor name.}
  \item{level}{Credible interval mass.}
}
\value{
The corresponding `brms::ranef()` summary.
}
\examples{
# Example 1: all grouping factors
if (FALSE) bayes_random_effects(mixed_fit)
# Example 2: one grouping factor
if (FALSE) bayes_random_effects(mixed_fit, "block")
# Example 3: 90 percent intervals
if (FALSE) bayes_random_effects(mixed_fit, level = 0.90)
}
