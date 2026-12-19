#' Convert a fit to a compact table
#'
#' @param fit A `bayes_fit`.
#' @param type `"summary"`, `"effects"`, `"diagnostics"`, `"evidence"`, or `"variance"`.
#' @param ... Passed to the selected function.
#' @return A data frame when the selected result is tabular.
#' @export
#' @examples
#' # Example 1: posterior summary table
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                draws = 500)
#' bayes_table(f, "summary")
#'
#' # Example 2: effect-index table
#' bayes_table(f, "effects")
#'
#' # Example 3: diagnostic table
#' bayes_table(f, "diagnostics")
bayes_table <- function(fit, type = c("summary", "effects", "diagnostics", "evidence", "variance"), ...) {
  type <- match.arg(type)
  switch(type,
    summary = bayes_summary(fit, ...),
    effects = bayes_effects(fit, ...),
    diagnostics = bayes_diagnose(fit, ...)$summary,
    evidence = bayes_evidence(fit, ...)$table,
    variance = bayes_variance_components(fit, ...)
  )
}

#' Plot a posterior summary or treatment contrasts
#'
#' Uses base R graphics so plotting remains available without adding a graphics
#' package to the core dependency set.
#'
#' @param fit A `bayes_fit`.
#' @param type `"effects"` or `"contrasts"`.
#' @param factor Required for contrast plots.
#' @param rope Optional ROPE for contrasts.
#' @param ... Additional graphical arguments.
#' @return The plotted data, invisibly.
#' @export
#' @examples
#' # Example 1: coefficient interval plot
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                draws = 500)
#' if (interactive()) bayes_plot(f, "effects")
#'
#' # Example 2: treatment contrast plot
#' if (interactive()) bayes_plot(f, "contrasts", factor = "treatment")
#'
#' # Example 3: contrast plot with ROPE reference limits
#' if (interactive()) bayes_plot(f, "contrasts", factor = "treatment",
#'                               rope = c(-0.2, 0.2))
bayes_plot <- function(fit, type = c("effects", "contrasts"), factor = NULL,
                       rope = NULL, ...) {
  type <- match.arg(type)
  if (type == "effects") {
    z <- bayes_effects(fit)
    keep <- !grepl("^sd_", z$parameter) & z$parameter != "sigma"
    z <- z[keep, , drop = FALSE]
    y <- seq_len(nrow(z))
    graphics::plot(z$median, y, xlim = range(c(z$lower, z$upper)),
                   yaxt = "n", ylab = "", xlab = "Posterior effect", ...)
    graphics::axis(2, at = y, labels = z$parameter, las = 1)
    graphics::segments(z$lower, y, z$upper, y)
    graphics::abline(v = 0, lty = 2)
    return(invisible(z))
  }
  z <- bayes_contrasts(fit, factor = factor, rope = rope)
  y <- seq_len(nrow(z))
  graphics::plot(z$median, y, xlim = range(c(z$lower, z$upper)),
                 yaxt = "n", ylab = "", xlab = "Posterior contrast", ...)
  graphics::axis(2, at = y, labels = z$contrast, las = 1)
  graphics::segments(z$lower, y, z$upper, y)
  graphics::abline(v = 0, lty = 2)
  if (!is.null(rope)) graphics::abline(v = rope, lty = 3)
  invisible(z)
}

