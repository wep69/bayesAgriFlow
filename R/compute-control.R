#' Configure Bayesian computation
#'
#' Separates CPU budget, chain parallelism, and optional within-chain
#' threading. `parallel_chains * threads_per_chain` cannot exceed `n_cpus`.
#'
#' @param backend `"cmdstanr"`, `"rstan"`, or `"pymc"`.
#' @param n_cpus Positive integer or `"auto"`.
#' @param chains Number of Markov chains.
#' @param parallel_chains Maximum chains run simultaneously.
#' @param threads_per_chain Threads per chain. Values above one are intended
#'   only for models that support Stan threading.
#' @param iter_warmup Warmup iterations.
#' @param iter_sampling Sampling iterations per chain.
#' @param seed Random seed.
#' @param adapt_delta Stan target acceptance probability.
#' @param max_treedepth Stan maximum tree depth.
#' @param reproducibility `"standard"` or `"strict"`. Strict mode requests
#'   static threading when within-chain threading is used.
#' @return A `bayes_compute` object.
#' @export
#' @examples
#' # Example 1: four chains on four CPUs
#' bayes_compute(n_cpus = 4, chains = 4)
#' # Example 2: eight-CPU budget with four parallel chains
#' bayes_compute(n_cpus = 8, chains = 4, parallel_chains = 4)
#' # Example 3: explicit within-chain threading
#' bayes_compute(n_cpus = 8, chains = 4, parallel_chains = 4,
#'               threads_per_chain = 2, reproducibility = "strict")
bayes_compute <- function(backend = c("cmdstanr", "rstan", "pymc"),
                          n_cpus = "auto", chains = 4,
                          parallel_chains = NULL, threads_per_chain = 1,
                          iter_warmup = 1000, iter_sampling = 1000,
                          seed = 20260824, adapt_delta = 0.95,
                          max_treedepth = 12,
                          reproducibility = c("standard", "strict")) {
  backend <- match.arg(backend)
  reproducibility <- match.arg(reproducibility)
  detected <- suppressWarnings(parallel::detectCores(logical = TRUE))
  if (!is.finite(detected) || detected < 1) detected <- 1L

  if (identical(n_cpus, "auto")) {
    n_cpus <- max(1L, min(as.integer(detected), as.integer(chains)))
  }
  n_cpus <- as.integer(n_cpus)
  chains <- as.integer(chains)
  threads_per_chain <- as.integer(threads_per_chain)
  if (is.null(parallel_chains)) parallel_chains <- min(chains, n_cpus)
  parallel_chains <- as.integer(parallel_chains)

  ints <- c(n_cpus, chains, parallel_chains, threads_per_chain,
            iter_warmup, iter_sampling, max_treedepth)
  if (any(!is.finite(ints)) || any(ints < 1)) .baf_stop("CPU, chain, iteration, and tree-depth values must be positive integers.")
  if (parallel_chains > chains) .baf_stop("'parallel_chains' cannot exceed 'chains'.")
  requested_workers <- parallel_chains * threads_per_chain
  if (requested_workers > n_cpus) {
    .baf_stop("CPU budget exceeded: parallel_chains * threads_per_chain = ",
              requested_workers, " but n_cpus = ", n_cpus, ".")
  }
  if (backend == "pymc" && threads_per_chain != 1L) {
    .baf_stop("PyMC computation in version 1.3.0 uses parallel chains plus a total BLAS CPU budget; set 'threads_per_chain = 1'.")
  }
  if (!is.finite(adapt_delta) || adapt_delta <= 0 || adapt_delta >= 1) {
    .baf_stop("'adapt_delta' must lie strictly between 0 and 1.")
  }

  out <- list(
    backend = backend,
    n_cpus = n_cpus,
    detected_cpus = as.integer(detected),
    chains = chains,
    parallel_chains = parallel_chains,
    threads_per_chain = threads_per_chain,
    iter_warmup = as.integer(iter_warmup),
    iter_sampling = as.integer(iter_sampling),
    seed = as.integer(seed),
    adapt_delta = adapt_delta,
    max_treedepth = as.integer(max_treedepth),
    reproducibility = reproducibility,
    requested_workers = requested_workers
  )
  class(out) <- "bayes_compute"
  out
}

#' @export
print.bayes_compute <- function(x, ...) {
  cat("<bayes_compute>\n")
  cat("  Backend: ", x$backend, "\n", sep = "")
  cat("  CPU budget: ", x$n_cpus, "\n", sep = "")
  cat("  Chains: ", x$chains, "\n", sep = "")
  cat("  Parallel chains: ", x$parallel_chains, "\n", sep = "")
  cat("  Threads per chain: ", x$threads_per_chain, "\n", sep = "")
  cat("  Maximum requested workers: ", x$requested_workers, "\n", sep = "")
  cat("  Reproducibility: ", x$reproducibility, "\n", sep = "")
  invisible(x)
}

#' Inspect computation and optional backend availability
#'
#' @param compute Optional `bayes_compute` object.
#' @return A named list.
#' @export
#' @examples
#' # Example 1
#' bayes_compute_info()
#' # Example 2
#' bayes_compute_info(bayes_compute(n_cpus = 2, chains = 2))
#' # Example 3
#' bayes_compute_info(bayes_compute(backend = "rstan", n_cpus = 2, chains = 2))
bayes_compute_info <- function(compute = NULL) {
  if (is.null(compute)) compute <- bayes_compute()
  if (!inherits(compute, "bayes_compute")) .baf_stop("'compute' must be a bayes_compute object.")
  pkg_status <- function(p) {
    # Read the DESCRIPTION without loading the namespace: loading brms,
    # rstan and reticulate just to report versions costs seconds.
    version <- tryCatch(suppressWarnings(utils::packageDescription(p, fields = "Version")),
                        error = function(e) NA_character_)
    ok <- length(version) == 1L && !is.na(version)
    list(installed = ok,
         version = if (ok) as.character(version) else NA_character_)
  }
  cmdstan_version <- NA_character_
  cmdstan_path <- NA_character_
  if (requireNamespace("cmdstanr", quietly = TRUE)) {
    cmdstan_version <- tryCatch(as.character(cmdstanr::cmdstan_version()),
                                error = function(e) NA_character_)
    cmdstan_path <- tryCatch(cmdstanr::cmdstan_path(),
                             error = function(e) NA_character_)
  }
  list(
    compute = compute,
    brms = pkg_status("brms"),
    cmdstanr = pkg_status("cmdstanr"),
    rstan = pkg_status("rstan"),
    BayesFactor = pkg_status("BayesFactor"),
    posterior = pkg_status("posterior"),
    reticulate = pkg_status("reticulate"),
    pymc = if (exists("bayes_pymc_info", mode = "function")) tryCatch(bayes_pymc_info(), error = function(e) list(available = FALSE, error = conditionMessage(e))) else NULL,
    cmdstan_version = cmdstan_version,
    cmdstan_path = cmdstan_path
  )
}
