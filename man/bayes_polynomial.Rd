\name{bayes_polynomial}
\alias{bayes_polynomial}
\title{Specify polynomial regression for a quantitative factor}
\description{
Specify polynomial regression for a quantitative factor
}
\usage{
bayes_polynomial(data, response, quantitative, degree = 2L)
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Numeric response column.}
  \item{quantitative}{Numeric predictor column.}
  \item{degree}{Polynomial degree from 1 to 3.}
}
\value{
A `bayes_design`.
}
\examples{
# Example 1: quadratic dose response
bayes_polynomial(bayes_teaching_data("dose"), "yield", "nitrogen", degree = 2)
# Example 2: cubic model
bayes_polynomial(bayes_teaching_data("dose"), "yield", "nitrogen", degree = 3)
# Example 3: fit a quadratic model
bayes_fit(bayes_polynomial(bayes_teaching_data("dose"),
    "yield",
    "nitrogen",
    2),
    draws = 500)
}
