\name{bayes_prior_elicit}
\alias{bayes_prior_elicit}
\title{Elicit a prior by quantile matching (base R)}
\description{
Matches a two-parameter family to two expert quantiles. This is the
base-R route; the SHELF package (Suggests) offers interactive
elicitation and pooling when installed, and is never activated
silently.
}
\usage{
bayes_prior_elicit(quantiles, family = c("normal", "lognormal", "gamma", "beta"))
}
\arguments{
\item{quantiles}{Named numeric vector of two quantiles, e.g. `c("0.25" = 4, "0.75" = 8)`.}
\item{family}{Prior family.}
}
\value{
A `bayes_prior_elicited` object with parameters and a quantile check table.
}
\examples{
# Example 1: normal prior for a yield effect from quartiles
bayes_prior_elicit(c("0.25" = 0.2, "0.75" = 0.8), "normal")

# Example 2: lognormal prior for a positive rate
bayes_prior_elicit(c("0.1" = 2, "0.9" = 9), "lognormal")

# Example 3: beta prior for a control proportion
bayes_prior_elicit(c("0.25" = 0.6, "0.75" = 0.85), "beta")
}
