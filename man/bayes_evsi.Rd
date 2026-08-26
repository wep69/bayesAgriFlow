\name{bayes_evsi}
\alias{bayes_evsi}
\title{Compute expected value of sample information from nested simulation output}
\description{
Aggregate a pre-posterior simulation in which each row of the conditional expected-utility matrix represents one possible future dataset after Bayesian updating.
}
\usage{
bayes_evsi(current_utility, conditional_expected_utility, information_cost = 0)
}
\arguments{
  \item{current_utility}{Current posterior utility draws by action.}
  \item{conditional_expected_utility}{Matrix with one row per simulated future dataset and one column per action; cells are posterior expected utilities after that dataset.}
  \item{information_cost}{Optional cost of collecting the sample information.}
}
\value{
A one-row data frame containing EVSI, net EVSI, EVPI upper bound, and a diagnostic indicating whether the Monte Carlo EVSI estimate exceeds EVPI.
}
\examples{
# Example 1
set.seed(1)
cur <- cbind(A=rnorm(1000,10,2), B=rnorm(1000,11,3))
ceu <- cbind(A=rnorm(200,10,1), B=rnorm(200,11,1))
bayes_evsi(cur, ceu)
# Example 2
bayes_evsi(cur,ceu,information_cost=.2)
# Example 3
bayes_evsi(cur,ceu)$exceeds_evpi
}
