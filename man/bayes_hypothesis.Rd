\name{bayes_hypothesis}
\alias{bayes_hypothesis}
\title{Evaluate a directional posterior hypothesis for a model parameter}
\description{
Evaluate a directional posterior hypothesis for a model parameter
}
\usage{
bayes_hypothesis(fit, parameter, value = 0,
                             direction = c("greater", "less"))
}
\arguments{
  \item{fit}{A `bayes_fit`.}
  \item{parameter}{Exact posterior parameter name.}
  \item{value}{Reference value.}
  \item{direction}{`"greater"` or `"less"`.}
}
\value{
A one-row data frame.
}
\examples{
# Example 1: inspect names first
f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
               draws = 500)
names1 <- bayes_summary(f)$parameter
names1

# Example 2: probability that a treatment coefficient is positive
p <- setdiff(names1, c("(Intercept)", "sigma"))[1]
bayes_hypothesis(f, p, value = 0, direction = "greater")

# Example 3: probability that the same coefficient is below 0.5
bayes_hypothesis(f, p, value = 0.5, direction = "less")
}
