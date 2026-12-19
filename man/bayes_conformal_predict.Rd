\name{bayes_conformal_predict}
\alias{bayes_conformal_predict}
\title{Predict split conformal intervals}
\description{Apply a calibrated threshold to new predictive draws.}
\usage{bayes_conformal_predict(object, draws)}
\arguments{
\item{object}{Object from \code{bayes_conformal_calibrate}.}
\item{draws}{Finite numeric matrix of predictive draws for new observations.}
}
\value{Data frame with center, scale, lower and upper bounds.}
\details{Use the same fitted model and preprocessing for calibration and test.
Bounds may be infinite when calibration is too small.}
\examples{
# Example 1: conformal intervals for new predictive draws
set.seed(1)
y <- stats::rnorm(60)
draws <- matrix(stats::rnorm(400 * 60), nrow = 400)
cal <- bayes_conformal_calibrate(draws, y, level = 0.9)
head(bayes_conformal_predict(cal, draws[, 1:5]))
# Example 2: empirical coverage on fresh exchangeable data
y_new <- stats::rnorm(200)
new_draws <- matrix(stats::rnorm(400 * 200), nrow = 400)
iv <- bayes_conformal_predict(cal, new_draws)
mean(y_new >= iv$lower & y_new <= iv$upper)
# Example 3: interval width adapts to the predictive scale
summary(iv$upper - iv$lower)
}
