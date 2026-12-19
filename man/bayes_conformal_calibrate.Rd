\name{bayes_conformal_calibrate}
\alias{bayes_conformal_calibrate}
\title{Calibrate split conformal predictive intervals}
\description{Compute a finite-sample order statistic from held-out calibration scores.}
\usage{
bayes_conformal_calibrate(draws, observed, level = 0.9, group = NULL,
  scale = c("sd", "constant"), min_scale = 1e-8)
}
\arguments{
\item{draws}{Finite numeric matrix of calibration predictive draws in columns.}
\item{observed}{Finite numeric calibration observations in column order.}
\item{level}{Target coverage probability between zero and one.}
\item{group}{Optional group identifiers for maximum within-group scores.}
\item{scale}{Predictive standard deviation or constant scale.}
\item{min_scale}{Positive lower bound for predictive standard deviations.}
}
\value{A calibration object for \code{bayes_conformal_predict}.}
\details{The model must be trained independently of calibration and test data.
Coverage requires exchangeable units. With groups, the target is simultaneous
coverage of the rows of one new exchangeable group. The threshold can be
infinite for small calibration samples.}
\examples{
# Example 1: split-conformal threshold from held-out scores
set.seed(1)
y <- stats::rnorm(60)
draws <- matrix(stats::rnorm(400 * 60), nrow = 400)
cal <- bayes_conformal_calibrate(draws, y, level = 0.9)
cal$threshold
# Example 2: constant scale instead of posterior-SD scaling
bayes_conformal_calibrate(draws, y, level = 0.9,
                          scale = "constant")$threshold
# Example 3: grouped scores target simultaneous coverage within a group
grp <- rep(1:20, each = 3)
bayes_conformal_calibrate(draws, y, level = 0.9, group = grp)$threshold
}
