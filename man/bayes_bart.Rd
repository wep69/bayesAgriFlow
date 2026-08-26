\name{bayes_bart}
\alias{bayes_bart}
\title{Specify Bayesian additive regression trees}
\description{Create an optional PyMC/PyMC-BART design with deterministic R-side predictor encoding.}
\usage{
bayes_bart(data, response, predictors,
           family = c("gaussian", "bernoulli"), trees = 50L,
           alpha = 0.95, beta = 2,
           leaf_response = c("constant", "linear", "mix"))
}
\arguments{
\item{data}{A data frame.}
\item{response}{Response column name.}
\item{predictors}{Character vector of predictor columns.}
\item{family}{Response family supported by the wrapper.}
\item{trees}{Number of BART trees.}
\item{alpha}{Tree-depth prior parameter.}
\item{beta}{Tree-depth prior exponent.}
\item{leaf_response}{PyMC-BART leaf-response type.}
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
d <- bayes_teaching_data("bart")
bayes_bart(d, "yield", c("nitrogen", "water", "soil_p", "cultivar"))

# Example 2
bayes_bart(d, "yield", c("nitrogen", "water", "soil_p"), trees = 100)

# Example 3
bayes_plan(bayes_bart(d, "yield", c("nitrogen", "water", "soil_p")))
}
