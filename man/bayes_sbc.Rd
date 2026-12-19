\name{bayes_sbc}
\alias{bayes_sbc}
\title{Simulation based calibration for a scalar estimand}
\description{Simulate from the prior and likelihood, then rank the generating value among independent posterior draws. Ties are randomized. Check rank histograms and coverage across many replicates.}
\usage{bayes_sbc(simulate, posterior, reps = 100L, seed = 42L)}
\arguments{
\item{simulate}{Zero argument function returning a list with scalar truth and data.}
\item{posterior}{Function taking data and returning a fixed number of independent posterior draws.}
\item{reps}{Number of prior simulations.}
\item{seed}{Random seed.}}
\value{Data frame with truth, posterior mean, draw count, rank from zero and central interval coverage.}
\examples{
# Example 1: known-truth normal model, exact posterior
s <- bayes_sbc(function() { a <- stats::rnorm(1)
                            list(truth = a, data = stats::rnorm(1, a)) },
               function(y) stats::rnorm(100, y / 2, sqrt(0.5)),
               reps = 50, seed = 1)
head(s)
# Example 2: ranks should look discrete-uniform under correct computation
table(cut(s$rank, breaks = 5))
# Example 3: a deliberately wrong posterior is visible in the ranks
bad <- bayes_sbc(function() { a <- stats::rnorm(1)
                              list(truth = a, data = stats::rnorm(1, a)) },
                 function(y) stats::rnorm(100, y, 0.1),
                 reps = 50, seed = 1)
mean(bad$rank)
}
