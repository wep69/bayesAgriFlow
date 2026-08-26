\name{print.bayes_bootstrap}
\alias{print.bayes_bootstrap}
\title{Print a Bayesian-bootstrap summary}
\description{Print the posterior functional, number of draws, and group summaries.}
\usage{\method{print}{bayes_bootstrap}(x, ...)}
\arguments{\item{x}{A \code{bayes_bootstrap} object.}\item{...}{Unused additional arguments.}}
\value{The input object, invisibly.}
\examples{
# Example 1
bb <- bayes_bootstrap(bayes_teaching_data("crd"), "yield", draws = 200)
print(bb)
# Example 2
bb2 <- bayes_bootstrap(bayes_teaching_data("crd"), "yield", "treatment", draws = 200)
print(bb2)
# Example 3
invisible(print(bb2))
}
