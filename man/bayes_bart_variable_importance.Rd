\name{bayes_bart_variable_importance}
\alias{bayes_bart_variable_importance}
\title{Variable inclusion information for a PyMC-BART fit}
\description{Extract PyMC-BART variable inclusion information from an optional BART fit.}
\usage{
bayes_bart_variable_importance(fit)
}
\arguments{
\item{fit}{A PyMC-BART bayes_fit object.}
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
if (FALSE) bayes_bart_variable_importance(bart_fit)

# Example 2
if (FALSE) head(bayes_bart_variable_importance(bart_fit))

# Example 3
if (FALSE) {
  vi <- bayes_bart_variable_importance(bart_fit)
  print(vi)
}
}
