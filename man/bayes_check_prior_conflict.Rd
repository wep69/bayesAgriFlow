\name{bayes_check_prior_conflict}
\alias{bayes_check_prior_conflict}
\title{Prior-data conflict and sensitivity check (base R)}
\description{
Compares prior and posterior draws: standardised mean shift,
overlap coefficient and the posterior mass outside the prior 95%
interval. When the `priorsense` package is installed, its
power-scaling diagnostics (Kallioinen et al., 2024) are the
reference route; this base-R check is the always-available screen
and never activates priorsense silently.
}
\usage{
bayes_check_prior_conflict(prior_draws, posterior_draws)
}
\arguments{
\item{prior_draws}{Numeric vector of prior draws.}
\item{posterior_draws}{Numeric vector of posterior draws.}
}
\value{
A `bayes_estimand150` object with the conflict table.
}
\examples{
# Example 1: compatible prior and posterior
set.seed(1)
bayes_check_prior_conflict(rnorm(4000, 0, 1), rnorm(4000, .3, .4))

# Example 2: conflicting prior (posterior far in the prior tail)
set.seed(2)
bayes_check_prior_conflict(rnorm(4000, 0, .3), rnorm(4000, 2, .3))

# Example 3: uninformative prior, likelihood dominates
set.seed(3)
bayes_check_prior_conflict(rnorm(4000, 0, 10), rnorm(4000, .5, .2))
}
