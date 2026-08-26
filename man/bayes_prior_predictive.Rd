\name{bayes_prior_predictive}
\alias{bayes_prior_predictive}
\title{Generate prior predictive simulations}
\description{
Prior predictive simulation is a model check, not an inferential result. The native implementation uses the design matrix and response scale so users can detect scientifically implausible prior predictions before fitting.
}
\usage{
bayes_prior_predictive(design, prior = bayes_prior(), draws = 200,
                                   seed = 20260824)
}
\arguments{
  \item{design}{A `bayes_design`.}
  \item{prior}{A `bayes_prior`.}
  \item{draws}{Number of prior predictive draws.}
  \item{seed}{Random seed.}
}
\value{
A list with simulated summaries and optional draw matrix.
}
\examples{
# Example 1: CRD prior predictive check
d <- bayes_teaching_data("crd")
des <- bayes_crd(d, "yield", "treatment")
pp <- bayes_prior_predictive(des, bayes_prior(), draws = 50)
pp$summary

# Example 2: skeptical prior
bayes_prior_predictive(des, bayes_prior("skeptical"), draws = 30)$summary

# Example 3: RCBD prior predictive check
d2 <- bayes_teaching_data("rcbd")
des2 <- bayes_rcbd(d2, "yield", "cultivar", "block")
bayes_prior_predictive(des2, bayes_prior(), draws = 30)$summary
}
