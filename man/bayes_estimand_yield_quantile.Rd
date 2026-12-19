\name{bayes_estimand_yield_quantile}
\alias{bayes_estimand_yield_quantile}
\title{Yield-risk quantile estimands from predictive draws}
\description{
Quantiles and shortfall probabilities derived from the posterior
predictive distribution of a validated distributional model. This
deliberately avoids fitting an asymmetric-Laplace quantile model,
whose naive credible intervals can have poor coverage (Ji, 2024).
}
\usage{
bayes_estimand_yield_quantile(draws, tau = c(.1, .25, .5, .75, .9), threshold = NULL)
}
\arguments{
\item{draws}{Numeric vector or matrix (draws x profiles) of posterior predictive yield.}
\item{tau}{Quantile levels.}
\item{threshold}{Optional shortfall threshold in yield units.}
}
\value{
A `bayes_estimand150` object.
}
\examples{
# Example 1: risk quantiles for one profile
set.seed(5); y <- rnorm(4000, 7, 1.2)
bayes_estimand_yield_quantile(y, threshold = 5)

# Example 2: two cultivars, same mean, different risk
set.seed(6)
bayes_estimand_yield_quantile(
  cbind(stable = rnorm(4000, 7, .6), risky = rnorm(4000, 7, 1.8)),
  threshold = 5)

# Example 3: lower tail only
bayes_estimand_yield_quantile(y, tau = c(.05, .1))
}
