\name{bayes_cv_compare}
\alias{bayes_cv_compare}
\title{Compare paired predictive scores by hierarchical resampling}
\description{Resample regions and nested units from paired out-of-fold CRPS scores.}
\usage{
bayes_cv_compare(a, b, data, region, unit, replicates = 1000L,
                 seed = 42L, level = 0.95)
}
\arguments{
\item{a,b}{Results from bayes_cv on identical successful folds and rows.}
\item{data}{Original data in the same row order.}
\item{region}{Outer resampling column.}
\item{unit}{Unit identifier nested within region.}
\item{replicates}{Number of bootstrap replicates.}
\item{seed}{Random seed.}
\item{level}{Percentile interval probability.}
}
\value{List with mean difference, percentile interval, bootstrap draws and unit counts.}
\details{Positive differences favor b. All rows of a selected unit remain
together. Scores are weighted by observations. Intervals condition on the
fitted models and omit uncertainty from refitting. Few regions limit precision.}
\examples{
# Example 1: paired CRPS difference between two CV runs
d <- data.frame(region = c("a", "b"), unit = c("u", "v"))
a <- list(observations = data.frame(fold = 1:2, row = 1:2,
                                    observed = 1:2, crps = c(0.4, 0.5)))
b <- a
b$observations$crps <- c(0.3, 0.4)
bayes_cv_compare(a, b, d, "region", "unit", replicates = 200,
                 seed = 1)$difference
# Example 2: identical runs give a zero difference
bayes_cv_compare(a, a, d, "region", "unit", replicates = 200,
                 seed = 1)$difference
# Example 3: the sign convention favours the second model when negative
bayes_cv_compare(b, a, d, "region", "unit", replicates = 200,
                 seed = 1)$difference
}
