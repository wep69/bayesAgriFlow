\name{bayes_gp}
\alias{bayes_gp}
\title{Specify a Bayesian Gaussian-process response model}
\description{Create a brms Gaussian-process model for one or more numeric predictors, with optional approximate basis and grouping.}
\usage{
bayes_gp(data, response, predictors, by = NULL, cov = c("exp_quad",
         "matern32", "matern52", "exponential", "matern12"), k = NULL,
         iso = TRUE, scale = TRUE, group = NULL,
         family = c("gaussian", "student"))
}
\arguments{
\item{data}{A data frame.}
\item{response}{Response column name.}
\item{predictors}{Character vector of predictor columns.}
\item{by}{Optional factor for varying smooths or Gaussian processes.}
\item{cov}{Gaussian-process covariance kernel.}
\item{k}{Basis dimension or approximation size.}
\item{iso}{Whether the Gaussian process is isotropic.}
\item{scale}{Whether predictors are internally scaled for the Gaussian process.}
\item{group}{Optional grouping factor.}
\item{family}{Response family supported by the wrapper.}
}
\value{An object or summary described in the function documentation.}
\details{
This interface is part of bayesAgriFlow 1.0.0. Optional brms, Stan, and Python
backends are never installed or invoked silently. Scientific interpretation
should be based on posterior uncertainty, model diagnostics, and the stated
estimand rather than on a single index.
}
\examples{
# Example 1
d <- bayes_teaching_data("gp")
bayes_gp(d, "yield", c("nitrogen", "water"))

# Example 2
bayes_gp(d, "yield", c("nitrogen", "water"), cov = "matern32")

# Example 3
bayes_plan(bayes_gp(d, "yield", "nitrogen", k = 20))
}
