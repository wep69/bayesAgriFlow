\name{bayes_latin_square}
\alias{bayes_latin_square}
\title{Specify a Latin square design}
\description{
Specify a Latin square design
}
\usage{
bayes_latin_square(data, response, treatment, row, column)
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Response column name.}
  \item{treatment}{Treatment column name.}
  \item{row}{Row factor.}
  \item{column}{Column factor.}
}
\value{
A `bayes_design`.
}
\examples{
# Example 1
bayes_latin_square(bayes_teaching_data("latin_square"), "biomass",
                   "treatment", "row", "column")
# Example 2
des <- bayes_latin_square(bayes_teaching_data("latin_square"), "biomass",
                          "treatment", "row", "column")
bayes_design_audit(des)
# Example 3
des <- bayes_latin_square(bayes_teaching_data("latin_square"), "biomass",
                          "treatment", "row", "column")
bayes_plan(des, goal = c("estimation", "evidence"))
}
