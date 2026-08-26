#' Specify a completely randomized design
#' @param data A data frame.
#' @param response Response column name.
#' @param treatment Treatment column name.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1
#' bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
#' # Example 2
#' d <- bayes_teaching_data("crd"); d$treatment <- relevel(d$treatment, "Control")
#' bayes_crd(d, "yield", "treatment")
#' # Example 3
#' des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
#' bayes_design_audit(des)
bayes_crd <- function(data, response, treatment) {
  bayes_design(data, response, treatment = treatment, type = "crd")
}

#' Specify a randomized complete block design
#' @param data A data frame.
#' @param response Response column name.
#' @param treatment Treatment column name.
#' @param block Block column name.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1
#' bayes_rcbd(bayes_teaching_data("rcbd"), "yield", "cultivar", "block")
#' # Example 2
#' des <- bayes_rcbd(bayes_teaching_data("rcbd"), "yield", "cultivar", "block")
#' bayes_plan(des)
#' # Example 3
#' des <- bayes_rcbd(bayes_teaching_data("rcbd"), "yield", "cultivar", "block")
#' bayes_design_audit(des)
bayes_rcbd <- function(data, response, treatment, block) {
  bayes_design(data, response, treatment = treatment, block = block, type = "rcbd")
}

#' Specify a Latin square design
#' @param data A data frame.
#' @param response Response column name.
#' @param treatment Treatment column name.
#' @param row Row factor.
#' @param column Column factor.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1
#' bayes_latin_square(bayes_teaching_data("latin_square"), "biomass",
#'                    "treatment", "row", "column")
#' # Example 2
#' des <- bayes_latin_square(bayes_teaching_data("latin_square"), "biomass",
#'                           "treatment", "row", "column")
#' bayes_design_audit(des)
#' # Example 3
#' des <- bayes_latin_square(bayes_teaching_data("latin_square"), "biomass",
#'                           "treatment", "row", "column")
#' bayes_plan(des, goal = c("estimation", "evidence"))
bayes_latin_square <- function(data, response, treatment, row, column) {
  bayes_design(data, response, treatment = treatment, row = row,
               column = column, type = "latin_square")
}

#' Specify a qualitative factorial design
#' @param data A data frame.
#' @param response Response column name.
#' @param factors Character vector of qualitative factorial predictors.
#' @param block Optional block factor.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1
#' bayes_factorial(bayes_teaching_data("factorial"), "yield",
#'                 c("cultivar", "fertilizer"), "block")
#' # Example 2
#' des <- bayes_factorial(bayes_teaching_data("factorial"), "yield",
#'                        c("cultivar", "fertilizer"), "block")
#' bayes_design_audit(des)
#' # Example 3
#' des <- bayes_factorial(bayes_teaching_data("factorial"), "yield",
#'                        c("cultivar", "fertilizer"), "block")
#' bayes_plan(des)
bayes_factorial <- function(data, response, factors, block = NULL) {
  bayes_design(data, response, factors = factors, block = block, type = "factorial")
}

#' Specify a Gaussian split-plot design
#' @param data A data frame.
#' @param response Response column name.
#' @param block Block factor.
#' @param whole_plot Whole-plot treatment factor.
#' @param subplot Subplot treatment factor.
#' @param whole_plot_id Globally unique whole-plot experimental-unit identifier.
#' @return A `bayes_design`.
#' @export
#' @examples
#' # Example 1
#' bayes_split_plot(bayes_teaching_data("split_plot"), "yield", "block",
#'                  "irrigation", "cultivar", "whole_plot_id")
#' # Example 2
#' des <- bayes_split_plot(bayes_teaching_data("split_plot"), "yield", "block",
#'                         "irrigation", "cultivar", "whole_plot_id")
#' bayes_design_audit(des)
#' # Example 3
#' des <- bayes_split_plot(bayes_teaching_data("split_plot"), "yield", "block",
#'                         "irrigation", "cultivar", "whole_plot_id")
#' bayes_plan(des)
bayes_split_plot <- function(data, response, block, whole_plot, subplot,
                             whole_plot_id) {
  bayes_design(data, response, block = block, whole_plot = whole_plot,
               subplot = subplot, whole_plot_id = whole_plot_id,
               type = "split_plot")
}
