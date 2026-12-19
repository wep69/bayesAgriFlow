.baf_mcse_independent <- function(x) stats::sd(x) / sqrt(length(x))

.baf_bfmi <- function(np) {
  if (!all(c("Parameter", "Value") %in% names(np))) return(NA_real_)
  en <- np[np$Parameter == "energy__", , drop = FALSE]
  if (!nrow(en)) return(NA_real_)
  if ("Chain" %in% names(en)) {
    vals <- tapply(seq_len(nrow(en)), en$Chain, function(ii) {
      x <- en$Value[ii]
      if (any(!is.finite(x)) || length(x) < 3 || stats::var(x) <= 0) return(NA_real_)
      mean(diff(x)^2) / stats::var(x)
    })
    return(min(unlist(vals)))
  }
  x <- en$Value
  if (any(!is.finite(x)) || length(x) < 3 || stats::var(x) <= 0) return(NA_real_)
  mean(diff(x)^2) / stats::var(x)
}

#' Diagnose posterior computation
#'
#' For Stan fits, reports R-hat, bulk/tail ESS, MCSE, divergences, tree-depth
#' saturation, and an E-BFMI summary when the energy diagnostic is available.
#' Native conjugate draws are independent Monte Carlo draws and therefore do
#' not require MCMC convergence diagnostics.
#'
#' @param fit A `bayes_fit`.
#' @param rhat_limit Diagnostic warning threshold.
#' @param ess_limit Minimum bulk/tail ESS warning threshold.
#' @return A `bayes_diagnostics` object.
#' @export
#' @examples
#' # Example 1: native CRD diagnostics
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                draws = 500)
#' bayes_diagnose(f)
#'
#' # Example 2: native RCBD diagnostics
#' f2 <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
#'                 "cultivar", "block"), draws = 500)
#' bayes_diagnose(f2)
#'
#' # Example 3: Stan diagnostics are available after a local brms fit
#' if (FALSE) bayes_diagnose(fit_from_brms)
bayes_diagnose <- function(fit, rhat_limit = 1.01, ess_limit = 400) {
  if (!inherits(fit, "bayes_fit")) .baf_stop("'fit' must be a bayes_fit.")

  if (fit$engine == "native") {
    dr <- .baf_parameter_draws(fit)
    mcse <- vapply(seq_len(ncol(dr)), function(j) .baf_mcse_independent(dr[, j]), numeric(1))
    out <- list(
      status = if (all(is.finite(mcse))) "PASS" else "WARNING",
      engine = "native",
      mcmc = FALSE,
      summary = data.frame(parameter = colnames(dr), mcse_independent = mcse),
      message = paste(
        "The native engine samples directly from the conjugate posterior.",
        "R-hat, ESS, divergences, tree depth, and E-BFMI are not MCMC diagnostics for this engine."
      )
    )
  } else if (fit$engine == "bayesfactor") {
    ev <- bayes_evidence(fit)
    out <- list(
      status = if (any(!is.finite(ev$table$error_pct) | ev$table$error_pct > 5)) "WARNING" else "PASS",
      engine = "bayesfactor",
      mcmc = FALSE,
      summary = ev$table[c("model", "BF", "error_pct")],
      message = "Inspect numerical error and prior sensitivity for Bayes-factor evidence."
    )
  } else if (fit$engine == "pymc") {
    mod <- .baf_pymc_module()
    z <- mod$diagnostics(fit$backend_fit$python_fit)
    max_rhat <- as.numeric(z$max_rhat)
    min_bulk <- as.numeric(z$min_ess_bulk)
    min_tail <- as.numeric(z$min_ess_tail)
    div <- as.integer(z$divergences)
    bad_rhat <- is.finite(max_rhat) && max_rhat > rhat_limit
    bad_ess <- (is.finite(min_bulk) && min_bulk < ess_limit) || (is.finite(min_tail) && min_tail < ess_limit)
    bad_div <- is.finite(div) && div > 0
    status <- if (bad_rhat || bad_div) "FAIL" else if (bad_ess || any(!is.finite(c(max_rhat, min_bulk, min_tail, div)))) "WARNING" else "PASS"
    out <- list(
      status = status, engine = "pymc", backend = "pymc", mcmc = TRUE,
      summary = data.frame(max_rhat = max_rhat, min_ess_bulk = min_bulk,
                           min_ess_tail = min_tail, divergences = div),
      divergences = div, thresholds = list(rhat_limit = rhat_limit, ess_limit = ess_limit),
      message = "Review PyMC/ArviZ diagnostics and posterior predictive adequacy before interpretation."
    )
  } else {
    .baf_require("posterior", "for Stan diagnostic summaries")
    .baf_require("brms", "for Stan sampler diagnostics")
    d <- posterior::as_draws_array(fit$backend_fit$fit)
    sm <- posterior::summarise_draws(
      d, "mean", "sd", "rhat", "ess_bulk", "ess_tail", "mcse_mean"
    )
    np <- brms::nuts_params(fit$backend_fit$fit)
    divergences <- if (all(c("Parameter", "Value") %in% names(np))) {
      sum(np$Parameter == "divergent__" & np$Value > 0)
    } else NA_integer_
    treedepth_hits <- if (all(c("Parameter", "Value") %in% names(np))) {
      sum(np$Parameter == "treedepth__" &
            np$Value >= fit$compute$max_treedepth)
    } else NA_integer_
    min_bfmi <- suppressWarnings(.baf_bfmi(np))

    bad_rhat <- any(is.finite(sm$rhat) & sm$rhat > rhat_limit)
    bad_ess <- any(is.finite(sm$ess_bulk) & sm$ess_bulk < ess_limit) ||
      any(is.finite(sm$ess_tail) & sm$ess_tail < ess_limit)
    bad_div <- is.finite(divergences) && divergences > 0
    bad_tree <- is.finite(treedepth_hits) && treedepth_hits > 0
    bad_bfmi <- is.finite(min_bfmi) && min_bfmi < 0.3
    status <- if (bad_div || bad_rhat) "FAIL" else
      if (bad_ess || bad_tree || bad_bfmi || any(!is.finite(c(sm$rhat, sm$ess_bulk, sm$ess_tail, sm$mcse_mean, divergences, treedepth_hits, min_bfmi)))) "WARNING" else "PASS"

    out <- list(
      status = status,
      engine = "brms",
      backend = fit$compute$backend,
      mcmc = TRUE,
      summary = sm,
      divergences = divergences,
      treedepth_hits = treedepth_hits,
      min_E_BFMI = min_bfmi,
      thresholds = list(rhat_limit = rhat_limit, ess_limit = ess_limit,
                        E_BFMI_warning = 0.3),
      message = "Interpret posterior results only after sampler diagnostics have been reviewed."
    )
  }
  class(out) <- "bayes_diagnostics"
  out
}

