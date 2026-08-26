\name{bayes_rcbd}
\alias{bayes_rcbd}
\title{Specify a randomized complete block design}
\description{
Specify a randomized complete block design
}
\usage{
bayes_rcbd(data, response, treatment, block)
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Response column name.}
  \item{treatment}{Treatment column name.}
  \item{block}{Block column name.}
}
\value{
A `bayes_design`.
}
\examples{
# Example 1
bayes_rcbd(bayes_teaching_data("rcbd"), "yield", "cultivar", "block")
# Example 2
des <- bayes_rcbd(bayes_teaching_data("rcbd"), "yield", "cultivar", "block")
bayes_plan(des)
# Example 3
des <- bayes_rcbd(bayes_teaching_data("rcbd"), "yield", "cultivar", "block")
bayes_design_audit(des)
}
