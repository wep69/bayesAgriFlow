\name{bayes_distributional_effects}
\alias{bayes_distributional_effects}
\title{Summarize distributional posterior coefficients}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_distributional_effects(fit, dpar = NULL, level = 0.95)
}
\arguments{
\item{fit}{A brms-backed distributional fit.}
\item{dpar}{Optional distributional parameter name.}
\item{level}{Credible interval mass.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
if (FALSE) bayes_distributional_effects(distributional_fit)

# Example 2
if (FALSE) bayes_distributional_effects(distributional_fit, "sigma")

# Example 3
if (FALSE) bayes_distributional_effects(distributional_fit, level = 0.90)
}
