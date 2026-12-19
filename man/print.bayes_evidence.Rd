\name{print.bayes_evidence}
\alias{print.bayes_evidence}
\title{Print a bayes_evidence object}
\description{
Compact console display for `bayes_evidence` objects: posterior evidence quantities for treatment comparisons.}
\usage{
\method{print}{bayes_evidence}(x, ...)
}
\arguments{
\item{x}{An object of class `bayes_evidence`: Bayesian evidence summary.}
\item{...}{Additional arguments passed to or from other methods.}
}
\value{
The object `x`, invisibly.
}
\examples{
if (requireNamespace("BayesFactor", quietly = TRUE)) {
  des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
  fit <- bayes_fit(des, engine = "native", draws = 1000)
  ev <- bayes_evidence(fit)
  ev
}
}
