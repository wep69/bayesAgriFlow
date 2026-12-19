\name{bayes_distributional}
\alias{bayes_distributional}
\title{Specify a distributional Bayesian regression}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_distributional(data, response, fixed = NULL, distributional,
                     group = NULL,
                     family = c("gaussian", "student", "negbinomial",
                                "gamma", "beta"))
}
\arguments{
\item{data}{A data frame.}
\item{response}{Response column.}
\item{fixed}{Main location-model specification.}
\item{distributional}{Named list of formulas for distributional parameters.}
\item{group}{Optional grouping factors.}
\item{family}{Response family.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
d <- bayes_teaching_data("distributional")
bayes_distributional(d, "yield", ~ irrigation + treatment, list(sigma = ~ treatment))

# Example 2
bayes_distributional(d,
    "yield",
    ~ irrigation * treatment,
    list(sigma = ~ irrigation + treatment))

# Example 3
bayes_plan(bayes_distributional(d,
    "yield",
    ~ irrigation + treatment,
    list(sigma = ~ treatment)))
}
