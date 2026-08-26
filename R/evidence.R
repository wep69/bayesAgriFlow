.baf_bf_table <- function(bf_object) {
  tab <- BayesFactor::extractBF(bf_object, onlybf = FALSE)
  out <- data.frame(
    model = rownames(tab),
    BF = as.numeric(tab$bf),
    error_pct = if ("error" %in% names(tab)) as.numeric(tab$error) else NA_real_,
    stringsAsFactors = FALSE
  )
  rownames(out) <- NULL
  out
}

#' Compute Bayes-factor evidence for supported fixed-design experiments
#'
#' Bayes factors quantify relative model evidence under the priors of the
#' evidence model. They are not effect sizes and are not posterior model
#' probabilities. When called on a native posterior fit, the evidence model is
#' fitted separately with `BayesFactor`, and the object records that its priors
#' are not the same as the native estimation priors.
#'
#' @param fit A `bayes_fit`.
#' @param prior_odds Prior odds for each reported model relative to the
#'   denominator model. Default 1.
#' @return A `bayes_evidence` object.
#' @export
#' @examples
#' # Example 1: evidence after a native CRD fit
#' if (requireNamespace("BayesFactor", quietly = TRUE)) {
#'   f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                  engine = "native", draws = 300)
#'   bayes_evidence(f)
#' }
#'
#' # Example 2: direct BayesFactor engine
#' if (requireNamespace("BayesFactor", quietly = TRUE)) {
#'   f2 <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
#'                   "cultivar", "block"), engine = "bayesfactor")
#'   bayes_evidence(f2)
#' }
#'
#' # Example 3: non-unit prior odds are kept separate from the BF
#' if (requireNamespace("BayesFactor", quietly = TRUE)) {
#'   f3 <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                   engine = "bayesfactor")
#'   bayes_evidence(f3, prior_odds = 0.5)
#' }
bayes_evidence <- function(fit, prior_odds = 1) {
  if (!inherits(fit, "bayes_fit")) .baf_stop("'fit' must be a bayes_fit.")
  if (!is.finite(prior_odds) || prior_odds <= 0) .baf_stop("'prior_odds' must be positive.")
  if (!fit$design$type %in% c("crd", "rcbd", "latin_square", "factorial") || fit$design$family != "gaussian") {
    .baf_stop("Automatic BayesFactor evidence is limited to compatible Gaussian ANOVA-like designs. Compare explicit brms models with bayes_bf() when a scientifically justified Bayes-factor comparison is required.")
  }
  .baf_require("BayesFactor", "to compute Bayes-factor evidence")

  bfback <- if (fit$engine == "bayesfactor") fit$backend_fit else .baf_fit_bayesfactor(fit$design)
  tab <- .baf_bf_table(bfback$fit)
  tab$log_BF <- log(tab$BF)
  tab$prior_odds <- prior_odds
  tab$posterior_odds <- tab$BF * prior_odds
  tab$posterior_probability_vs_denominator <-
    tab$posterior_odds / (1 + tab$posterior_odds)

  out <- list(
    table = tab,
    denominator_note = "BayesFactor reports each model relative to its denominator/reference model.",
    evidence_prior_matches_estimation_prior = identical(fit$engine, "bayesfactor"),
    prior_note = if (fit$engine == "bayesfactor") {
      "Evidence uses the BayesFactor model priors."
    } else {
      paste(
        "Evidence was fitted separately with BayesFactor priors.",
        "Do not interpret it as arising from the native posterior-estimation prior."
      )
    },
    source_fit = fit
  )
  class(out) <- "bayes_evidence"
  out
}

#' @export
print.bayes_evidence <- function(x, ...) {
  cat("<bayes_evidence>\n")
  print(x$table, row.names = FALSE)
  cat("\n", x$prior_note, "\n", sep = "")
  invisible(x)
}

