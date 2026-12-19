\name{bayes_calibration_strata}
\alias{bayes_calibration_strata}
\title{Audit predictive calibration by stratum}
\description{Summarize coverage, width and CRPS with cluster bootstrap intervals.}
\usage{bayes_calibration_strata(draws, observed, strata, cluster = NULL,
  levels = c(0.5, 0.8, 0.95), bootstrap = 1000L, confidence = 0.95, seed = 42L)}
\arguments{
\item{draws}{Predictive draws in rows, observations in columns.}
\item{observed}{Finite observations in column order.}
\item{strata}{Stratum identifiers.}
\item{cluster}{Independent cluster identifiers, or NULL to resample rows.}
\item{levels}{Distinct central interval probabilities.}
\item{bootstrap}{Number of bootstrap replicates.}
\item{confidence}{Percentile interval probability.}
\item{seed}{Nonnegative integer seed.}
}
\value{List with a summary data frame and an array of bootstrap coverages.}
\details{Clusters may span strata and are resampled globally. Coverage is
weighted by observations within each stratum. Intervals are pointwise,
conditional on supplied forecasts, and omit model refitting uncertainty.
Strata with fewer than two clusters have no interval. Empty bootstrap strata
are omitted and the valid replicate count is reported.}
\examples{
# Example 1: coverage by treatment with site-cluster bootstrap
set.seed(1)
site <- rep(1:12, each = 4)
treatment <- rep(c("A", "B"), length.out = length(site))
y <- stats::rnorm(12)[site] + stats::rnorm(length(site))
draws <- matrix(stats::rnorm(200 * length(site), sd = sqrt(2)), nrow = 200)
a <- bayes_calibration_strata(draws, y, treatment, cluster = site,
                              levels = c(0.8, 0.95), bootstrap = 200,
                              seed = 1)
a$summary
# Example 2: without clusters, rows are treated as independent
bayes_calibration_strata(draws, y, treatment, levels = 0.95,
                         bootstrap = 200, seed = 1)$summary
# Example 3: overconfident forecasts fail in both strata
narrow <- matrix(stats::rnorm(200 * length(site), sd = 0.5), nrow = 200)
bayes_calibration_strata(narrow, y, treatment, cluster = site,
                         levels = 0.95, bootstrap = 200, seed = 1)$summary
}
