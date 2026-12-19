\name{bayes_prior}
\alias{bayes_prior}
\title{Specify priors for bayesAgriFlow}
\description{
Version 0.3.0 provides transparent regularizing defaults for posterior estimation. These defaults are not universal scientific priors. Users should inspect prior predictive behavior and replace them when domain knowledge is available. Bayes-factor backends may use their own proper default priors, which are reported separately.
}
\usage{
bayes_prior(strategy = c("regularizing", "skeptical", "weak", "custom"),
                        coefficient_scale = NULL, intercept_scale = NULL,
                        sigma_shape = 2, sigma_scale = 1,
                        brms_prior = NULL, native_center = NULL,
                        native_reference_sd = NULL)
}
\arguments{
  \item{strategy}{`"regularizing"`, `"skeptical"`, `"weak"`, or `"custom"`.}
  \item{coefficient_scale}{Scale multiplier for non-intercept Gaussian coefficients in the native engine, relative to residual scale.}
  \item{intercept_scale}{Scale multiplier for the intercept.}
  \item{sigma_shape}{Shape of the inverse-gamma prior on residual variance in the native engine.}
  \item{sigma_scale}{Scale/rate parameter used for the inverse-gamma prior.}
  \item{brms_prior}{Optional explicit `brms` prior object or vector.}
  \item{native_center}{Optional fixed native intercept prior mean.}
  \item{native_reference_sd}{Optional positive fixed native reference scale.}
}
\value{
A `bayes_prior` object.
}
\examples{
# Example 1: regularizing prior
bayes_prior()
# Example 2: more skeptical coefficient prior
bayes_prior("skeptical")
# Example 3: custom prior scales
bayes_prior("custom", coefficient_scale = 1.5, intercept_scale = 4,
            sigma_shape = 3, sigma_scale = 1)
}
