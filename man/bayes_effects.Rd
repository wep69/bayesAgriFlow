\name{bayes_effects}
\alias{bayes_effects}
\title{Summarize posterior effect indices}
\description{
Reports direction probability and a simple response-SD standardized effect for location coefficients. The standardized quantity is descriptive and does not replace a scientifically defined meaningful threshold.
}
\usage{
bayes_effects(fit, level = 0.95)
}
\arguments{
  \item{fit}{A `bayes_fit` with posterior draws.}
  \item{level}{Credible interval mass.}
}
\value{
A data frame.
}
\examples{
# Example 1: CRD effect indices
f1 <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
                draws = 500)
bayes_effects(f1)

# Example 2: RCBD effect indices
f2 <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
                "cultivar", "block"), draws = 500)
head(bayes_effects(f2))

# Example 3: 90 percent intervals
bayes_effects(f1, level = 0.90)
}
