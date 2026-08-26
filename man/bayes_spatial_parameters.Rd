\name{bayes_spatial_parameters}
\alias{bayes_spatial_parameters}
\title{Summarize spatial-process parameters}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_spatial_parameters(fit, level = 0.95)
}
\arguments{
\item{fit}{A brms-backed spatial fit.}
\item{level}{Credible interval mass.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
if (FALSE) bayes_spatial_parameters(spatial_fit)

# Example 2
if (FALSE) bayes_spatial_parameters(spatial_fit, level = 0.90)

# Example 3
d <- bayes_teaching_data("spatial")
bayes_plan(bayes_spatial_field(d, "yield", "x", "y", ~ treatment))
}
