\name{print.bayes_design}
\alias{print.bayes_design}
\title{Print a bayes_design object}
\description{
Compact console display for `bayes_design` objects: design type, response family, factor roles, grouping structure, and routed engine.}
\usage{
\method{print}{bayes_design}(x, ...)
}
\arguments{
\item{x}{An object of class `bayes_design`: experimental design specification.}
\item{...}{Additional arguments passed to or from other methods.}
}
\value{
The object `x`, invisibly.
}
\examples{
d1 <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
d1
}
