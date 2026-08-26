\name{bayes_gxe_components}
\alias{bayes_gxe_components}
\title{Extract genotype-by-environment variance components}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_gxe_components(fit, level = 0.95)
}
\arguments{
\item{fit}{A G x E fit.}
\item{level}{Credible interval mass.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
if (FALSE) bayes_gxe_components(gxe_fit)

# Example 2
if (FALSE) bayes_gxe_components(gxe_fit, 0.90)

# Example 3
d <- bayes_teaching_data("gxe")
bayes_plan(bayes_gxe(d, "yield", "genotype", "environment", "block"))
}
