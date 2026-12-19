\name{bayes_cv_folds}
\alias{bayes_cv_folds}
\title{Create grouped or forward validation folds}
\description{Create row indices for leave-one-group-out or forward validation.}
\usage{bayes_cv_folds(data, group = NULL, time = NULL, min_train = 2L, gap = 0)}
\arguments{
\item{data}{Data frame.}
\item{group}{Column identifying a held-out unit or region.}
\item{time}{Numeric time column. Supply exactly one of group and time.}
\item{min_train}{Minimum number of distinct earlier times.}
\item{gap}{Nonnegative time gap. Training times must be strictly less than test time minus gap.}
}
\value{List of folds containing integer train and test indices.}
\examples{
# Example 1: leave-one-block-out folds respect the experimental unit
d <- data.frame(block = rep(1:4, each = 3), day = rep(1:3, 4),
                y = seq_len(12))
bayes_cv_folds(d, group = "block")
# Example 2: forward-in-time folds for repeated visits
bayes_cv_folds(d, time = "day")
# Example 3: a gap between train and test guards against leakage
long <- data.frame(day = rep(1:6, each = 4), y = seq_len(24))
bayes_cv_folds(long, time = "day", gap = 1)
}
