\name{print.bayes_fit}
\alias{print.bayes_fit}
\title{Print a bayes_fit object}
\description{
Compact console display for `bayes_fit` objects: engine, design type, posterior dimensions, and pointers to extractor functions.}
\usage{
\method{print}{bayes_fit}(x, ...)
}
\arguments{
\item{x}{An object of class `bayes_fit`: fitted Bayesian model.}
\item{...}{Additional arguments passed to or from other methods.}
}
\value{
The object `x`, invisibly.
}
\examples{
des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
fit <- bayes_fit(des, engine = "native", draws = 500)
fit
}
