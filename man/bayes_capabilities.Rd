\name{bayes_capabilities}
\alias{bayes_capabilities}
\title{Show the bayesAgriFlow capability registry}
\description{
The registry is explicit about which design structures are available through each engine. A backend is selected because it supports the requested scientific structure, not simply because it is installed.
}
\usage{
bayes_capabilities(design = NULL)
}
\arguments{
  \item{design}{Optional design type used to filter the registry.}
}
\value{
A data frame.
}
\examples{
# Example 1: all capabilities
bayes_capabilities()
# Example 2: repeated-measures capabilities
bayes_capabilities("repeated")
# Example 3: generalized mixed-model route
subset(bayes_capabilities(), design == "glmm")
}
