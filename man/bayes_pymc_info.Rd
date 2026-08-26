\name{bayes_pymc_info}
\alias{bayes_pymc_info}
\title{Inspect the optional PyMC environment}
\description{Report whether reticulate, PyMC, PyMC-BART, ArviZ, and NumPy are available, without installing anything.}
\usage{
bayes_pymc_info()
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
bayes_pymc_info()

# Example 2
bayes_pymc_info()$pymc

# Example 3
bayes_pymc_info()$pymc_bart
}
