\name{bayes_setup_pymc}
\alias{bayes_setup_pymc}
\title{Inspect or explicitly create the optional PyMC environment}
\description{Inspect the optional Python backend and, only when explicitly requested, create a reticulate virtual environment with PyMC and PyMC-BART.}
\usage{
bayes_setup_pymc(install = FALSE, envname = "bayesAgriFlow-pymc",
                 python = NULL, packages = c("pymc>=6", "pymc-bart>=0.12",
                 "arviz>=1.1", "numpy"))
}
\arguments{
\item{install}{Logical; installation occurs only when TRUE.}
\item{envname}{Name of the reticulate virtual environment.}
\item{python}{Optional Python executable used to create the environment.}
\item{packages}{Character vector of Python package requirements for the environment.}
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
bayes_setup_pymc()

# Example 2
bayes_setup_pymc(install = FALSE)$available

# Example 3
if (FALSE) bayes_setup_pymc(install = TRUE)
}
