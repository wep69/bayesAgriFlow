\name{bayes_prior_summary}
\alias{bayes_prior_summary}
\title{Summarize a prior specification}
\description{
Summarize a prior specification
}
\usage{
bayes_prior_summary(prior = bayes_prior())
}
\arguments{
  \item{prior}{A `bayes_prior`.}
}
\value{
A one-row data frame.
}
\examples{
# Example 1
bayes_prior_summary(bayes_prior())
# Example 2
bayes_prior_summary(bayes_prior("skeptical"))
# Example 3
bayes_prior_summary(bayes_prior("custom", coefficient_scale = 1.5))
}
