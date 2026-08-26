\name{bayes_spatial_field}
\alias{bayes_spatial_field}
\title{Specify a Bayesian spatial field-trial model}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_spatial_field(data, response, x_coord, y_coord, fixed = NULL,
                    block = NULL, group = NULL,
                    family = c("gaussian", "student"),
                    cov = c("exp_quad", "matern32", "matern52",
                            "exponential"),
                    k = NULL, scale = TRUE)
}
\arguments{
\item{data}{A data frame.}
\item{response}{Continuous response column.}
\item{x_coord}{Numeric field x coordinate.}
\item{y_coord}{Numeric field y coordinate.}
\item{fixed}{Optional fixed-effects specification.}
\item{block}{Optional block factor.}
\item{group}{Additional grouping factors.}
\item{family}{Gaussian or Student-t family.}
\item{cov}{Gaussian-process covariance kernel.}
\item{k}{Optional approximate GP basis size.}
\item{scale}{Scale spatial coordinates.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
d <- bayes_teaching_data("spatial")
bayes_spatial_field(d, "yield", "x", "y", ~ treatment, block = "block")

# Example 2
bayes_spatial_field(d, "yield", "x", "y", ~ treatment, family = "student")

# Example 3
bayes_plan(bayes_spatial_field(d, "yield", "x", "y", ~ treatment, k = 30))
}
