\name{bayes_prior_pool}
\alias{bayes_prior_pool}
\title{Linear pooling of elicited priors}

\description{
Linear pooling of elicited priors.
}
\usage{
bayes_prior_pool(priors, weights = NULL, draws = 20000, seed = 1)
}
\arguments{
\item{priors}{List of `bayes_prior_elicited` objects of one family, or a list of parameter vectors.}
\item{weights}{Pooling weights (normalised internally).}
\item{draws}{Monte Carlo draws from the pooled mixture.}
\item{seed}{Seed.}
}
\value{
A `bayes_estimand150` object with pooled quantiles.
}
\examples{
# Example 1: pool two experts on a yield effect
a <- bayes_prior_elicit(c("0.25" = 0.2, "0.75" = 0.8), "normal")
b <- bayes_prior_elicit(c("0.25" = 0.0, "0.75" = 0.5), "normal")
bayes_prior_pool(list(a, b))

# Example 2: unequal weights
bayes_prior_pool(list(a, b), weights = c(3, 1))

# Example 3: disagreement widens the pooled prior (limitation case)
c2 <- bayes_prior_elicit(c("0.25" = 1.5, "0.75" = 2.0), "normal")
bayes_prior_pool(list(a, c2))
}
