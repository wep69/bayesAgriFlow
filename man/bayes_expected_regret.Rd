\name{bayes_expected_regret}
\alias{bayes_expected_regret}
\title{Compute expected regret for each action}
\description{
Calculate posterior expected opportunity loss for each action under the same utility matrix used for a Bayesian decision.
}
\usage{
bayes_expected_regret(object)
}
\arguments{
  \item{object}{A \code{bayes_decision}, \code{bayes_utility}, or utility matrix.}
}
\value{
A data frame ordered from smallest to largest expected regret.
}
\examples{
# Example 1
u <- cbind(A=rnorm(1000,10,2),B=rnorm(1000,11,4)); bayes_expected_regret(bayes_decision(u))
# Example 2
bayes_expected_regret(u)
# Example 3
head(bayes_expected_regret(u),1)
}
