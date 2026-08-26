\name{bayes_compute}
\alias{bayes_compute}
\title{Configure Bayesian computation}
\description{
Separates CPU budget, chain parallelism, and optional within-chain threading. `parallel_chains * threads_per_chain` cannot exceed `n_cpus`.
}
\usage{
bayes_compute(backend = c("cmdstanr", "rstan", "pymc"),
                          n_cpus = "auto", chains = 4,
                          parallel_chains = NULL, threads_per_chain = 1,
                          iter_warmup = 1000, iter_sampling = 1000,
                          seed = 20260824, adapt_delta = 0.95,
                          max_treedepth = 12,
                          reproducibility = c("standard", "strict"))
}
\arguments{
  \item{backend}{`"cmdstanr"`, `"rstan"`, or `"pymc"`.}
  \item{n_cpus}{Positive integer or `"auto"`.}
  \item{chains}{Number of Markov chains.}
  \item{parallel_chains}{Maximum chains run simultaneously.}
  \item{threads_per_chain}{Threads per chain. Values above one are intended only for models that support Stan threading.}
  \item{iter_warmup}{Warmup iterations.}
  \item{iter_sampling}{Sampling iterations per chain.}
  \item{seed}{Random seed.}
  \item{adapt_delta}{Stan target acceptance probability.}
  \item{max_treedepth}{Stan maximum tree depth.}
  \item{reproducibility}{`"standard"` or `"strict"`. Strict mode requests static threading when within-chain threading is used.}
}
\value{
A `bayes_compute` object.
}
\examples{
# Example 1: four chains on four CPUs
bayes_compute(n_cpus = 4, chains = 4)
# Example 2: eight-CPU budget with four parallel chains
bayes_compute(n_cpus = 8, chains = 4, parallel_chains = 4)
# Example 3: explicit within-chain threading
bayes_compute(n_cpus = 8, chains = 4, parallel_chains = 4,
              threads_per_chain = 2, reproducibility = "strict")
}
