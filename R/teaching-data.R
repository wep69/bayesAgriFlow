#' Load a frozen simulated agronomic teaching dataset
#'
#' These datasets were simulated for teaching, examples, and numerical
#' validation. They are not empirical field evidence.
#'
#' @param name One of the frozen teaching datasets.
#' @return A data frame.
#' @export
#' @examples
#' # Example 1: completely randomized experiment
#' head(bayes_teaching_data("crd"))
#' # Example 2: repeated-measures experiment
#' head(bayes_teaching_data("repeated"))
#' # Example 3: negative-binomial GLMM teaching data
#' head(bayes_teaching_data("glmm_count"))
bayes_teaching_data <- function(name = c(
  "crd", "rcbd", "latin_square", "factorial", "split_plot", "dose",
  "ancova", "qual_quant", "mixed", "repeated", "split_split", "strip_plot",
  "glmm_count", "glmm_binomial", "heterogeneous", "nonlinear", "smooth",
  "gp", "bart", "spatial", "gxe", "multivariate", "measurement_error",
  "missing", "censored", "ordinal", "mixture", "distributional",
  "model_selection", "decision", "voi", "ccd", "ccd_multiresponse", "pseudoquadratic",
  "spatiotemporal", "st_monitoring", "uav", "satellite", "sensor_fusion", "rs_calibration",
  "two_part", "composition", "event", "dose_response", "met", "scoring"
)) {
  name <- match.arg(name)
  file <- switch(name,
    crd = "agri_crd.csv",
    rcbd = "agri_rcbd.csv",
    latin_square = "agri_latin_square.csv",
    factorial = "agri_factorial.csv",
    split_plot = "agri_splitplot.csv",
    dose = "agri_dose.csv",
    ancova = "agri_ancova.csv",
    qual_quant = "agri_qual_quant.csv",
    mixed = "agri_mixed.csv",
    repeated = "agri_repeated.csv",
    split_split = "agri_split_split.csv",
    strip_plot = "agri_strip_plot.csv",
    glmm_count = "agri_glmm_count.csv",
    glmm_binomial = "agri_glmm_binomial.csv",
    heterogeneous = "agri_heterogeneous.csv",
    nonlinear = "agri_nonlinear.csv",
    smooth = "agri_smooth.csv",
    gp = "agri_gp.csv",
    bart = "agri_bart.csv",
    spatial = "agri_spatial.csv",
    gxe = "agri_gxe.csv",
    multivariate = "agri_multivariate.csv",
    measurement_error = "agri_measurement_error.csv",
    missing = "agri_missing.csv",
    censored = "agri_censored.csv",
    ordinal = "agri_ordinal.csv",
    mixture = "agri_mixture.csv",
    distributional = "agri_distributional.csv",
    model_selection = "agri_model_selection.csv",
    decision = "agri_decision.csv",
    voi = "agri_voi.csv",
    ccd = "agri_ccd.csv",
    ccd_multiresponse = "agri_ccd_multiresponse.csv",
    pseudoquadratic = "agri_pseudoquadratic.csv",
    spatiotemporal = "agri_spatiotemporal.csv",
    st_monitoring = "agri_st_monitoring.csv",
    uav = "agri_uav.csv",
    satellite = "agri_satellite.csv",
    sensor_fusion = "agri_sensor_fusion.csv",
    rs_calibration = "agri_rs_calibration.csv",
    two_part = "agri_two_part.csv",
    composition = "agri_composition.csv",
    event = "agri_event.csv",
    dose_response = "agri_dose_response.csv",
    met = "agri_met.csv",
    scoring = "agri_scoring.csv"
  )
  p <- system.file("extdata", file, package = "bayesAgriFlow")
  if (!nzchar(p)) {
    local <- file.path("inst", "extdata", file)
    if (file.exists(local)) p <- local
  }
  if (!nzchar(p) || !file.exists(p)) .baf_stop("Teaching dataset not found: ", file)
  d <- utils::read.csv(p, stringsAsFactors = FALSE)
  char <- vapply(d, is.character, logical(1))
  d[char] <- lapply(d[char], factor)
  d
}
