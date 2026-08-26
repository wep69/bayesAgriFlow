\name{bayes_fit}
\alias{bayes_fit}
\title{Fit a Bayesian experimental model}
\description{
Fit a Bayesian experimental model
}
\usage{
bayes_fit(design, engine = c("auto", "native", "bayesfactor", "brms",
          "pymc"), prior = bayes_prior(), compute = NULL,
          draws = 4000, seed = 20260824, sample_prior = FALSE, ...)
}
\arguments{
  \item{design}{A `bayes_design`.}
  \item{engine}{`"auto"`, `"native"`, `"bayesfactor"`, `"brms"`, or `"pymc"`.}
  \item{prior}{A `bayes_prior`.}
  \item{compute}{A `bayes_compute` object for Stan-based fits; `NULL` uses package defaults.}
  \item{draws}{Posterior draws for the native engine.}
  \item{seed}{Random seed for the native engine.}
  \item{sample_prior}{Prior-sampling mode passed to the brms path.}
  \item{...}{Additional arguments passed to `brms::brm()` when applicable.}
}
\value{
A `bayes_fit`.
}
\examples{
# Example 1: CRD with the native teaching engine
des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
fit <- bayes_fit(des, engine = "native", draws = 500)
bayes_summary(fit)

# Example 2: mixed model is routed to brms
des2 <- bayes_mixed(bayes_teaching_data("mixed"), "yield", ~ nitrogen,
                    group = "block", random_slopes = list(block = "nitrogen"))
bayes_plan(des2)

# Example 3: negative-binomial GLMM plan
des3 <- bayes_glmm(bayes_teaching_data("glmm_count"), "insects",
                   ~ treatment, "block", family = "negbinomial")
bayes_plan(des3)
}
