\name{bayes_utility}
\alias{bayes_utility}
\title{Convert posterior outcomes into utility draws}
\description{
Create action-specific posterior utility draws from posterior outcome draws using a linear value-minus-cost rule or a user-supplied utility function.
}
\usage{
bayes_utility(outcome_draws, value_per_unit = 1, action_costs = 0,
              utility_fun = NULL, actions = NULL)
}
\arguments{
  \item{outcome_draws}{Numeric draws-by-actions matrix.}
  \item{value_per_unit}{Scalar converting outcomes to value for the default utility.}
  \item{action_costs}{Scalar or one cost per action.}
  \item{utility_fun}{Optional function receiving outcome, action, value_per_unit, and cost.}
  \item{actions}{Optional action labels.}
}
\value{
A \code{bayes_utility} object containing utility and original outcome draws plus declared assumptions.
}
\examples{
# Example 1
y <- cbind(Control=rnorm(1000,5,.4),
    Fertilized=rnorm(1000,6,.5)); bayes_utility(y,1200,c(0,650))
# Example 2
bayes_utility(y, value_per_unit=1, action_costs=0)
# Example 3
bayes_utility(y, 1200, c(0, 650),
              utility_fun = function(outcome, action, value_per_unit, cost)
                sqrt(pmax(value_per_unit * outcome - cost, 0)))
}
