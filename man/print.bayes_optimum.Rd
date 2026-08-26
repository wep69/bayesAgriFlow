\name{print.bayes_optimum}
\alias{print.bayes_optimum}
\title{Print a bayes_optimum object}
\description{
Compact console display for `bayes_optimum` objects: biological optimum estimate with credible interval and domain guardrails.}
\usage{
\method{print}{bayes_optimum}(x, ...)
}
\arguments{
\item{x}{An object of class `bayes_optimum`: posterior optimum.}
\item{...}{Additional arguments passed to or from other methods.}
}
\value{
The object `x`, invisibly.
}
\examples{
dp <- bayes_polynomial(bayes_teaching_data("dose"), "yield", "nitrogen", degree = 2)
fp <- bayes_fit(dp, engine = "native", draws = 2000)
op <- bayes_optimum(fp, domain = range(dp$data$nitrogen))
op
}
