\name{bayes_multivariate_correlations}
\alias{bayes_multivariate_correlations}
\title{Summarize multivariate residual correlations}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_multivariate_correlations(fit, level = 0.95)
}
\arguments{
\item{fit}{A multivariate brms-backed fit.}
\item{level}{Credible interval mass.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
if (FALSE) bayes_multivariate_correlations(multivariate_fit)

# Example 2
if (FALSE) bayes_multivariate_correlations(multivariate_fit, 0.90)

# Example 3
d <- bayes_teaching_data("multivariate")
bayes_plan(bayes_multivariate(d, c("biomass", "nitrogen_uptake"), ~ treatment))
}
