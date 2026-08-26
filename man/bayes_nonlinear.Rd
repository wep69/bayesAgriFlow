\name{bayes_nonlinear}
\alias{bayes_nonlinear}
\title{Specify a Bayesian nonlinear response model}
\description{Create a design-aware nonlinear response model for fitting through brms and Stan.}
\usage{
bayes_nonlinear(data, response, quantitative, model = c("mitscherlich",
                "michaelis_menten", "logistic4", "gompertz"),
                family = c("gaussian", "student"), parameter_priors = NULL)
}
\arguments{
\item{data}{A data frame.}
\item{response}{Response column name.}
\item{quantitative}{Numeric quantitative predictor column.}
\item{model}{Named nonlinear template.}
\item{family}{Response family supported by the wrapper.}
\item{parameter_priors}{Optional named prior strings for nonlinear parameters.}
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
d <- bayes_teaching_data("nonlinear")
bayes_nonlinear(d, "yield", "nitrogen")

# Example 2
bayes_nonlinear(d, "yield", "nitrogen", model = "michaelis_menten")

# Example 3
bayes_plan(bayes_nonlinear(d, "yield", "nitrogen", family = "student"))
}
