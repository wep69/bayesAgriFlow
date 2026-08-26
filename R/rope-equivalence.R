#' Region of practical equivalence assessment
#'
#' ROPE limits must be supplied in scientifically meaningful units. Version
#' 0.3.0 deliberately has no universal automatic ROPE for treatment contrasts.
#'
#' @param fit A `bayes_fit`.
#' @param range Numeric length-two ROPE.
#' @param factor Optional treatment factor. If supplied, all pairwise contrasts
#'   are evaluated.
#' @param parameter Optional exact posterior parameter name.
#' @return A data frame.
#' @export
#' @examples
#' # Example 1: treatment-contrast ROPE
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                draws = 800)
#' bayes_rope(f, c(-0.20, 0.20), factor = "treatment")
#'
#' # Example 2: narrower scientific equivalence region
#' bayes_rope(f, c(-0.10, 0.10), factor = "treatment")
#'
#' # Example 3: coefficient-level ROPE
#' p <- setdiff(bayes_summary(f)$parameter, c("(Intercept)", "sigma"))[1]
#' bayes_rope(f, c(-0.10, 0.10), parameter = p)
bayes_rope <- function(fit, range, factor = NULL, parameter = NULL) {
  if (length(range) != 2L || !all(is.finite(range)) || range[1] >= range[2]) {
    .baf_stop("'range' must contain two finite increasing values.")
  }
  if (xor(is.null(factor), is.null(parameter)) == FALSE) {
    .baf_stop("Supply exactly one of 'factor' or 'parameter'.")
  }

  if (!is.null(factor)) {
    z <- bayes_contrasts(fit, factor = factor, rope = range)
    return(z[c("contrast", "median", "lower", "upper", "pd", "rope_pct")])
  }

  dr <- .baf_parameter_draws(fit)
  if (!parameter %in% colnames(dr)) .baf_stop("Unknown parameter: ", parameter)
  x <- dr[, parameter]
  q <- .baf_quant(x)
  data.frame(
    parameter = parameter,
    median = q[2],
    q2.5 = q[1],
    q97.5 = q[3],
    p_below_rope = mean(x < range[1]),
    p_in_rope = mean(x >= range[1] & x <= range[2]),
    p_above_rope = mean(x > range[2]),
    stringsAsFactors = FALSE
  )
}

#' Make an explicit posterior-equivalence decision
#'
#' A decision is returned only relative to the user-specified ROPE and required
#' posterior mass. The function does not claim universal scientific
#' equivalence.
#'
#' @param fit A `bayes_fit`.
#' @param range Numeric length-two ROPE.
#' @param probability Required posterior mass inside the ROPE.
#' @param factor Optional treatment factor.
#' @param parameter Optional parameter name.
#' @return A data frame with an equivalence decision.
#' @export
#' @examples
#' # Example 1: pairwise treatment equivalence
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                draws = 800)
#' bayes_equivalence(f, c(-0.20, 0.20), probability = 0.90, factor = "treatment")
#'
#' # Example 2: stricter posterior mass
#' bayes_equivalence(f, c(-0.20, 0.20), probability = 0.95, factor = "treatment")
#'
#' # Example 3: parameter-level equivalence
#' p <- setdiff(bayes_summary(f)$parameter, c("(Intercept)", "sigma"))[1]
#' bayes_equivalence(f, c(-0.10, 0.10), probability = 0.90, parameter = p)
bayes_equivalence <- function(fit, range, probability = 0.95,
                              factor = NULL, parameter = NULL) {
  if (!is.finite(probability) || probability <= 0 || probability >= 1) {
    .baf_stop("'probability' must lie between 0 and 1.")
  }
  z <- bayes_rope(fit, range = range, factor = factor, parameter = parameter)
  rope_col <- if ("rope_pct" %in% names(z)) "rope_pct" else "p_in_rope"
  z$required_probability <- probability
  z$equivalent_by_rule <- z[[rope_col]] >= probability
  z$decision_rule <- paste0("Posterior mass in ROPE >= ", probability)
  z
}

#' Probability of a scientifically meaningful effect
#'
#' @param fit A `bayes_fit`.
#' @param threshold Non-negative absolute scientific threshold.
#' @param factor Optional treatment factor.
#' @param parameter Optional parameter name.
#' @return A data frame.
#' @export
#' @examples
#' # Example 1: treatment differences larger than 0.30 yield units
#' f <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
#'                "cultivar", "block"), draws = 800)
#' bayes_practical_significance(f, 0.30, factor = "cultivar")
#'
#' # Example 2: a more demanding threshold
#' bayes_practical_significance(f, 0.50, factor = "cultivar")
#'
#' # Example 3: coefficient-level practical relevance
#' p <- setdiff(bayes_summary(f)$parameter, c("(Intercept)", "sigma"))[1]
#' bayes_practical_significance(f, 0.25, parameter = p)
bayes_practical_significance <- function(fit, threshold,
                                         factor = NULL, parameter = NULL) {
  if (!is.finite(threshold) || threshold < 0) .baf_stop("'threshold' must be non-negative and finite.")
  if (xor(is.null(factor), is.null(parameter)) == FALSE) {
    .baf_stop("Supply exactly one of 'factor' or 'parameter'.")
  }
  if (!is.null(factor)) {
    return(bayes_contrasts(fit, factor = factor, meaningful = threshold)[
      c("contrast", "median", "lower", "upper", "pd",
        "p_abs_gt_meaningful", "p_gt_meaningful", "p_lt_minus_meaningful")
    ])
  }
  dr <- .baf_parameter_draws(fit)
  if (!parameter %in% colnames(dr)) .baf_stop("Unknown parameter: ", parameter)
  x <- dr[, parameter]
  data.frame(
    parameter = parameter,
    threshold = threshold,
    p_abs_gt_threshold = mean(abs(x) > threshold),
    p_gt_threshold = mean(x > threshold),
    p_lt_minus_threshold = mean(x < -threshold),
    stringsAsFactors = FALSE
  )
}
