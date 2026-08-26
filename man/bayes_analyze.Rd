\name{bayes_analyze}
\alias{bayes_analyze}
\title{Run the integrated Bayesian workflow}
\description{
Run the integrated Bayesian workflow
}
\usage{
bayes_analyze(design, engine = "auto", prior = bayes_prior(),
                          compute = NULL, contrast_factor = NULL,
                          rope = NULL, meaningful = NULL, ...)
}
\arguments{
  \item{design}{A `bayes_design`.}
  \item{engine}{Engine passed to `bayes_fit`.}
  \item{prior}{Prior specification.}
  \item{compute}{Computation specification.}
  \item{contrast_factor}{Optional factor for immediate posterior contrasts.}
  \item{rope}{Optional ROPE in scientific contrast units.}
  \item{meaningful}{Optional meaningful-effect threshold.}
  \item{...}{Passed to `bayes_fit`.}
}
\value{
A `bayes_analysis`.
}
\examples{
# Example 1: CRD end-to-end
a1 <- bayes_analyze(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
                    contrast_factor = "treatment", rope = c(-0.2, 0.2), draws = 500)
a1

# Example 2: quantitative model
a2 <- bayes_analyze(bayes_polynomial(bayes_teaching_data("dose"), "yield", "nitrogen", 2),
                    draws = 500)
a2$summary

# Example 3: mixed-model workflow after local brms fitting
if (FALSE) {
  des3 <- bayes_mixed(bayes_teaching_data("mixed"), "yield", ~ nitrogen,
                      group = "block", random_slopes = list(block = "nitrogen"))
  a3 <- bayes_analyze(des3, engine = "brms")
}
}
