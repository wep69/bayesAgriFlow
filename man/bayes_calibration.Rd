\name{bayes_calibration}
\alias{bayes_calibration}
\title{Summarize predictive calibration on held-out observations}
\description{Compute empirical coverage, interval widths, CRPS and randomized ranks.}
\usage{
bayes_calibration(draws, observed, levels = c(0.5, 0.8, 0.95),
                  seed = 42L, bins = 10L)
}
\arguments{
\item{draws}{Finite numeric matrix with draws in rows and observations in columns.}
\item{observed}{Finite numeric vector in column order.}
\item{levels}{Distinct central interval probabilities between zero and one.}
\item{seed}{Nonnegative integer seed for randomized ranks.}
\item{bins}{Number of equal-width histogram bins.}
}
\value{List containing observation diagnostics, interval summaries and histogram counts.}
\details{Randomized ranks account for ties and finite ensemble size. Uniformity
requires exchangeability of observations and draws. Dependence between
observations or posterior draws affects interpretation.}
\examples{
# Example 1: well-calibrated simulated forecasts
set.seed(1)
y <- stats::rnorm(40)
draws <- matrix(stats::rnorm(400 * 40), nrow = 400)
bayes_calibration(draws, y)$intervals
# Example 2: overconfident forecasts under-cover
narrow <- matrix(stats::rnorm(400 * 40, sd = 0.4), nrow = 400)
bayes_calibration(narrow, y)$intervals
# Example 3: randomized ranks expose the same failure as a histogram
bayes_calibration(narrow, y)$histogram
}
