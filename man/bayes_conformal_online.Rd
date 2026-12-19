\name{bayes_conformal_online}
\alias{bayes_conformal_online}
\title{Backtest sequential conformal intervals}
\description{Construct intervals from past scores and optionally update the
miscoverage state after each observation.}
\usage{bayes_conformal_online(object, draws, observed, time, window = 100L, gamma = 0.01)}
\arguments{
\item{object}{Ungrouped calibration object with scores in chronological order
from times preceding the backtest.}
\item{draws}{Predictive draws with observations in chronological column order.}
\item{observed}{Finite observed values.}
\item{time}{Strictly increasing finite numeric times.}
\item{window}{Maximum number of past scores.}
\item{gamma}{Adaptation step from zero to one. Zero fixes the target state.}
}
\value{Data frame with bounds, coverage, scores, history size and state updates.}
\details{Predictions must be available before each observation. The function
cannot verify this condition. States at or below zero give infinite bounds,
and states at or above one give an empty interval with reversed infinite bounds.
Rolling calibration does not guarantee coverage at each time under dependence
or distribution shift. The update follows the adaptive conformal principle of
Gibbs and Candes (2021).}
\examples{
# Example 1: sequential intervals with a fixed calibration state
set.seed(1)
cal <- bayes_conformal_calibrate(matrix(stats::rnorm(200 * 60), nrow = 200),
                                 stats::rnorm(60))
n <- 60
d <- matrix(stats::rnorm(200 * n), nrow = 200)
y <- stats::rnorm(n)
out <- bayes_conformal_online(cal, d, y, seq_len(n), window = 50,
                              gamma = 0)
mean(out$covered)
# Example 2: adaptation after a mean shift halfway through
y_shift <- stats::rnorm(n, mean = ifelse(seq_len(n) > 30, 1, 0))
fixed <- bayes_conformal_online(cal, d, y_shift, seq_len(n),
                                window = 50, gamma = 0)
adapt <- bayes_conformal_online(cal, d, y_shift, seq_len(n),
                                window = 50, gamma = 0.02)
c(fixed = mean(fixed$covered), adaptive = mean(adapt$covered))
# Example 3: coverage over time shows where the shift bites
tapply(adapt$covered, rep(c("before", "after"), each = 30), mean)
}
