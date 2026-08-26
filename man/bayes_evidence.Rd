\name{bayes_evidence}
\alias{bayes_evidence}
\title{Compute Bayes-factor evidence for supported fixed-design experiments}
\description{
Bayes factors quantify relative model evidence under the priors of the evidence model. They are not effect sizes and are not posterior model probabilities. When called on a native posterior fit, the evidence model is fitted separately with `BayesFactor`, and the object records that its priors are not the same as the native estimation priors.
}
\usage{
bayes_evidence(fit, prior_odds = 1)
}
\arguments{
  \item{fit}{A `bayes_fit`.}
  \item{prior_odds}{Prior odds for each reported model relative to the denominator model. Default 1.}
}
\value{
A `bayes_evidence` object.
}
\examples{
# Example 1: evidence after a native CRD fit
if (requireNamespace("BayesFactor", quietly = TRUE)) {
  f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
                 engine = "native", draws = 300)
  bayes_evidence(f)
}

# Example 2: direct BayesFactor engine
if (requireNamespace("BayesFactor", quietly = TRUE)) {
  f2 <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
                  "cultivar", "block"), engine = "bayesfactor")
  bayes_evidence(f2)
}

# Example 3: non-unit prior odds are kept separate from the BF
if (requireNamespace("BayesFactor", quietly = TRUE)) {
  f3 <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
                  engine = "bayesfactor")
  bayes_evidence(f3, prior_odds = 0.5)
}
}
