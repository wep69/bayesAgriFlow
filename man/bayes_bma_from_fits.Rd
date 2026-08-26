\name{bayes_bma_from_fits}
\alias{bayes_bma_from_fits}
\title{Compute BMA posterior model probabilities from fitted brms models}
\description{
Repeat bridge sampling for compatible brms-backed models, retain repeated log marginal likelihood estimates for numerical stability assessment, and convert their mean log marginal likelihoods to posterior model probabilities.
}
\usage{
bayes_bma_from_fits(fits, prior_weights = NULL, repetitions = 3L,
  seed = 20260824, ...)
}
\arguments{
  \item{fits}{Named list of two or more brms-backed \code{bayes_fit} objects.}
  \item{prior_weights}{Optional prior model probabilities.}
  \item{repetitions}{Number of independent bridge-sampling repetitions per model; at least two.}
  \item{seed}{Base random seed.}
  \item{...}{Passed to \code{brms::bridge_sampler()}.}
}
\value{
A \code{bayes_bma} object containing posterior model-probability weights, repeated log marginal likelihoods, stability summaries, and bridge-sampling objects.
}
\examples{
# Example 1
if (FALSE) bayes_bma_from_fits(list(linear = fit1, quadratic = fit2))
# Example 2
if (FALSE) bayes_bma_from_fits(list(m1 = fit1, m2 = fit2), repetitions = 5)
# Example 3
if (FALSE) bayes_bma_from_fits(list(simple = fit1, complex = fit2),
  prior_weights = c(simple = .7, complex = .3))
}
