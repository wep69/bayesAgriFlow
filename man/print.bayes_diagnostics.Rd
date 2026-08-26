\name{print.bayes_diagnostics}
\alias{print.bayes_diagnostics}
\title{Print a bayes_diagnostics object}
\description{
Compact console display for `bayes_diagnostics` objects: convergence and sampler-health summaries for Stan-backed fits.}
\usage{
\method{print}{bayes_diagnostics}(x, ...)
}
\arguments{
\item{x}{An object of class `bayes_diagnostics`: MCMC diagnostic summary.}
\item{...}{Additional arguments passed to or from other methods.}
}
\value{
The object `x`, invisibly.
}
\examples{
des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
fit <- bayes_fit(des, engine = "native", draws = 1000)
dg <- bayes_diagnose(fit)
dg
}
