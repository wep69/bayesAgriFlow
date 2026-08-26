\name{bayes_factorial}
\alias{bayes_factorial}
\title{Specify a qualitative factorial design}
\description{
Specify a qualitative factorial design
}
\usage{
bayes_factorial(data, response, factors, block = NULL)
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Response column name.}
  \item{factors}{Character vector of qualitative factorial predictors.}
  \item{block}{Optional block factor.}
}
\value{
A `bayes_design`.
}
\examples{
# Example 1
bayes_factorial(bayes_teaching_data("factorial"), "yield",
                c("cultivar", "fertilizer"), "block")
# Example 2
des <- bayes_factorial(bayes_teaching_data("factorial"), "yield",
                       c("cultivar", "fertilizer"), "block")
bayes_design_audit(des)
# Example 3
des <- bayes_factorial(bayes_teaching_data("factorial"), "yield",
                       c("cultivar", "fertilizer"), "block")
bayes_plan(des)
}
