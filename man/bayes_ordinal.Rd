\name{bayes_ordinal}
\alias{bayes_ordinal}
\title{Specify an ordinal Bayesian model}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_ordinal(data, response, fixed = NULL, group = NULL,
              family = c("cumulative", "cratio", "sratio", "acat"),
              link = c("logit", "probit", "cloglog", "cauchit"),
              threshold = c("flexible", "equidistant"))
}
\arguments{
\item{data}{A data frame.}
\item{response}{Ordered factor or integer-coded ordered response.}
\item{fixed}{Fixed-effects specification.}
\item{group}{Optional grouping factors.}
\item{family}{Ordinal likelihood family.}
\item{link}{Ordinal link function.}
\item{threshold}{Threshold parameterization.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
d <- bayes_teaching_data("ordinal")
bayes_ordinal(d, "severity", ~ treatment, group = "block")

# Example 2
bayes_ordinal(d, "severity", ~ treatment, family = "cumulative", link = "probit")

# Example 3
bayes_plan(bayes_ordinal(d, "severity", ~ treatment, family = "cratio"))
}
