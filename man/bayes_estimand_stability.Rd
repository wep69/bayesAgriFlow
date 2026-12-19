\name{bayes_estimand_stability}
\alias{bayes_estimand_stability}
\title{Stability estimands: B-WAAS, B-WAASY and SM}
\description{
Posterior versions of the WAAS family (Nascimento et al., 2025):
B-WAAS is the variance-weighted absolute AMMI score (lower = more
stable), SM is the root-mean-square interaction, and B-WAASY
combines standardised yield and stability with declared weights.
}
\usage{
bayes_estimand_stability(fit, axes = 2, weight_yield = 50, prob = 0.95)
}
\arguments{
\item{fit}{A `bayes_ammi_fit`.}
\item{axes}{Number of AMMI axes retained.}
\item{weight_yield}{Weight of yield in B-WAASY (0-100 scale split).}
\item{prob}{Interval probability.}
}
\value{
A `bayes_estimand150` object, one row per genotype/index.
}
\examples{
# Example 1: stability table
d <- bayes_teaching_data("met")
fit <- bayes_fit_ammi(bayes_design_met(d, "genotype", "environment",
                                       "yield"), draws = 1000)
bayes_estimand_stability(fit)

# Example 2: yield-heavy B-WAASY
bayes_estimand_stability(fit, weight_yield = 80)

# Example 3: one axis only (limitation case: underfits interaction)
bayes_estimand_stability(fit, axes = 1)
}
