\name{bayes_fit_dose_response}
\alias{bayes_fit_dose_response}
\title{Fit a Bayesian dose-response curve (base-R Metropolis)}
\description{
Four-parameter log-logistic, Brain-Cousens or Cedergreen hormesis
models with normal errors, fitted by random-walk Metropolis.
Priors are weakly informative and scaled to the response; the
prior-predictive bracket check from the design is carried into the
fit object.
}
\usage{
bayes_fit_dose_response(design,
    model = c("ll4",
    "brain_cousens",
    "cedergreen"),
    draws = 4000,
    seed = 1)
}
\arguments{
\item{design}{A `bayes_dose_design` (single curve).}
\item{model}{Curve model.}
\item{draws}{Posterior draws after burn-in.}
\item{seed}{Seed.}
}
\value{
A `bayes_dose_fit`.
}
\examples{
# Example 1: Brain-Cousens hormesis model
d <- bayes_teaching_data("dose_response")
fit <- bayes_fit_dose_response(bayes_design_dose(d, "dose", "biomass"),
                               model = "brain_cousens", draws = 2000)
bayes_estimand_ed(fit)

# Example 2: plain log-logistic (no hormesis term)
fit2 <- bayes_fit_dose_response(bayes_design_dose(d, "dose", "biomass"),
                                model = "ll4", draws = 2000)
bayes_estimand_ed(fit2)

# Example 3: hormesis estimand
bayes_estimand_hormesis(fit, delta = 0.3)
}
