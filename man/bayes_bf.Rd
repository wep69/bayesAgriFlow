\name{bayes_bf}
\alias{bayes_bf}
\title{Compare Bayesian models with a Bayes factor}
\description{
For two `brms` fits this calls the `brms` bridge-sampling interface. Proper priors and saved parameters are required. For fixed-design BayesFactor fits, leaving `fit0` empty returns the model-evidence table.
}
\usage{
bayes_bf(fit1, fit0 = NULL, prior_odds = 1, ...)
}
\arguments{
  \item{fit1}{First `bayes_fit`.}
  \item{fit0}{Optional second `bayes_fit`.}
  \item{prior_odds}{Prior odds for `fit1` versus `fit0` when reported.}
  \item{...}{Passed to `brms::bayes_factor()` for two brms fits.}
}
\value{
A data frame or backend Bayes-factor object.
}
\examples{
# Example 1: model-space BFs in a CRD
if (requireNamespace("BayesFactor", quietly = TRUE)) {
  f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
                 engine = "bayesfactor")
  bayes_bf(f)
}

# Example 2: prior odds are reported separately
if (requireNamespace("BayesFactor", quietly = TRUE)) {
  f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
                 engine = "bayesfactor")
  bayes_bf(f, prior_odds = 2)
}

# Example 3: two brms fits can be bridge-sampled after local fitting
if (FALSE) {
  bf <- bayes_bf(full_fit, reduced_fit)
}
}
