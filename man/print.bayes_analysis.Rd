\name{print.bayes_analysis}
\alias{print.bayes_analysis}
\title{Print a bayes_analysis object}
\description{
Compact console display for `bayes_analysis` objects returned by `bayes_analyze()`: engine, design type, estimation summary, and available components.}
\usage{
\method{print}{bayes_analysis}(x, ...)
}
\arguments{
\item{x}{An object of class `bayes_analysis`: integrated Bayesian workflow result.}
\item{...}{Additional arguments passed to or from other methods.}
}
\value{
The object `x`, invisibly.
}
\examples{
a <- bayes_analyze(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
                draws = 500)
a
}
