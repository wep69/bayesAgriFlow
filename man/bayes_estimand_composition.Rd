\name{bayes_estimand_composition}
\alias{bayes_estimand_composition}
\title{Composition estimands under a Dirichlet-multinomial posterior}
\description{
Conjugate Dirichlet posterior per group (base R), with a
method-of-moments overdispersion estimate. Returns the posterior
mean composition, intervals and P(category is dominant). For a
full beta-binomial / Dirichlet-multinomial regression with
covariates, use brms families `beta_binomial` /
`dirichlet_multinomial` through the explicit backend route; this
estimand layer is the design-based summary.
}
\usage{
bayes_estimand_composition(design, prior_alpha = 1, draws = 4000, seed = 1, prob = 0.95)
}
\arguments{
\item{design}{A `bayes_composition_design`.}
\item{prior_alpha}{Symmetric Dirichlet prior concentration per category.}
\item{draws}{Posterior draws.}
\item{seed}{Seed.}
\item{prob}{Interval probability.}
}
\value{
A `bayes_estimand150` object.
}
\examples{
# Example 1: composition by treatment
d <- bayes_teaching_data("composition")
des <- bayes_design_composition(d, c("grass", "broadleaf", "sedge"),
                                "treatment")
bayes_estimand_composition(des)

# Example 2: stronger prior shrinks towards uniformity
bayes_estimand_composition(des, prior_alpha = 10)

# Example 3: pooled
bayes_estimand_composition(
  bayes_design_composition(d, c("grass", "broadleaf", "sedge")))
}
