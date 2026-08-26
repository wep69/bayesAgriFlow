\name{bayes_regression}
\alias{bayes_regression}
\title{Specify a quantitative-factor regression}
\description{
Specify a quantitative-factor regression
}
\usage{
bayes_regression(data, response, quantitative)
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Numeric response column.}
  \item{quantitative}{Numeric predictor column.}
}
\value{
A `bayes_design`.
}
\examples{
# Example 1: simple dose regression
bayes_regression(bayes_teaching_data("dose"), "yield", "nitrogen")
# Example 2: inspect the design audit
bayes_design_audit(bayes_regression(bayes_teaching_data("dose"), "yield", "nitrogen"))
# Example 3: fit with the native teaching engine
bayes_fit(bayes_regression(bayes_teaching_data("dose"), "yield", "nitrogen"), draws = 500)
}
