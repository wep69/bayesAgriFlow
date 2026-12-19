\name{bayes_contrasts}
\alias{bayes_contrasts}
\title{Pairwise posterior treatment contrasts}
\description{
Contrasts are computed from posterior draws of standardized population-level treatment means. In version 0.3.0 the population is the observed covariate distribution. For multilevel `brms` fits,
    grouping effects are omitted from the marginal mean (`re_formula = NA`).
}
\usage{
bayes_contrasts(fit, factor, rope = NULL, meaningful = NULL,
                            level = 0.95, population = "observed",
                            keep_draws = FALSE)
}
\arguments{
  \item{fit}{A `bayes_fit`.}
  \item{factor}{Factor whose levels are compared.}
  \item{rope}{Optional numeric length-two ROPE in contrast units.}
  \item{meaningful}{Optional non-negative absolute meaningful-effect threshold.}
  \item{level}{Credible interval mass.}
  \item{population}{Currently `"observed"`; `"balanced"` and `"reference"` are reserved and produce an explicit error in version 0.3.0.}
  \item{keep_draws}{Store contrast draws as an attribute.}
}
\value{
A data frame of pairwise posterior contrasts.
}
\examples{
# Example 1: CRD treatment contrasts
f1 <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
                draws = 800)
bayes_contrasts(f1, "treatment")

# Example 2: contrasts with a ROPE
bayes_contrasts(f1, "treatment", rope = c(-0.20, 0.20))

# Example 3: meaningful-effect probability in an RCBD
f2 <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
                "cultivar", "block"), draws = 800)
bayes_contrasts(f2, "cultivar", meaningful = 0.30)
}
