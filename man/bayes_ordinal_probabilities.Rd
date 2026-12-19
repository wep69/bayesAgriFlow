\name{bayes_ordinal_probabilities}
\alias{bayes_ordinal_probabilities}
\title{Posterior category probabilities for an ordinal fit}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_ordinal_probabilities(fit, newdata = NULL, level = 0.95,
                            re_formula = NA, ndraws = NULL)
}
\arguments{
\item{fit}{A brms-backed ordinal fit.}
\item{newdata}{Optional prediction data.}
\item{level}{Credible interval mass.}
\item{re_formula}{Group-level prediction specification.}
\item{ndraws}{Optional number of draws.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
if (FALSE) bayes_ordinal_probabilities(ordinal_fit)

# Example 2
if (FALSE) bayes_ordinal_probabilities(ordinal_fit,
    newdata = ordinal_fit$design$data[1:3,
    ])

# Example 3
if (FALSE) bayes_ordinal_probabilities(ordinal_fit, level = 0.90)
}
