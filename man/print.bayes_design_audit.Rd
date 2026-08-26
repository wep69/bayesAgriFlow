\name{print.bayes_design_audit}
\alias{print.bayes_design_audit}
\title{Print a bayes_design_audit object}
\description{
Compact console display for `bayes_design_audit` objects: audit status and any detected randomization or structural issues.}
\usage{
\method{print}{bayes_design_audit}(x, ...)
}
\arguments{
\item{x}{An object of class `bayes_design_audit`: design audit report.}
\item{...}{Additional arguments passed to or from other methods.}
}
\value{
The object `x`, invisibly.
}
\examples{
d2 <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
audit <- bayes_design_audit(d2)
audit
}
