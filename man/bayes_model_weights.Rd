\name{bayes_model_weights}
\alias{bayes_model_weights}
\title{Compute predictive model weights}
\description{
Compute predictive stacking, pseudo-BMA+, or pseudo-BMA weights from compatible brms-backed Bayesian models using PSIS-LOO predictive information.
}
\details{
Models must use the same response columns, row order, shared data columns,
and trials/exposure definitions. Predictor sets can differ. Include stable
observation IDs as shared columns when rows could otherwise be ambiguous.
Verify response scale and likelihood support before comparing models.
}
\usage{
bayes_model_weights(fits,
                    method = c("stacking", "pseudobma+", "pseudobma"),
                    cores = 1, bb_n = 1000, seed = 20260824, moment_match = FALSE)
}
\arguments{
  \item{fits}{Named list of two or more compatible \code{bayes_fit} objects.}
  \item{method}{Predictive weighting method.}
  \item{cores}{Number of CPU cores passed to \code{loo::loo_model_weights()}.}
  \item{bb_n}{Number of Bayesian-bootstrap replicates for pseudo-BMA+.}
  \item{moment_match}{Request moment matching in brms. Requires all Stan parameters saved.}
  \item{seed}{Random seed used by pseudo-BMA+ weighting.}
}
\value{
A \code{bayes_model_weights} object. Its weights are predictive combination weights, not posterior model probabilities.
}
\examples{
# Example 1
if (FALSE) bayes_model_weights(list(linear = fit1, quadratic = fit2))
# Example 2
if (FALSE) bayes_model_weights(list(m1 = fit1, m2 = fit2), method = "pseudobma+")
# Example 3
if (FALSE) bayes_model_weights(list(m1 = fit1,
    m2 = fit2),
    method = "pseudobma",
    cores = 4)
}
