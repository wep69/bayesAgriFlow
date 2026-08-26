\name{bayes_treatment_decision}
\alias{bayes_treatment_decision}
\title{Make a posterior treatment decision from a fitted experiment}
\description{
Obtain treatment-level posterior population draws from a compatible fitted experiment, convert them to utility, choose a Bayes action, and calculate EVPI.
}
\usage{
bayes_treatment_decision(fit, factor, value_per_unit = 1, costs = 0)
}
\arguments{
  \item{fit}{A compatible \code{bayes_fit} object.}
  \item{factor}{Treatment factor whose population-level posterior means define actions.}
  \item{value_per_unit}{Scalar outcome value for linear utility.}
  \item{costs}{Scalar or one cost per treatment action.}
}
\value{
A \code{bayes_treatment_decision} object containing posterior outcome draws, utility, decision, and EVPI.
}
\examples{
# Example 1
fit <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
                 draws = 500, seed = 1)
bayes_treatment_decision(fit, "treatment")
# Example 2
bayes_treatment_decision(fit,"treatment",value_per_unit=1000,costs=c(0,120,240,360))
# Example 3
bayes_treatment_decision(fit,"treatment")$decision$recommended_action
}
