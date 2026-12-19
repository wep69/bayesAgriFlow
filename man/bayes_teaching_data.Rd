\name{bayes_teaching_data}
\alias{bayes_teaching_data}
\title{Load a frozen simulated agronomic teaching dataset}
\description{
These datasets were simulated for teaching, examples, and numerical validation. They are not empirical field evidence.
}
\usage{
bayes_teaching_data(name = c(
  "crd", "rcbd", "latin_square", "factorial", "split_plot", "dose",
  "ancova", "qual_quant", "mixed", "repeated", "split_split", "strip_plot",
  "glmm_count", "glmm_binomial", "heterogeneous", "nonlinear", "smooth",
  "gp", "bart", "spatial", "gxe", "multivariate", "measurement_error",
  "missing", "censored", "ordinal", "mixture", "distributional",
  "model_selection", "decision", "voi", "ccd", "ccd_multiresponse",
  "pseudoquadratic", "spatiotemporal", "st_monitoring", "uav",
  "satellite", "sensor_fusion", "rs_calibration", "two_part",
  "composition", "event", "dose_response", "met", "scoring"))
}
\arguments{
  \item{name}{One of the frozen teaching datasets.}
}
\value{
A data frame.
}
\examples{
# Example 1: completely randomized experiment
head(bayes_teaching_data("crd"))
# Example 2: repeated-measures experiment
head(bayes_teaching_data("repeated"))
# Example 3: model-selection and decision-analysis teaching data
head(bayes_teaching_data("model_selection"))
}
