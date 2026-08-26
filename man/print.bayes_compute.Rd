\name{print.bayes_compute}
\alias{print.bayes_compute}
\title{Print a bayes_compute object}
\description{
Compact console display for `bayes_compute` objects: backend, CPU budget, chain parallelism, threading, and reproducibility mode.}
\usage{
\method{print}{bayes_compute}(x, ...)
}
\arguments{
\item{x}{An object of class `bayes_compute`: computation configuration.}
\item{...}{Additional arguments passed to or from other methods.}
}
\value{
The object `x`, invisibly.
}
\examples{
bayes_compute(n_cpus = 4, chains = 4)
}
