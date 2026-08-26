\name{bayes_nonlinear_models}
\alias{bayes_nonlinear_models}
\title{Available nonlinear response templates}
\description{List the nonlinear response templates implemented in version 1.0.0.}
\usage{
bayes_nonlinear_models(model = NULL)
}
\arguments{
\item{model}{Optional character template name; when `NULL`, all templates are returned.}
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
bayes_nonlinear_models()

# Example 2
names(bayes_nonlinear_models())

# Example 3
bayes_nonlinear_models()[["mitscherlich"]]
}
