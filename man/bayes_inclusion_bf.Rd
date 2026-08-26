\name{bayes_inclusion_bf}
\alias{bayes_inclusion_bf}
\title{Approximate inclusion Bayes factors from the BayesFactor model space}
\description{
The calculation assumes equal prior probability over the enumerated models returned by `BayesFactor`. It is provided as a transparent teaching summary, not as a substitute for a pre-registered scientifically restricted model set.
}
\usage{
bayes_inclusion_bf(fit)
}
\arguments{
  \item{fit}{A compatible Gaussian ANOVA-like `bayes_fit`.}
}
\value{
A data frame with prior inclusion odds, posterior inclusion odds, and inclusion BF.
}
\examples{
# Example 1: CRD inclusion evidence
if (requireNamespace("BayesFactor", quietly = TRUE)) {
  f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
                 engine = "bayesfactor")
  bayes_inclusion_bf(f)
}

# Example 2: RCBD inclusion evidence
if (requireNamespace("BayesFactor", quietly = TRUE)) {
  f2 <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
                  "cultivar", "block"), engine = "bayesfactor")
  bayes_inclusion_bf(f2)
}

# Example 3: factorial main effects and interactions
if (requireNamespace("BayesFactor", quietly = TRUE)) {
  f3 <- bayes_fit(bayes_factorial(bayes_teaching_data("factorial"), "yield",
                  c("cultivar", "fertilizer"), "block"), engine = "bayesfactor")
  bayes_inclusion_bf(f3)
}
}
