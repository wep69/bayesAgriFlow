\name{bayes_censored}
\alias{bayes_censored}
\title{Specify a censored-response Bayesian model}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_censored(data, response, fixed = NULL, censor,
               censor_upper = NULL, group = NULL,
               family = c("gaussian", "student", "lognormal", "gamma",
                          "weibull"))
}
\arguments{
\item{data}{A data frame.}
\item{response}{Response or censoring boundary.}
\item{fixed}{Fixed-effects specification.}
\item{censor}{Censoring indicator column.}
\item{censor_upper}{Upper boundary for interval-censored observations.}
\item{group}{Optional grouping factors.}
\item{family}{Continuous response family.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
d <- bayes_teaching_data("censored")
bayes_censored(d, "residue", ~ treatment, "censor", group = "block", family = "lognormal")

# Example 2
bayes_censored(d, "residue", ~ treatment, "censor", family = "gaussian")

# Example 3
bayes_censoring_summary(bayes_censored(d,
    "residue",
    ~ treatment,
    "censor",
    family = "lognormal"))
}
