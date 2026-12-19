\name{bayes_estimand_two_part}
\alias{bayes_estimand_two_part}
\title{Two-part estimands: P(zero), positive mean and marginal mean}
\description{
The decision-relevant quantities of a two-part model are never the
logit coefficients alone. For each profile this returns the
posterior of P(y = 0), the mean given y > 0 and the marginal mean,
computed from posterior predictive draws. Accepts a
`bayes_two_part_fit` (with `newdata` profiles) or a matrix of
predictive draws (draws x profiles).
}
\usage{
bayes_estimand_two_part(x, newdata = NULL, prob = 0.95)
}
\arguments{
\item{x}{A `bayes_two_part_fit` or a numeric matrix of predictive draws.}
\item{newdata}{Profiles for a brms-backed fit.}
\item{prob}{Interval probability.}
}
\value{
A `bayes_estimand150` object with a summary table.
}
\examples{
# Example 1: predictive draws with structural zeros
set.seed(2); yrep <- matrix(rnbinom(4000, 2, mu = 8), ncol = 1)
yrep[sample(length(yrep), 1600)] <- 0
bayes_estimand_two_part(yrep)

# Example 2: two profiles side by side
set.seed(3)
a <- rnbinom(2000, 2, mu = 12); b <- rnbinom(2000, 2, mu = 6)
b[sample(2000, 900)] <- 0
bayes_estimand_two_part(cbind(control = a, treated = b))

# Example 3: no zeros at all (limitation case: P(zero) collapses)
set.seed(4); bayes_estimand_two_part(matrix(rpois(2000, 5) + 1, ncol = 1))
}
