\name{bayes_prior_sensitivity}
\alias{bayes_prior_sensitivity}
\title{Assess prior-scale sensitivity for the native engine}
\description{
Assess prior-scale sensitivity for the native engine
}
\usage{
bayes_prior_sensitivity(design, coefficient_scales = c(1, 2.5, 5),
                                    draws = 1000, seed = 20260824)
}
\arguments{
  \item{design}{A `bayes_design` supported by the native engine.}
  \item{coefficient_scales}{Numeric vector of prior scales.}
  \item{draws}{Posterior draws per fit.}
  \item{seed}{Random seed.}
}
\value{
A data frame of posterior coefficient summaries across prior scales.
}
\examples{
# Example 1: treatment experiment
des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
bayes_prior_sensitivity(des, c(1, 2.5, 5), draws = 300)

# Example 2: blocked experiment
des2 <- bayes_rcbd(bayes_teaching_data("rcbd"), "yield", "cultivar", "block")
head(bayes_prior_sensitivity(des2, c(1, 2.5), draws = 200))

# Example 3: factorial experiment
des3 <- bayes_factorial(bayes_teaching_data("factorial"), "yield",
                        c("cultivar", "fertilizer"), "block")
head(bayes_prior_sensitivity(des3, c(1, 3), draws = 200))
}
