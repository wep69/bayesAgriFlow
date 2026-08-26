\name{bayes_mixture_membership}
\alias{bayes_mixture_membership}
\title{Posterior mixture component memberships}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_mixture_membership(fit, summary = TRUE, probs = c(0.025, 0.5, 0.975))
}
\arguments{
\item{fit}{A brms-backed mixture fit.}
\item{summary}{Return summarized rather than draw-level probabilities.}
\item{probs}{Requested posterior quantiles.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
if (FALSE) bayes_mixture_membership(mixture_fit)

# Example 2
if (FALSE) bayes_mixture_membership(mixture_fit, summary = FALSE)

# Example 3
if (FALSE) bayes_mixture_membership(mixture_fit, probs = c(0.05, 0.5, 0.95))
}
