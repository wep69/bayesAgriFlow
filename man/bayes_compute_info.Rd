\name{bayes_compute_info}
\alias{bayes_compute_info}
\title{Inspect computation and optional backend availability}
\description{
Inspect computation and optional backend availability
}
\usage{
bayes_compute_info(compute = NULL)
}
\arguments{
  \item{compute}{Optional `bayes_compute` object.}
}
\value{
A named list.
}
\examples{
# Example 1
bayes_compute_info()
# Example 2
bayes_compute_info(bayes_compute(n_cpus = 2, chains = 2))
# Example 3
bayes_compute_info(bayes_compute(backend = "rstan", n_cpus = 2, chains = 2))
}