.baf_markdown_table <- function(x, digits = 4) {
  if (!is.data.frame(x) || !nrow(x)) return(character())
  y <- x
  for (j in seq_along(y)) if (is.numeric(y[[j]])) y[[j]] <- signif(y[[j]], digits)
  header <- paste0("| ", paste(names(y), collapse = " | "), " |")
  sep <- paste0("| ", paste(rep("---", ncol(y)), collapse = " | "), " |")
  rows <- apply(y, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |"))
  c(header, sep, rows)
}

#' Generate a reproducible Markdown analysis report
#'
#' @param fit A `bayes_fit`.
#' @param file Output `.md` path. If `NULL`, returns the Markdown lines.
#' @param contrast_factor Optional factor for posterior contrasts.
#' @param rope Optional contrast ROPE.
#' @param meaningful Optional meaningful-effect threshold.
#' @return Invisibly returns Markdown lines; writes them when `file` is supplied.
#' @export
#' @examples
#' # Example 1: report returned in memory
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                draws = 500)
#' txt <- bayes_report(f, contrast_factor = "treatment")
#' head(txt)
#'
#' # Example 2: include a scientifically defined ROPE
#' txt2 <- bayes_report(f, contrast_factor = "treatment", rope = c(-0.2, 0.2))
#' head(txt2)
#'
#' # Example 3: write a temporary Markdown report
#' p <- tempfile(fileext = ".md")
#' bayes_report(f, file = p, contrast_factor = "treatment", meaningful = 0.3)
bayes_report <- function(fit, file = NULL, contrast_factor = NULL,
                         rope = NULL, meaningful = NULL) {
  diag <- bayes_diagnose(fit)
  sm <- bayes_summary(fit)
  lines <- c(
    "# bayesAgriFlow analysis report",
    "",
    "## Scientific and computational scope",
    "",
    paste0("- Design: ", fit$design$design_label),
    paste0("- Response(s): `", paste(fit$design$response, collapse = "`, `"), "`"),
    paste0("- Family: ", if (fit$design$type == "multivariate") paste(fit$design$model_options$families, collapse = ", ") else .baf_family_label(fit$design$family %||% "gaussian")),
    paste0("- Engine: `", fit$engine, "`"),
    paste0("- Model: `", .baf_formula_text(fit$backend_fit$formula), "`"),
    paste0("- Diagnostic status: **", diag$status, "**"),
    "",
    "This report separates posterior estimation, practical relevance, and model evidence. A Bayes factor, when requested, is relative model evidence under stated priors and is not an effect size.",
    "",
    "## Prior specification",
    "",
    paste0("- Strategy: ", fit$prior$strategy),
    paste0("- Coefficient scale: ", fit$prior$coefficient_scale),
    paste0("- Intercept scale: ", fit$prior$intercept_scale),
    if (fit$engine == "native") {
      prior <- .baf_native_prior_values(fit)
      c(
        if (prior$has_intercept) paste0("- Intercept prior center: ", prior$center,
          if (prior$fixed_center) " (fixed)" else " (response mean)"),
        paste0("- Reference SD: ", prior$reference_sd,
          if (prior$fixed_reference) " (fixed)" else " (response SD)"),
        paste0("- Residual variance inverse-gamma shape: ", prior$sigma_shape),
        paste0("- Residual variance inverse-gamma scale: ", prior$sigma_scale)
      )
    },
    "",
    "## Posterior summary",
    "",
    .baf_markdown_table(sm)
  )
  if (!is.null(contrast_factor) && fit$engine != "bayesfactor") {
    con <- bayes_contrasts(fit, contrast_factor, rope = rope,
                           meaningful = meaningful)
    lines <- c(lines, "", "## Treatment contrasts", "",
               .baf_markdown_table(con))
  }
  lines <- c(lines, "", "## Diagnostics", "", .baf_markdown_table(diag$summary),
             "", "## Reporting notes", "",
             "- Report the likelihood/model structure and priors.",
             "- Justify scientifically meaningful ROPE or threshold limits.",
             "- Report prior sensitivity when conclusions may depend on prior choice.",
             "- Report posterior predictive checks.",
             "- For MCMC fits, report convergence and sampling diagnostics.",
             "- For hierarchical models, report grouping structure and variance components.",
             "- For repeated measures, report residual dependence and heterogeneous variance structures when used.",
             "- For spatial, spatiotemporal, remote-sensing, multivariate, missing-data, censoring, mixture, and distributional models, report the additional structural assumptions explicitly.",
             "- When averaging models, identify whether weights are posterior model probabilities, stacking weights, or pseudo-BMA weights and report the corresponding prior or predictive-validation assumptions.",
             "- For projection predictive selection, report the reference model, cross-validation unit, search method, full performance path, and scientific rule used to choose the final submodel size.",
             "- For decisions, report the available actions, utility or loss function, outcome value, action costs, risk assumptions, expected regret, and sensitivity to economically plausible alternatives.",
             "- For EVPI or EVSI, report the information structure, future-data simulation or approximation, research cost, and Monte Carlo diagnostics; do not interpret parameter uncertainty itself as value of information.",
             "- Keep the frequentist crosswalk pedagogical and separate from Bayesian evidence.",
             "- Record package, backend, R, Stan, seed, and CPU settings for reproducibility.")
  if (!is.null(file)) writeLines(lines, con = file, useBytes = TRUE)
  invisible(lines)
}

#' Audit report completeness against core Bayesian reporting items
#'
#' @param fit A `bayes_fit`.
#' @param rope_supplied Whether a justified ROPE was supplied for a decision.
#' @param sensitivity_done Whether a relevant prior sensitivity analysis was
#'   completed.
#' @param ppc_done Whether a posterior predictive check was reviewed.
#' @return A data frame of reporting items.
#' @export
#' @examples
#' # Example 1: initial report audit
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                draws = 500)
#' bayes_report_check(f)
#'
#' # Example 2: after PPC and sensitivity work
#' bayes_report_check(f, sensitivity_done = TRUE, ppc_done = TRUE)
#'
#' # Example 3: decision report with a justified ROPE
#' bayes_report_check(f, rope_supplied = TRUE, sensitivity_done = TRUE,
#'                    ppc_done = TRUE)
bayes_report_check <- function(fit, rope_supplied = FALSE,
                               sensitivity_done = FALSE, ppc_done = FALSE) {
  diag <- bayes_diagnose(fit)
  data.frame(
    item = c(
      "Design and variables specified",
      "Likelihood/model formula recorded",
      "Prior recorded",
      "Computation/backend recorded",
      "Posterior interval available",
      "Sampler/numerical diagnostics reviewed",
      "Posterior predictive check reviewed",
      "Prior sensitivity reviewed",
      "ROPE justified when used for a decision",
      "Seed recorded"
    ),
    status = c(
      TRUE, TRUE, TRUE, TRUE,
      fit$engine != "bayesfactor",
      diag$status %in% c("PASS", "WARNING"),
      isTRUE(ppc_done),
      isTRUE(sensitivity_done),
      isTRUE(rope_supplied),
      !is.null(fit$seed)
    ),
    stringsAsFactors = FALSE
  )
}
