#' Show the bayesAgriFlow capability registry
#'
#' @param design Optional design type used to filter the registry.
#' @return A data frame describing validated routing by engine.
#' @export
#' @examples
#' # Example 1: all capabilities
#' bayes_capabilities()
#' # Example 2: complex-system capabilities
#' bayes_capabilities(c("spatial", "gxe", "multivariate", "ordinal"))
#' # Example 3: inspect brms routes
#' subset(bayes_capabilities(), engine == "brms")
bayes_capabilities <- function(design = NULL) {
  designs <- c("crd", "rcbd", "latin_square", "factorial", "split_plot",
               "regression", "polynomial", "ancova", "qual_quant",
               "mixed", "repeated", "split_split", "strip_plot", "glmm",
               "nonlinear", "smooth", "gp", "bart", "spatial", "spatiotemporal", "remote_sensing", "gxe",
               "multivariate", "measurement_error", "missing", "censored",
               "ordinal", "mixture", "distributional", "rsm", "rsm_pseudo")
  engines <- c("native", "bayesfactor", "brms", "pymc")
  fixed_native <- c("crd", "rcbd", "latin_square", "factorial", "regression", "polynomial", "ancova", "qual_quant", "rsm", "rsm_pseudo")
  bf_designs <- c("crd", "rcbd", "latin_square", "factorial")
  brms_designs <- setdiff(designs, "bart")
  pymc_designs <- "bart"
  hierarchical <- c("rcbd", "factorial", "split_plot", "ancova", "qual_quant", "mixed", "repeated", "split_split", "strip_plot", "glmm", "spatial", "spatiotemporal", "remote_sensing", "gxe", "multivariate", "measurement_error", "missing", "censored", "ordinal", "mixture", "distributional")
  flexible <- c("nonlinear", "smooth", "gp", "bart", "spatial", "spatiotemporal", "remote_sensing", "mixture", "distributional")
  nong <- c("glmm", "multivariate", "censored", "ordinal", "mixture", "distributional")
  rows <- lapply(designs, function(d) {
    status <- c(if (d %in% fixed_native) "supported" else "not_supported",
                if (d %in% bf_designs) "supported_optional" else "not_supported",
                if (d %in% brms_designs) "supported_optional" else "not_supported",
                if (d %in% pymc_designs) "supported_optional" else "not_supported")
    data.frame(design=rep(d,4), engine=engines, status=status,
      estimation=c(d %in% fixed_native, FALSE, d %in% brms_designs, d %in% pymc_designs),
      evidence=c(FALSE, d %in% bf_designs, d %in% brms_designs, FALSE),
      hierarchical=c(FALSE, d %in% c("rcbd","latin_square","factorial"), d %in% hierarchical, FALSE),
      non_gaussian=c(FALSE,FALSE,d %in% nong,d=="bart"),
      flexible_response=c(FALSE,FALSE,d %in% flexible,d=="bart"),
      notes=c(
        if (d %in% fixed_native) "Conjugate Gaussian teaching engine." else "The native engine does not represent this structure.",
        if (d %in% bf_designs) "Default-prior Gaussian model-space evidence." else "No validated BayesFactor adapter for this design.",
        switch(d,
          spatial="Two-dimensional Gaussian-process field adjustment plus optional hierarchy.",
          spatiotemporal="Two-dimensional Gaussian process combined with explicit temporal structure; the AR(1) route introduced in 1.2 remains supported.",
          remote_sensing="Analysis-ready UAV, satellite, and proximal-sensor features with optional spatial GP, temporal structure, multi-sensor fusion, and known predictor uncertainty.",
          gxe="Explicit genotype, environment, interaction, and environment-specific block hierarchy.",
          multivariate="Joint responses with response-specific families and optional residual correlation.",
          measurement_error="Known predictor error through brms mi() latent-variable formulation.",
          missing="One-step continuous missing-predictor/response model using brms mi().",
          censored="Left, right, or interval censoring through response addition terms.",
          ordinal="Cumulative, continuation-ratio, stopping-ratio, and adjacent-category models.",
          mixture="Finite mixture likelihood with user-specified component count.",
          distributional="Predictors for scale, shape, precision, or related distributional parameters.",
          rsm="First- or second-order response surface with posterior geometry and bounded optimization.",
          rsm_pseudo="Transformed pseudoquadratic response surface for non-negative quantitative factors.",
          bart="Not routed through brms; use optional PyMC/PyMC-BART.",
          "Stan posterior model through brms with cmdstanr or rstan."),
        if (d=="bart") "PyMC-BART sum-of-trees posterior." else "PyMC is not a general replacement backend for this design in version 1.3.0."
      ), stringsAsFactors=FALSE)
  })
  out <- do.call(rbind, rows)
  if (!is.null(design)) out <- out[out$design %in% design,,drop=FALSE]
  rownames(out)<-NULL; out
}
