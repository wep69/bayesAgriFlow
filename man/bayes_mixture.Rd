\name{bayes_mixture}
\alias{bayes_mixture}
\title{Specify a finite Bayesian mixture model}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_mixture(data, response, fixed = NULL, group = NULL,
              components = c("gaussian", "gaussian"), order = NULL)
}
\arguments{
\item{data}{A data frame.}
\item{response}{Continuous response.}
\item{fixed}{Common fixed-effects specification.}
\item{group}{Optional grouping factors.}
\item{components}{Mixture component families.}
\item{order}{Component-identification ordering rule.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
d <- bayes_teaching_data("mixture")
bayes_mixture(d, "seed_weight", ~ treatment)

# Example 2
bayes_mixture(d, "seed_weight", ~ treatment, components = rep("gaussian", 3))

# Example 3
bayes_plan(bayes_mixture(d, "seed_weight", ~ treatment))
}
