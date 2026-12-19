\name{bayes_qual_quant}
\alias{bayes_qual_quant}
\title{Specify a qualitative-by-quantitative regression}
\description{
Specify a qualitative-by-quantitative regression
}
\usage{
bayes_qual_quant(data, response, factor, quantitative, block = NULL)
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Numeric response column.}
  \item{factor}{Qualitative factor.}
  \item{quantitative}{Numeric predictor.}
  \item{block}{Optional block factor.}
}
\value{
A `bayes_design`.
}
\examples{
# Example 1: cultivar-specific dose curves
bayes_qual_quant(bayes_teaching_data("qual_quant"), "yield", "cultivar", "nitrogen")
# Example 2: inspect the generated analysis plan
bayes_plan(bayes_qual_quant(bayes_teaching_data("qual_quant"),
    "yield",
    "cultivar",
    "nitrogen"))
# Example 3: fit the interaction model
bayes_fit(bayes_qual_quant(bayes_teaching_data("qual_quant"), "yield",
          "cultivar", "nitrogen"), draws = 500)
}
