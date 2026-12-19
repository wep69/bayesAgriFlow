\name{bayes_bootstrap}
\alias{bayes_bootstrap}
\title{Bayesian bootstrap for means or medians}
\description{Draw Rubin Bayesian-bootstrap posterior weights and summarize overall or group-specific means or medians.}
\usage{
bayes_bootstrap(data, response, group = NULL,
                statistic = c("mean", "median"), draws = 4000L,
                seed = 20260824, level = 0.95)
}
\arguments{
\item{data}{A data frame.}
\item{response}{Response column name.}
\item{group}{Optional grouping factor.}
\item{statistic}{Posterior functional, mean or median.}
\item{draws}{Number of posterior weight draws.}
\item{seed}{Random seed.}
\item{level}{Credible interval mass.}
}
\value{An object or summary described in the function documentation.}
\details{
This interface is part of bayesAgriFlow 1.0.0. Optional brms, Stan, and Python
backends are never installed or invoked silently. Scientific interpretation
should be based on posterior uncertainty, model diagnostics, and the stated
estimand rather than on a single index.
}
\examples{
# Example 1
bayes_bootstrap(bayes_teaching_data("crd"), "yield", draws = 500)

# Example 2
bb <- bayes_bootstrap(bayes_teaching_data("crd"), "yield", "treatment", draws = 500)
bb$summary

# Example 3
bayes_bootstrap(bayes_teaching_data("crd"),
    "yield",
    "treatment",
    statistic = "median",
    draws = 500)
}
