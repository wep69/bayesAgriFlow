\name{bayes_smooth}
\alias{bayes_smooth}
\title{Specify a Bayesian smooth response model}
\description{Create a brms/mgcv smooth-response design using a spline term and optional grouping structure.}
\usage{
bayes_smooth(data, response, quantitative, by = NULL, k = 10L,
             basis = "tp", group = NULL, family = c("gaussian", "student"))
}
\arguments{
\item{data}{A data frame.}
\item{response}{Response column name.}
\item{quantitative}{Numeric quantitative predictor column.}
\item{by}{Optional factor for varying smooths or Gaussian processes.}
\item{k}{Basis dimension or approximation size.}
\item{basis}{Spline basis supplied to the smooth term.}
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
d <- bayes_teaching_data("smooth")
bayes_smooth(d, "biomass", "soil_moisture")

# Example 2
bayes_smooth(d, "biomass", "soil_moisture", k = 12)

# Example 3
bayes_plan(bayes_smooth(d, "biomass", "soil_moisture", family = "student"))
}
