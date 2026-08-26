\name{bayes_multivariate}
\alias{bayes_multivariate}
\title{Specify a multivariate Bayesian model}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_multivariate(data, responses, fixed = NULL, group = NULL,
                   families = "gaussian", rescor = TRUE)
}
\arguments{
\item{data}{A data frame.}
\item{responses}{Character vector of response columns.}
\item{fixed}{Shared fixed-effects specification.}
\item{group}{Optional grouping factors.}
\item{families}{One response family or one per response.}
\item{rescor}{Estimate residual response correlations when supported.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
d <- bayes_teaching_data("multivariate")
bayes_multivariate(d, c("biomass", "nitrogen_uptake"), ~ treatment, group = "block")

# Example 2
bayes_multivariate(d, c("biomass", "nitrogen_uptake"), ~ treatment, rescor = FALSE)

# Example 3
bayes_plan(bayes_multivariate(d, c("biomass", "nitrogen_uptake"), ~ treatment))
}
