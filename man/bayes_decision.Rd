\name{bayes_decision}
\alias{bayes_decision}
\title{Choose a Bayes action from posterior utility draws}
\description{
Compute expected utility, probability that each action is optimal, expected regret, and the action maximizing posterior expected utility.
}
\usage{
bayes_decision(utility, actions = NULL)
}
\arguments{
  \item{utility}{A \code{bayes_utility} object or numeric draws-by-actions utility matrix.}
  \item{actions}{Optional labels when utility is a plain matrix.}
}
\value{
A \code{bayes_decision} object with an ordered decision table and draw-level regret quantities.
}
\examples{
# Example 1
u <- cbind(A=rnorm(1000,100,15),B=rnorm(1000,110,30)); bayes_decision(u)
# Example 2
y <- cbind(Control=rnorm(1000,5,.4), N100=rnorm(1000,6,.5))
bayes_decision(bayes_utility(y, 1200, c(0, 500)))
# Example 3
bayes_decision(u)$recommended_action
}
