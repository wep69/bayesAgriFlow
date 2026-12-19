\name{bayes_cv}
\alias{bayes_cv}
\title{Evaluate held-out predictive draws}
\description{Evaluate predictive draws using RMSE, MAE, central interval coverage,
interval width and the empirical continuous ranked probability score.}
\usage{bayes_cv(data, response, folds, predict, level = 0.95, seed = 42L)}
\arguments{
\item{data}{Data frame with a finite numeric response.}
\item{response}{Response column name.}
\item{folds}{List of train and test row indices.}
\item{predict}{Function taking training data and test predictors with response removed.
Return a numeric matrix with draws in rows and test observations in columns.}
\item{level}{Central predictive interval probability.}
\item{seed}{Starting seed, incremented by fold.}
}
\details{Fit and preprocess on training data only. Generate new group effects
for unseen groups. Failed folds are recorded and excluded from pooled scores.
Overlapping test sets count repeatedly. Marginal scores do not assess joint dependence.}
\value{List with observation scores, fold summaries and pooled scores.}
\examples{
# Example 1: grouped CV with a trivial mean predictor
set.seed(1)
d <- data.frame(y = stats::rnorm(12), block = rep(1:4, each = 3))
folds <- bayes_cv_folds(d, group = "block")
bayes_cv(d, "y", folds, function(train, test) {
  matrix(stats::rnorm(200 * nrow(test), mean(train$y), stats::sd(train$y)),
         ncol = nrow(test))
})$pooled
# Example 2: the same protocol, forward in time
d$day <- rep(1:3, 4)
bayes_cv(d, "y", bayes_cv_folds(d, time = "day"),
         function(train, test) {
           matrix(stats::rnorm(200 * nrow(test), mean(train$y)),
                  ncol = nrow(test))
         })$pooled
# Example 3: per-observation scores identify the hard folds
out <- bayes_cv(d, "y", folds, function(train, test) {
  matrix(stats::rnorm(200 * nrow(test), mean(train$y)), ncol = nrow(test))
})
head(out$observations)
}
