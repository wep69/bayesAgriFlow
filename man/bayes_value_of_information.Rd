\name{bayes_value_of_information}
\alias{bayes_value_of_information}
\title{Compute expected value of perfect information}
\description{
Compute EVPI as the expected utility obtainable with perfect knowledge of the uncertain state minus the expected utility of the best current action.
}
\usage{
bayes_value_of_information(utility, information_cost = 0)
}
\arguments{
  \item{utility}{A utility object or draws-by-actions utility matrix.}
  \item{information_cost}{Optional cost subtracted from gross EVPI to report net EVPI.}
}
\value{
A one-row data frame with current maximum expected utility, perfect-information expected utility, EVPI, information cost, and net EVPI.
}
\examples{
# Example 1
u <- cbind(A=rnorm(2000,100,20),B=rnorm(2000,105,25)); bayes_value_of_information(u)
# Example 2
bayes_value_of_information(u, information_cost=4)
# Example 3
bayes_value_of_information(bayes_utility(u))
}
