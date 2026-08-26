\name{bayes_summary}
\alias{bayes_summary}
\title{Summarize a fitted Bayesian model}
\description{
Summarize a fitted Bayesian model
}
\usage{
bayes_summary(fit, level = 0.95)
}
\arguments{
  \item{fit}{A `bayes_fit`.}
  \item{level}{Credible interval mass.}
}
\value{
A data frame. For `BayesFactor` fits, returns a model-evidence table.
}
\examples{
# Example 1: CRD coefficients
f1 <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
                draws = 500)
bayes_summary(f1)

# Example 2: RCBD coefficients
f2 <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
                "cultivar", "block"), draws = 500)
head(bayes_summary(f2))

# Example 3: custom credible mass
bayes_summary(f1, level = 0.90)
}
