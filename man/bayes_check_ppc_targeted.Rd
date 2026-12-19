\name{bayes_check_ppc_targeted}
\alias{bayes_check_ppc_targeted}
\title{Targeted posterior predictive check}
\description{
Checks statistics tied to the estimand (zero proportion, quantiles,
maximum, block means) rather than a generic discrepancy. Returns
Bayesian predictive p-values per statistic; values near 0 or 1 flag
misfit in that specific aspect.
}
\usage{
bayes_check_ppc_targeted(y,
    yrep,
    stats = c("zero_prop",
    "mean",
    "sd",
    "q10",
    "q90",
    "max"),
    group = NULL)
}
\arguments{
\item{y}{Observed response vector.}
\item{yrep}{Matrix of replicated responses (draws x observations).}
\item{stats}{Statistics to check.}
\item{group}{Optional grouping vector for group-mean checks.}
}
\value{
A `bayes_estimand150` object.
}
\examples{
# Example 1: zero proportion check catches a missing hurdle part
set.seed(1); y <- rpois(80, 3); y[sample(80, 30)] <- 0
yrep <- matrix(rpois(2000 * 80, 2), nrow = 2000)
bayes_check_ppc_targeted(y, yrep, stats = "zero_prop")

# Example 2: well-specified replicates pass
set.seed(2); y2 <- rnorm(60, 7, 1)
bayes_check_ppc_targeted(y2, matrix(rnorm(2000 * 60, 7, 1), nrow = 2000))

# Example 3: group means
set.seed(3); g <- rep(c("A", "B"), each = 30)
y3 <- rnorm(60, ifelse(g == "A", 6, 8), 1)
bayes_check_ppc_targeted(y3, matrix(rnorm(2000 * 60, 7, 1), nrow = 2000),
                         stats = "group_means", group = g)
}
