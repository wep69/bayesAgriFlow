\name{print.bayes_prior}
\alias{print.bayes_prior}
\title{Print a bayes_prior object}
\description{
Compact console display for `bayes_prior` objects: prior family, scale policy, and target parameters.}
\usage{
\method{print}{bayes_prior}(x, ...)
}
\arguments{
\item{x}{An object of class `bayes_prior`: prior specification.}
\item{...}{Additional arguments passed to or from other methods.}
}
\value{
The object `x`, invisibly.
}
\examples{
pr <- bayes_prior("regularizing")
pr
}
