\name{bayes_diagnose}
\alias{bayes_diagnose}
\title{Diagnose posterior computation}
\description{
For Stan fits, reports R-hat, bulk/tail ESS, MCSE, divergences, tree-depth saturation, and an E-BFMI summary when the energy diagnostic is available. Native conjugate draws are independent Monte Carlo draws and therefore do not require MCMC convergence diagnostics.
}
\usage{
bayes_diagnose(fit, rhat_limit = 1.01, ess_limit = 400)
}
\arguments{
  \item{fit}{A `bayes_fit`.}
  \item{rhat_limit}{Diagnostic warning threshold.}
  \item{ess_limit}{Minimum bulk/tail ESS warning threshold.}
}
\value{
A `bayes_diagnostics` object.
}
\examples{
# Example 1: native CRD diagnostics
f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
               draws = 500)
bayes_diagnose(f)

# Example 2: native RCBD diagnostics
f2 <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
                "cultivar", "block"), draws = 500)
bayes_diagnose(f2)

# Example 3: Stan diagnostics are available after a local brms fit
if (FALSE) bayes_diagnose(fit_from_brms)
}