#' Compare Bayesian models with a Bayes factor
#'
#' For two `brms` fits this calls the `brms` bridge-sampling interface. Proper
#' priors and saved parameters are required. For fixed-design BayesFactor fits,
#' leaving `fit0` empty returns the model-evidence table.
#'
#' @param fit1 First `bayes_fit`.
#' @param fit0 Optional second `bayes_fit`.
#' @param prior_odds Prior odds for `fit1` versus `fit0` when reported.
#' @param ... Passed to `brms::bayes_factor()` for two brms fits.
#' @return A data frame or backend Bayes-factor object.
#' @export
#' @examples
#' # Example 1: model-space BFs in a CRD
#' if (requireNamespace("BayesFactor", quietly = TRUE)) {
#'   f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                  engine = "bayesfactor")
#'   bayes_bf(f)
#' }
#'
#' # Example 2: prior odds are reported separately
#' if (requireNamespace("BayesFactor", quietly = TRUE)) {
#'   f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                  engine = "bayesfactor")
#'   bayes_bf(f, prior_odds = 2)
#' }
#'
#' # Example 3: two brms fits can be bridge-sampled after local fitting
#' if (FALSE) {
#'   bf <- bayes_bf(full_fit, reduced_fit)
#' }
bayes_bf <- function(fit1, fit0 = NULL, prior_odds = 1, ...) {
  if (!inherits(fit1, "bayes_fit")) .baf_stop("'fit1' must be a bayes_fit.")
  if (is.null(fit0)) return(bayes_evidence(fit1, prior_odds = prior_odds)$table)
  if (!inherits(fit0, "bayes_fit")) .baf_stop("'fit0' must be a bayes_fit.")
  if (fit1$engine != "brms" || fit0$engine != "brms") {
    .baf_stop("Two-model bayes_bf() currently requires two brms fits.")
  }
  .baf_require("brms", "for bridge-sampling model comparison")
  .baf_require("bridgesampling", "for bridge-sampling model comparison")
  ans <- brms::bayes_factor(fit1$backend_fit$fit, fit0$backend_fit$fit, ...)
  attr(ans, "prior_odds") <- prior_odds
  attr(ans, "interpretation") <-
    "Bayes factor is relative evidence under the specified proper priors; repeat numerical bridge sampling when stability is uncertain."
  ans
}

.baf_scientific_terms <- function(design) {
  z <- design$roles
  if (design$type %in% c("crd", "rcbd", "latin_square")) return(z$treatment)
  if (design$type == "factorial") {
    main <- z$factors
    inter <- if (length(main) >= 2) {
      unlist(lapply(2:length(main), function(k) {
        apply(utils::combn(main, k), 2, paste, collapse = ":")
      }))
    } else character()
    return(c(main, inter))
  }
  character()
}

#' Approximate inclusion Bayes factors from the BayesFactor model space
#'
#' The calculation assumes equal prior probability over the enumerated models
#' returned by `BayesFactor`. It is provided as a transparent teaching summary,
#' not as a substitute for a pre-registered scientifically restricted model
#' set.
#'
#' @param fit A compatible Gaussian ANOVA-like `bayes_fit`.
#' @return A data frame with prior inclusion odds, posterior inclusion odds, and
#'   inclusion BF.
#' @export
#' @examples
#' # Example 1: CRD inclusion evidence
#' if (requireNamespace("BayesFactor", quietly = TRUE)) {
#'   f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                  engine = "bayesfactor")
#'   bayes_inclusion_bf(f)
#' }
#'
#' # Example 2: RCBD inclusion evidence
#' if (requireNamespace("BayesFactor", quietly = TRUE)) {
#'   f2 <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
#'                   "cultivar", "block"), engine = "bayesfactor")
#'   bayes_inclusion_bf(f2)
#' }
#'
#' # Example 3: factorial main effects and interactions
#' if (requireNamespace("BayesFactor", quietly = TRUE)) {
#'   f3 <- bayes_fit(bayes_factorial(bayes_teaching_data("factorial"), "yield",
#'                   c("cultivar", "fertilizer"), "block"), engine = "bayesfactor")
#'   bayes_inclusion_bf(f3)
#' }
bayes_inclusion_bf <- function(fit) {
  ev <- bayes_evidence(fit)
  tab <- ev$table
  terms <- .baf_scientific_terms(fit$design)
  if (!length(terms)) .baf_stop("No scientific fixed terms are available for inclusion BF.")

  model_names <- c("denominator", tab$model)
  weights <- c(1, tab$BF)
  post_prob <- weights / sum(weights)
  prior_prob_model <- rep(1 / length(model_names), length(model_names))

  ans <- lapply(terms, function(term) {
    present <- grepl(term, model_names, fixed = TRUE)
    present[1] <- FALSE
    ppost <- sum(post_prob[present])
    pprior <- sum(prior_prob_model[present])
    post_odds <- if (ppost >= 1) Inf else ppost / (1 - ppost)
    prior_odds <- if (pprior >= 1) Inf else pprior / (1 - pprior)
    data.frame(
      term = term,
      prior_inclusion_probability = pprior,
      posterior_inclusion_probability = ppost,
      prior_inclusion_odds = prior_odds,
      posterior_inclusion_odds = post_odds,
      inclusion_BF = post_odds / prior_odds,
      stringsAsFactors = FALSE
    )
  })
  do.call(rbind, ans)
}
