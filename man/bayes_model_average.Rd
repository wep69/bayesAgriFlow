\name{bayes_model_average}
\alias{bayes_model_average}
\title{Average posterior predictive distributions across Bayesian models}
\description{
Combine compatible model-specific posterior predictions using supplied weights or predictive PSIS-LOO weights. Mixture draws preserve between-model uncertainty.
}
\usage{
bayes_model_average(fits, newdata = NULL, weights = NULL,
                    method = c("stacking", "pseudobma+", "pseudobma"),
                    type = c("mean", "predictive"), level = 0.95,
                    ndraws = NULL, seed = 20260824, ...)
}
\arguments{
  \item{fits}{Named list of compatible \code{bayes_fit} objects.}
  \item{newdata}{Optional common prediction data.}
  \item{weights}{Optional numeric weights or a \code{bayes_model_weights} object.}
  \item{method}{Predictive weighting method when \code{weights} is omitted.}
  \item{type}{Expected-response or posterior-predictive averaging.}
  \item{level}{Credible interval mass.}
  \item{ndraws}{Optional maximum number of mixture draws.}
  \item{seed}{Random seed for mixture-component sampling.}
  \item{...}{Passed to \code{bayes_model_weights()} when weights are computed internally.}
}
\value{
A \code{bayes_model_average} object containing summaries, mixture draws, weighted-mean draws, model predictions, and weights.
}
\examples{
# Example 1
if (FALSE) bayes_model_average(list(linear = fit1, quadratic = fit2))
# Example 2
if (FALSE) {
  w <- bayes_bma_weights(c(linear = -120, quadratic = -116))
  bayes_model_average(list(linear = fit1, quadratic = fit2), weights = w)
}
# Example 3
if (FALSE) bayes_model_average(list(m1=fit1,m2=fit2), type="predictive", ndraws=1000)
}
