\name{bayes_crd}
\alias{bayes_crd}
\title{Specify a completely randomized design}
\description{
Specify a completely randomized design
}
\usage{
bayes_crd(data, response, treatment)
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Response column name.}
  \item{treatment}{Treatment column name.}
}
\value{
A `bayes_design`.
}
\examples{
# Example 1
bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
# Example 2
d <- bayes_teaching_data("crd"); d$treatment <- relevel(d$treatment, "Control")
bayes_crd(d, "yield", "treatment")
# Example 3
des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
bayes_design_audit(des)
}