#' @export
print.bayes_diagnostics <- function(x, ...) {
  cat("<bayes_diagnostics>\n")
  cat("  Engine: ", x$engine, "\n", sep = "")
  if (!is.null(x$backend)) cat("  Backend: ", x$backend, "\n", sep = "")
  cat("  Status: ", x$status, "\n", sep = "")
  if (!is.null(x$divergences)) cat("  Divergences: ", x$divergences, "\n", sep = "")
  if (!is.null(x$treedepth_hits)) cat("  Max-tree-depth hits: ", x$treedepth_hits, "\n", sep = "")
  if (!is.null(x$min_E_BFMI) && is.finite(x$min_E_BFMI)) {
    cat("  Minimum E-BFMI: ", signif(x$min_E_BFMI, 4), "\n", sep = "")
  }
  cat("  ", x$message, "\n", sep = "")
  invisible(x)
}

#' Posterior predictive check summaries
#'
#' Returns observed and replicated summaries. Version 1.1.0 keeps the returned
#' replicated draws so users can construct design-specific checks rather than
#' relying on a single generic graphic.
#'
#' @param fit A posterior-estimation `bayes_fit`.
#' @param ndraws Number of posterior predictive draws.
#' @param seed Random seed for the native engine.
#' @return A list with observed summaries, replicated summaries, and draw matrix.
#' @export
#' @examples
#' # Example 1: CRD posterior predictive check
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                draws = 600)
#' ppc <- bayes_pp_check(f, ndraws = 100)
#' ppc$observed
#'
#' # Example 2: inspect replicated mean distribution
#' summary(ppc$replicated$mean)
#'
#' # Example 3: RCBD posterior predictive check
#' f2 <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
#'                 "cultivar", "block"), draws = 600)
#' bayes_pp_check(f2, ndraws = 50)$replicated
bayes_pp_check <- function(fit, ndraws = 200, seed = 20260824) {
  if (!inherits(fit, "bayes_fit")) .baf_stop("'fit' must be a bayes_fit.")
  if (fit$engine == "bayesfactor") .baf_stop("Posterior predictive draws are not exposed by the BayesFactor evidence adapter.")
  if (fit$design$type == "multivariate") {
    .baf_require("brms", "for multivariate posterior predictive simulation")
    ans <- lapply(fit$design$response, function(resp) {
      y <- fit$design$data[[resp]]
      # brms expects the cleaned response label in 'resp' for multivariate fits.
      resp_brms <- gsub("[^a-zA-Z0-9]", "", as.character(resp))
      yr <- brms::posterior_predict(fit$backend_fit$fit, ndraws = ndraws, resp = resp_brms)
      rs <- data.frame(mean=rowMeans(yr), sd=apply(yr,1,stats::sd), minimum=apply(yr,1,min), maximum=apply(yr,1,max))
      list(response=resp, observed=data.frame(mean=mean(y,na.rm=TRUE), sd=stats::sd(y,na.rm=TRUE), minimum=min(y,na.rm=TRUE), maximum=max(y,na.rm=TRUE)), replicated=rs, draws=yr)
    })
    names(ans) <- fit$design$response
    return(ans)
  }
  y <- fit$design$data[[fit$design$response]]
  ndraws <- as.integer(ndraws)
  if (ndraws < 2) .baf_stop("'ndraws' must be at least 2.")

  if (fit$engine == "native") {
    set.seed(seed)
    B <- fit$backend_fit$coefficient_draws
    sig <- fit$backend_fit$sigma_draws
    idx <- sample(seq_len(nrow(B)), ndraws, replace = ndraws > nrow(B))
    mu <- B[idx, , drop = FALSE] %*% t(fit$backend_fit$X)
    eps <- matrix(stats::rnorm(ndraws * length(y)), ndraws, length(y))
    yrep <- mu + eps * sig[idx]
  } else if (fit$engine == "pymc") {
    pr <- bayes_predict(fit, newdata = fit$design$data, type = "predictive",
                        ndraws = ndraws, seed = seed)
    yrep <- pr$draws
  } else {
    .baf_require("brms", "for posterior predictive simulation")
    yrep <- brms::posterior_predict(fit$backend_fit$fit, ndraws = ndraws)
  }

  rs <- data.frame(
    mean = rowMeans(yrep),
    sd = apply(yrep, 1, stats::sd),
    minimum = apply(yrep, 1, min),
    maximum = apply(yrep, 1, max),
    q10 = apply(yrep, 1, stats::quantile, probs = 0.10),
    q90 = apply(yrep, 1, stats::quantile, probs = 0.90)
  )
  # Ordinal/categorical responses are summarized on their integer category-code
  # scale, which matches the replicated draws returned by brms.
  # Fixed during local runtime validation 2026-08-25 (var() on a factor is defunct).
  y_obs <- if (is.factor(y)) as.numeric(y) else y
  obs <- data.frame(
    mean = mean(y_obs, na.rm=TRUE), sd = stats::sd(y_obs, na.rm=TRUE), minimum = min(y_obs, na.rm=TRUE), maximum = max(y_obs, na.rm=TRUE),
    q10 = stats::quantile(y_obs, 0.10, na.rm=TRUE), q90 = stats::quantile(y_obs, 0.90, na.rm=TRUE)
  )
  out <- list(observed = obs, replicated = rs, draws = yrep, fit = fit)
  class(out) <- "bayes_ppc"
  out
}
