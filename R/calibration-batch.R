.baf_same_target <- function(fits) {
  # LOO scores are paired by observation. Predictor sets may differ, but
  # shared columns and the recorded response must agree in the same order.
  ref <- fits[[1L]]$design
  for (candidate in fits[-1L]) {
    d <- candidate$design
    shared <- intersect(names(ref$data), names(d$data))
    if (!identical(ref$response, d$response) || !all(ref$response %in% shared))
      stop("LOO requires the same response columns / O LOO exige as mesmas colunas de resposta.")
    if (!identical(ref$roles$trials, d$roles$trials) ||
        !identical(ref$roles$exposure, d$roles$exposure))
      stop("LOO requires the same trials and exposure specification / Confira ensaios e exposi\u00e7\u00e3o no LOO.")
    if (!identical(row.names(ref$data), row.names(d$data)) ||
        !all(vapply(shared, function(k) identical(ref$data[[k]], d$data[[k]]), logical(1))))
      stop("Check response, row order and common columns before LOO / Confira resposta, ordem e colunas comuns antes do LOO.")
  }
  invisible(TRUE)
}

.baf_count <- function(n) {
  if (!is.numeric(n) || length(n)!=1L || !is.finite(n) || n<1 ||
      n>.Machine$integer.max || n!=floor(n)) stop("Use a positive integer / Use um inteiro positivo.")
  as.integer(n)
}

#' Simulation based calibration for a scalar estimand
#'
#' @param simulate Function without arguments returning truth and data in a list.
#' @param posterior Function of data returning independent posterior draws.
#' @param reps Number of independent prior simulations.
#' @param seed Integer seed.
#' @return A data frame of randomized ranks, posterior means and interval coverage.
#' @details Simulate from the same joint prior and likelihood used for fitting.
#'   Uniform ranks alone cannot establish correctness. Inspect by parameter.
#' @export
#' @examples
#' # Example 1: known-truth normal model, exact posterior
#' s <- bayes_sbc(function() { a <- stats::rnorm(1)
#'                             list(truth = a, data = stats::rnorm(1, a)) },
#'                function(y) stats::rnorm(100, y / 2, sqrt(0.5)),
#'                reps = 50, seed = 1)
#' head(s)
#' # Example 2: ranks should look discrete-uniform under correct computation
#' table(cut(s$rank, breaks = 5))
#' # Example 3: a deliberately wrong posterior is visible in the ranks
#' bad <- bayes_sbc(function() { a <- stats::rnorm(1)
#'                               list(truth = a, data = stats::rnorm(1, a)) },
#'                  function(y) stats::rnorm(100, y, 0.1),
#'                  reps = 50, seed = 1)
#' mean(bad$rank)
bayes_sbc <- function(simulate, posterior, reps=100L, seed=42L) {
  reps <- .baf_count(reps)
  set.seed(seed)
  result <- lapply(seq_len(reps), function(i) {
    z <- simulate()
    t <- z$truth
    x <- posterior(z$data)
    if (!is.numeric(t) || length(t)!=1L || !is.finite(t) ||
        !is.numeric(x) || !is.null(dim(x)) || length(x)<2L || any(!is.finite(x)))
      stop("Expected finite scalar truth and a vector of finite draws / Confira verdade e amostras.")
    interval <- stats::quantile(x,c(.025,.975),names=FALSE)
    data.frame(replication=i, truth=t, estimate=mean(x), draws=length(x),
               rank=sum(x<t)+sample.int(1L+sum(x==t),1L)-1L,
               covered95=t>=interval[1] && t<=interval[2])
  })
  out <- do.call(rbind,result)
  if (length(unique(out$draws))!=1L) stop("Keep draw counts constant / Fixe o numero de amostras.")
  out
}

#' Fit a design separately for each response
#'
#' @param data Data frame with measurement columns.
#' @param responses Unique response names.
#' @param design Function of data and response name returning a design.
#' @param engine Explicit fitting engine.
#' @param workers Number of R processes. Use one for internally parallel fits.
#' @param seed Starting seed, incremented by response.
#' @param ... Further arguments passed to bayes_fit.
#' @details For partial pooling use a design such as function(d,y)
#'   bayes_mixed(d,y,fixed="dose",group="site") and explicitly choose brms.
#'   Separate fits do not estimate correlations across responses.
#'   Parallel workers attach the installed bayesAgriFlow package so that
#'   unqualified package functions in the design are available. Qualify
#'   functions from other packages and capture any custom dependencies in
#'   the function's enclosing environment.
#' @return Named results with fits and diagnostics, and a status table.
#' @export
#' @examples
#' # Example 1: one response through the batch interface
#' d <- bayes_teaching_data("rcbd")
#' bayes_batch(d, "yield",
#'             function(d, y) bayes_rcbd(d, y, "cultivar", "block"))$status
#' # Example 2: several responses, each with its own seed
#' d$yield2 <- d$yield + 0.1
#' bayes_batch(d, c("yield", "yield2"),
#'             function(d, y) bayes_rcbd(d, y, "cultivar", "block"))$status
#' # Example 3: a failing response is reported, not fatal to the batch
#' bayes_batch(d, c("yield", "missing_response"),
#'             function(d, y) bayes_rcbd(d, y, "cultivar", "block"))$status
bayes_batch <- function(data, responses, design, engine="native", workers=1L,
                        seed=42L, ...) {
  if (!is.data.frame(data) || !is.function(design) || !is.character(responses) ||
      !length(responses) || anyNA(responses) || any(!nzchar(responses)) || anyDuplicated(responses))
    stop("Check data, design function and unique responses / Confira dados, delineamento e respostas.")
  workers <- min(.baf_count(workers),length(responses))
  seed <- .baf_count(seed)
  if (seed > .Machine$integer.max-length(responses)) stop("Reduce seed / Reduza a semente.")
  args <- list(...)
  force(data); force(design); force(engine)
  run <- function(i) tryCatch({
    y <- responses[i]
    if (!y %in% names(data)) stop("Missing column / Coluna ausente: ",y)
    options <- args
    if (engine %in% c("brms","pymc")) {
      if (is.null(options$compute))
        options$compute <- bayes_compute(backend=if (engine=="pymc") "pymc" else "cmdstanr")
      options$compute$seed <- as.integer(seed+i-1)
    }
    if (engine=="bayesfactor") set.seed(seed+i-1)
    fit <- do.call(bayes_fit,c(list(design=design(data,y),engine=engine,seed=seed+i-1),options))
    dg <- bayes_diagnose(fit)
    list(fit=fit,diagnostics=dg,status=dg$status,error="")
  },error=function(e) list(status="ERROR",error=conditionMessage(e)))
  if (workers>1L) {
    cl <- parallel::makePSOCKcluster(workers)
    on.exit(parallel::stopCluster(cl))
    parallel::clusterCall(cl, function(paths) {
      .libPaths(paths)
      suppressPackageStartupMessages(
        library("bayesAgriFlow", character.only = TRUE, warn.conflicts = FALSE)
      )
      invisible(NULL)
    }, .libPaths())
    res <- parallel::parLapply(cl,seq_along(responses),run)
  } else res <- lapply(seq_along(responses),run)
  names(res) <- responses
  list(status=data.frame(response=responses,seed=seed+seq_along(responses)-1,
                         status=vapply(res,"[[","","status"),
                         error=vapply(res,"[[","","error"),row.names=NULL),results=res)
}
