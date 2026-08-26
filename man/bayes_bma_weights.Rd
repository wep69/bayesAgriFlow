\name{bayes_bma_weights}
\alias{bayes_bma_weights}
\title{Compute formal Bayesian model-averaging weights}
\description{
Convert model log marginal likelihoods and prior model probabilities into posterior model probabilities over the supplied candidate-model set.
}
\usage{
bayes_bma_weights(log_marginal, prior_weights = NULL)
}
\arguments{
  \item{log_marginal}{Named numeric vector of model log marginal likelihoods.}
  \item{prior_weights}{Optional prior model probabilities. Equal probabilities are used when omitted.}
}
\value{
A \code{bayes_model_weights} object whose weights are posterior model probabilities conditional on the supplied model set and priors.
}
\examples{
# Example 1
bayes_bma_weights(c(linear = -120.4, quadratic = -116.1, cubic = -117.8))
# Example 2
bayes_bma_weights(c(m1 = -20, m2 = -19), prior_weights = c(m1 = .8, m2 = .2))
# Example 3
bayes_bma_weights(c(simple = -50, complex = -48))$weights
}
