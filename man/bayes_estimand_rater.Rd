\name{bayes_estimand_rater}
\alias{bayes_estimand_rater}
\title{Rater severity estimands}

\description{
Rater severity estimands.
}
\usage{
bayes_estimand_rater(fit, prob = 0.95)
}
\arguments{
\item{fit}{A `bayes_rater_fit`.}
\item{prob}{Interval probability.}
}
\value{
A `bayes_estimand150` object; positive values mean the rater scores more severely than average.
}
\examples{
# Example 1: which rater is harshest?
d <- bayes_teaching_data("scoring")
fit <- bayes_fit_rater(bayes_design_scoring(d, "score", "treatment",
                                            "rater"), draws = 2000)
bayes_estimand_rater(fit)

# Example 2: 90% intervals
bayes_estimand_rater(fit, prob = 0.9)

# Example 3: raw means by rater for contrast
aggregate(score ~ rater, d, mean)
}
