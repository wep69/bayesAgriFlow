\name{bayes_strip_plot}
\alias{bayes_strip_plot}
\title{Specify a Bayesian strip-plot design}
\description{
Specify a Bayesian strip-plot design
}
\usage{
bayes_strip_plot(data, response, block, strip_row, strip_column,
                             strip_row_id, strip_column_id)
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Response column.}
  \item{block}{Block factor.}
  \item{strip_row}{Treatment factor assigned to row-oriented strips.}
  \item{strip_column}{Treatment factor assigned to column-oriented strips.}
  \item{strip_row_id}{Unique row-strip experimental-unit identifier.}
  \item{strip_column_id}{Unique column-strip experimental-unit identifier.}
}
\value{
A `bayes_design`.
}
\examples{
# Example 1: create a strip-plot design
d <- bayes_teaching_data("strip_plot")
bayes_strip_plot(d, "yield", "block", "nitrogen", "irrigation",
                 "row_strip_id", "column_strip_id")

# Example 2: audit strip randomization
des <- bayes_strip_plot(d, "yield", "block", "nitrogen", "irrigation",
                        "row_strip_id", "column_strip_id")
bayes_design_audit(des)

# Example 3: inspect the compiled plan
bayes_plan(des)
}
