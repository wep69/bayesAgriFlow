#' Specify an experimental design or hierarchical model structure
#'
#' Creates an explicit design object. Experimental roles, response family,
#' grouping structure, residual structure, and computationally relevant model
#' options are stored separately from the statistical backend. This separation
#' lets the same scientific design be routed to different validated engines as
#' capabilities are added in later releases.
#'
#' @param data A data frame.
#' @param response Name of the response column.
#' @param treatment Name of the treatment factor for CRD, RCBD, Latin square,
#'   ANCOVA, or qualitative-by-quantitative models.
#' @param block Name of the block factor when applicable.
#' @param row Name of the Latin-square row factor.
#' @param column Name of the Latin-square column factor.
#' @param factors Character vector of qualitative factorial predictors.
#' @param whole_plot Name of the whole-plot treatment factor.
#' @param subplot Name of the subplot treatment factor.
#' @param whole_plot_id Globally unique whole-plot experimental-unit identifier.
#' @param subsubplot Name of the sub-subplot treatment factor for split-split
#'   plots.
#' @param subplot_id Globally unique subplot experimental-unit identifier for
#'   split-split plots.
#' @param strip_row Name of the treatment randomized to row-oriented strips.
#' @param strip_column Name of the treatment randomized to column-oriented
#'   strips.
#' @param strip_row_id Identifier for row-oriented strip experimental units.
#' @param strip_column_id Identifier for column-oriented strip experimental
#'   units.
#' @param quantitative Name of a quantitative predictor for regression models.
#' @param covariate Name of a quantitative covariate for ANCOVA.
#' @param fixed Fixed-effect specification for mixed, repeated, and GLMM models.
#'   Supply a one-sided formula or a character vector of column names.
#' @param group Character vector of random-intercept grouping factors.
#' @param random_slopes Named list mapping grouping factors to random-slope
#'   predictors, for example `list(block = "dose")`.
#' @param nested Optional list of nested grouping chains such as
#'   `list(c("site", "block"))`.
#' @param crossed Optional character vector of crossed random-intercept factors.
#' @param subject Subject or experimental-unit identifier for repeated measures.
#' @param time Time variable for repeated measures.
#' @param residual_group Optional factor used to model heterogeneous residual
#'   standard deviations in Gaussian or Student-t models.
#' @param correlation Residual correlation structure. Version 1.1.0 supports
#'   `"none"` and `"ar1"` for repeated-measures models.
#' @param ar_order Autoregressive order. Version 1.1.0 uses order 1 for the
#'   repeated-measures convenience API.
#' @param trials Binomial trials column.
#' @param exposure Optional positive exposure column used as a log offset for
#'   Poisson and negative-binomial models.
#' @param family Response family. Supported values are `"gaussian"`,
#'   `"student"`, `"bernoulli"`, `"binomial"`, `"poisson"`,
#'   `"negbinomial"`, `"gamma"`, `"lognormal"`, and `"beta"`.
#' @param link Optional link override stored for the brms family constructor.
#' @param degree Polynomial degree (1 to 3) for polynomial designs.
#' @param ancova_interaction Logical; include treatment-by-covariate interaction.
#' @param type Design/model type.
#' @param future_roles Optional named list of recognized future design roles.
#'   They are stored but not silently used by version 1.3.0.
#' @return An object of class `bayes_design`.
#' @export
#' @examples
#' # Example 1: completely randomized design
#' d1 <- bayes_teaching_data("crd")
#' bayes_design(d1, "yield", treatment = "treatment", type = "crd")
#'
#' # Example 2: repeated measures with a subject-specific time slope
#' d2 <- bayes_teaching_data("repeated")
#' bayes_design(d2, "height", fixed = ~ treatment * time,
#'              subject = "plot_id", time = "time",
#'              group = "plot_id", random_slopes = list(plot_id = "time"),
#'              type = "repeated")
#'
#' # Example 3: negative-binomial mixed model
#' d3 <- bayes_teaching_data("glmm_count")
#' bayes_design(d3, "insects", fixed = ~ treatment, group = "block",
#'              family = "negbinomial", type = "glmm")
bayes_design <- function(data, response, treatment = NULL, block = NULL,
                         row = NULL, column = NULL, factors = NULL,
                         whole_plot = NULL, subplot = NULL,
                         whole_plot_id = NULL, subsubplot = NULL,
                         subplot_id = NULL, strip_row = NULL,
                         strip_column = NULL, strip_row_id = NULL,
                         strip_column_id = NULL, quantitative = NULL,
                         covariate = NULL, fixed = NULL, group = NULL,
                         random_slopes = NULL, nested = NULL, crossed = NULL,
                         subject = NULL, time = NULL, residual_group = NULL,
                         correlation = c("none", "ar1"), ar_order = 1L,
                         trials = NULL, exposure = NULL,
                         family = c("gaussian", "student", "bernoulli",
                                    "binomial", "poisson", "negbinomial",
                                    "gamma", "lognormal", "beta",
                                    "zero_inflated_negbinomial",
                                    "hurdle_negbinomial", "hurdle_gamma",
                                    "beta_binomial"),
                         link = NULL, degree = 2L,
                         ancova_interaction = FALSE,
                         type = c("crd", "rcbd", "latin_square",
                                  "factorial", "split_plot", "regression",
                                  "polynomial", "ancova", "qual_quant",
                                  "mixed", "repeated", "split_split",
                                  "strip_plot", "glmm", "nonlinear",
                                  "smooth", "gp", "bart"),
                         future_roles = list()) {
  if (!is.data.frame(data)) .baf_stop("'data' must be a data frame.")
  type <- match.arg(type)
  family <- match.arg(family)
  correlation <- match.arg(correlation)

  response <- .baf_resolve_name(data, response, "response")
  treatment <- .baf_resolve_name(data, treatment, "treatment")
  block <- .baf_resolve_name(data, block, "block")
  row <- .baf_resolve_name(data, row, "row")
  column <- .baf_resolve_name(data, column, "column")
  whole_plot <- .baf_resolve_name(data, whole_plot, "whole_plot")
  subplot <- .baf_resolve_name(data, subplot, "subplot")
  whole_plot_id <- .baf_resolve_name(data, whole_plot_id, "whole_plot_id")
  subsubplot <- .baf_resolve_name(data, subsubplot, "subsubplot")
  subplot_id <- .baf_resolve_name(data, subplot_id, "subplot_id")
  strip_row <- .baf_resolve_name(data, strip_row, "strip_row")
  strip_column <- .baf_resolve_name(data, strip_column, "strip_column")
  strip_row_id <- .baf_resolve_name(data, strip_row_id, "strip_row_id")
  strip_column_id <- .baf_resolve_name(data, strip_column_id, "strip_column_id")
  quantitative <- .baf_resolve_name(data, quantitative, "quantitative")
  covariate <- .baf_resolve_name(data, covariate, "covariate")
  subject <- .baf_resolve_name(data, subject, "subject")
  time <- .baf_resolve_name(data, time, "time")
  residual_group <- .baf_resolve_name(data, residual_group, "residual_group")
  trials <- .baf_resolve_name(data, trials, "trials")
  exposure <- .baf_resolve_name(data, exposure, "exposure")

  factors <- .baf_validate_columns(data, factors, "factors")
  group <- .baf_validate_columns(data, group, "group")
  crossed <- .baf_validate_columns(data, crossed, "crossed")
  random_slopes <- .baf_validate_random_slopes(data, random_slopes)
  nested <- .baf_validate_nested(data, nested)
  fixed_spec <- .baf_fixed_spec(data, fixed)

  required <- switch(type,
    crd = list(response, treatment),
    rcbd = list(response, treatment, block),
    latin_square = list(response, treatment, row, column),
    factorial = list(response, factors),
    split_plot = list(response, block, whole_plot, subplot, whole_plot_id),
    regression = list(response, quantitative),
    polynomial = list(response, quantitative),
    ancova = list(response, treatment, covariate),
    qual_quant = list(response, treatment, quantitative),
    mixed = list(response),
    repeated = list(response, subject, time),
    split_split = list(response, block, whole_plot, subplot, subsubplot,
                       whole_plot_id, subplot_id),
    strip_plot = list(response, block, strip_row, strip_column,
                      strip_row_id, strip_column_id),
    glmm = list(response),
    nonlinear = list(response, quantitative),
    smooth = list(response, quantitative),
    gp = list(response),
    bart = list(response)
  )
  if (any(vapply(required, is.null, logical(1))) ||
      (type == "factorial" && length(factors) < 1L)) {
    .baf_stop("Required design roles are missing for type '", type, "'.")
  }

  if (type %in% c("mixed", "glmm")) {
    grouping_count <- length(unique(c(group, crossed, unlist(nested, use.names = FALSE),
                                      names(random_slopes))))
    if (grouping_count < 1L) .baf_stop("A mixed or GLMM design requires at least one grouping factor.")
  }
  if (type %in% c("gp", "bart") && length(fixed_spec$variables) < 1L) {
    .baf_stop("A GP or BART design requires at least one predictor in 'fixed'.")
  }
  if (type == "repeated" && is.null(fixed)) {
    fixed_spec <- .baf_fixed_spec(data, time)
  }

  degree <- as.integer(degree)
  if (type == "polynomial" && (!is.finite(degree) || degree < 1L || degree > 3L)) {
    .baf_stop("Polynomial degree must be 1, 2, or 3 in version 1.3.0.")
  }
  ar_order <- as.integer(ar_order)
  if (!is.finite(ar_order) || ar_order < 1L) .baf_stop("'ar_order' must be a positive integer.")
  if (correlation == "ar1" && ar_order != 1L) {
    .baf_stop("The version 1.1.0 repeated-measures convenience API implements AR(1).")
  }
  if (correlation != "none" && type != "repeated") {
    .baf_stop("Residual autocorrelation is exposed through type = 'repeated' in version 1.3.0.")
  }
  if (!is.null(residual_group) && !family %in% c("gaussian", "student")) {
    .baf_stop("Heterogeneous residual sigma is supported for Gaussian and Student-t models in version 1.3.0.")
  }
  if (correlation == "ar1" && family != "gaussian") {
    .baf_stop("The version 1.1.0 AR(1) convenience path is restricted to Gaussian repeated-measures models.")
  }
  if (!is.null(exposure)) {
    if (!family %in% c("poisson", "negbinomial")) {
      .baf_stop("'exposure' is currently supported for Poisson and negative-binomial models.")
    }
    if (!is.numeric(data[[exposure]]) || any(data[[exposure]] <= 0, na.rm = TRUE)) {
      .baf_stop("Exposure values must be positive numeric values.")
    }
  }

  .baf_validate_family_response(data, response, family, trials = trials)

  for (nm in Filter(Negate(is.null), list(quantitative, covariate))) {
    if (!is.numeric(data[[nm]])) .baf_stop("Quantitative predictors and covariates must be numeric.")
  }
  if (!is.null(time) && correlation == "ar1" && !is.numeric(data[[time]])) {
    .baf_stop("AR(1) repeated-measures time must be numeric in version 1.3.0.")
  }
  if (type == "gp") {
    bad_gp <- fixed_spec$variables[!vapply(data[fixed_spec$variables], is.numeric, logical(1))]
    if (length(bad_gp)) .baf_stop("Gaussian-process predictors must be numeric: ", paste(bad_gp, collapse = ", "))
  }
  if (type %in% c("nonlinear", "smooth") && length(unique(data[[quantitative]])) < 5L) {
    .baf_stop("Flexible one-dimensional response models require at least five unique predictor values.")
  }

  factor_roles <- unique(Filter(Negate(is.null), c(
    treatment, block, row, column, factors, whole_plot, subplot, whole_plot_id,
    subsubplot, subplot_id, strip_row, strip_column, strip_row_id,
    strip_column_id, group, crossed, names(random_slopes),
    unlist(nested, use.names = FALSE), subject, residual_group
  )))
  factor_roles <- setdiff(factor_roles, c(quantitative, covariate, time, trials, exposure))
  for (nm in factor_roles) {
    if (!is.factor(data[[nm]])) data[[nm]] <- factor(data[[nm]])
  }

  if (length(future_roles)) {
    if (is.null(names(future_roles)) || any(!nzchar(names(future_roles)))) {
      .baf_stop("'future_roles' must be a named list.")
    }
    bad_roles <- setdiff(names(future_roles), .baf_future_roles)
    if (length(bad_roles)) .baf_stop("Unrecognized future role(s): ", paste(bad_roles, collapse = ", "))
  }

  out <- list(
    data = data,
    type = type,
    response = response,
    family = family,
    link = link,
    roles = list(
      treatment = treatment, block = block, row = row, column = column,
      factors = factors, whole_plot = whole_plot, subplot = subplot,
      whole_plot_id = whole_plot_id, subsubplot = subsubplot,
      subplot_id = subplot_id, strip_row = strip_row,
      strip_column = strip_column, strip_row_id = strip_row_id,
      strip_column_id = strip_column_id, quantitative = quantitative,
      covariate = covariate, fixed = fixed_spec$variables, group = group,
      crossed = crossed, subject = subject, time = time,
      residual_group = residual_group, trials = trials, exposure = exposure
    ),
    random_structure = list(
      random_slopes = random_slopes,
      nested = nested
    ),
    model_options = list(
      degree = degree,
      ancova_interaction = isTRUE(ancova_interaction),
      fixed_rhs = fixed_spec$rhs,
      correlation = correlation,
      ar_order = ar_order
    ),
    future_roles = future_roles,
    design_label = .baf_design_label(type),
    version = "1.3.0"
  )
  class(out) <- "bayes_design"
  out
}

#' @export
print.bayes_design <- function(x, ...) {
  cat("<bayes_design>\n")
  cat("  Type: ", x$design_label, "\n", sep = "")
  cat("  Response: ", x$response, "\n", sep = "")
  cat("  Family: ", .baf_family_label(x$family %||% "gaussian"), "\n", sep = "")
  cat("  Observations: ", nrow(x$data), "\n", sep = "")
  used <- Filter(function(v) !is.null(v) && length(v), x$roles)
  for (nm in names(used)) cat("  ", nm, ": ", paste(used[[nm]], collapse = ", "), "\n", sep = "")
  if (length(x$random_structure$random_slopes)) {
    rs <- vapply(names(x$random_structure$random_slopes), function(g) {
      paste0(g, ":[", paste(x$random_structure$random_slopes[[g]], collapse = ","), "]")
    }, character(1))
    cat("  random_slopes: ", paste(rs, collapse = "; "), "\n", sep = "")
  }
  invisible(x)
}

#' Audit an experimental design
#'
#' Checks missing values, replication, experimental-unit identifiers, hierarchy,
#' repeated-measures indexing, grouping-factor information, response-family
#' compatibility, and the specific balance rules used by the bundled teaching
#' designs. The audit never modifies observations.
#'
#' @param design A `bayes_design` object.
#' @return A `bayes_design_audit` object.
#' @export
#' @examples
#' # Example 1: CRD replication audit
#' bayes_design_audit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"))
#'
#' # Example 2: repeated-measures indexing audit
#' bayes_design_audit(bayes_repeated(
#'   bayes_teaching_data("repeated"), "height", "plot_id", "time", "treatment"))
#'
#' # Example 3: split-split-plot hierarchy audit
#' bayes_design_audit(bayes_split_split_plot(
#'   bayes_teaching_data("split_split"), "yield", "block", "irrigation",
#'   "cultivar", "bioinput", "whole_plot_id", "subplot_id"))
bayes_design_audit <- function(design) {
  if (!inherits(design, "bayes_design")) .baf_stop("'design' must be a bayes_design object.")
  d <- design$data
  checks <- list()

  role_names <- unique(c(design$response, unlist(design$roles, use.names = FALSE),
                         unlist(design$random_structure, use.names = FALSE)))
  role_names <- intersect(role_names[!is.na(role_names) & nzchar(role_names)], names(d))
  response_names <- intersect(as.character(design$response), names(d))
  checks$missing_response <- sum(vapply(d[response_names], function(x) sum(is.na(x)), integer(1)))
  checks$complete_rows <- sum(stats::complete.cases(d[, role_names, drop = FALSE]))
  checks$family <- design$family

  if (!is.null(design$roles$treatment)) {
    tt <- table(d[[design$roles$treatment]])
    checks$treatment_replication <- tt
    checks$treatment_balanced <- length(unique(as.integer(tt))) == 1L
  }
  if (!is.null(design$roles$block)) checks$block_sizes <- table(d[[design$roles$block]])

  if (design$type == "latin_square") {
    tr <- design$roles$treatment; rr <- design$roles$row; cc <- design$roles$column
    tab_r <- table(d[[rr]], d[[tr]])
    tab_c <- table(d[[cc]], d[[tr]])
    cell <- table(d[[rr]], d[[cc]])
    checks$latin_each_treatment_once_per_row <- all(tab_r == 1L)
    checks$latin_each_treatment_once_per_column <- all(tab_c == 1L)
    checks$latin_one_observation_per_cell <- all(cell == 1L)
    checks$latin_square_order <- c(rows = nlevels(d[[rr]]), columns = nlevels(d[[cc]]),
                                   treatments = nlevels(d[[tr]]))
  }

  if (design$type == "factorial") {
    fac <- design$roles$factors
    ft <- table(d[fac])
    checks$factorial_cell_counts <- ft
    checks$factorial_complete <- all(ft > 0L)
    checks$factorial_balanced <- length(unique(as.integer(ft))) == 1L
  }

  if (design$type == "split_plot") {
    b <- design$roles$block; a <- design$roles$whole_plot
    s <- design$roles$subplot; id <- design$roles$whole_plot_id
    whole <- unique(d[c(id, b, a)])
    id_count <- table(d[[id]])
    checks$whole_plot_ids_unique_to_block_and_A <- nrow(whole) == length(unique(d[[id]]))
    checks$subplots_per_whole_plot <- id_count
    checks$subplot_balanced_within_whole_plot <- length(unique(as.integer(id_count))) == 1L
    checks$each_subplot_level_once_per_whole_plot <- all(table(d[[id]], d[[s]]) == 1L)
    checks$whole_plots_per_block <- table(whole[[b]])
    checks$whole_plot_factor_per_block <- table(whole[[b]], whole[[a]])
    checks$whole_plot_factor_balanced <- all(checks$whole_plot_factor_per_block == 1L)
  }

  if (design$type == "split_split") {
    b <- design$roles$block; a <- design$roles$whole_plot
    s <- design$roles$subplot; c3 <- design$roles$subsubplot
    wid <- design$roles$whole_plot_id; sid <- design$roles$subplot_id
    whole <- unique(d[c(wid, b, a)])
    sub <- unique(d[c(sid, wid, s)])
    checks$whole_plot_ids_unique_to_block_and_A <- nrow(whole) == length(unique(d[[wid]]))
    checks$subplot_ids_unique_to_whole_plot_and_B <- nrow(sub) == length(unique(d[[sid]]))
    checks$each_subsubplot_level_once_per_subplot <- all(table(d[[sid]], d[[c3]]) == 1L)
    checks$subsubplots_per_subplot <- table(d[[sid]])
    checks$split_split_balanced <- length(unique(as.integer(checks$subsubplots_per_subplot))) == 1L
  }

  if (design$type == "strip_plot") {
    b <- design$roles$block; a <- design$roles$strip_row; c2 <- design$roles$strip_column
    rid <- design$roles$strip_row_id; cid <- design$roles$strip_column_id
    rmap <- unique(d[c(rid, b, a)])
    cmap <- unique(d[c(cid, b, c2)])
    checks$row_strip_ids_unique_to_block_and_treatment <- nrow(rmap) == length(unique(d[[rid]]))
    checks$column_strip_ids_unique_to_block_and_treatment <- nrow(cmap) == length(unique(d[[cid]]))
    checks$one_intersection_per_strip_pair <- all(table(d[[rid]], d[[cid]]) <= 1L)
    checks$row_treatments_per_block <- table(rmap[[b]], rmap[[a]])
    checks$column_treatments_per_block <- table(cmap[[b]], cmap[[c2]])
    checks$strip_plot_complete <- all(checks$row_treatments_per_block == 1L) &&
      all(checks$column_treatments_per_block == 1L)
  }

  grouping <- unique(c(design$roles$group, design$roles$crossed,
                       unlist(design$random_structure$nested, use.names = FALSE),
                       names(design$random_structure$random_slopes)))
  grouping <- grouping[nzchar(grouping)]
  if (length(grouping)) {
    checks$group_levels <- vapply(grouping, function(g) nlevels(factor(d[[g]])), integer(1))
    checks$group_observations <- lapply(grouping, function(g) table(d[[g]]))
    names(checks$group_observations) <- grouping
    checks$all_grouping_factors_have_multiple_levels <- all(checks$group_levels >= 2L)
  }

  if (design$type == "repeated") {
    s <- design$roles$subject; tm <- design$roles$time
    key <- paste(d[[s]], d[[tm]], sep = "\r")
    checks$subject_time_unique <- !anyDuplicated(key)
    checks$observations_per_subject <- table(d[[s]])
    checks$time_points_per_subject <- tapply(d[[tm]], d[[s]], function(x) length(unique(x)))
    checks$at_least_two_times_per_subject <- all(checks$time_points_per_subject >= 2L)
    checks$correlation <- design$model_options$correlation
  }

  if (!is.null(design$roles$residual_group)) {
    checks$residual_groups <- table(d[[design$roles$residual_group]])
    checks$at_least_two_residual_groups <- length(checks$residual_groups) >= 2L
  }

  if (design$type %in% c("nonlinear", "smooth")) {
    x <- design$roles$quantitative
    checks$unique_quantitative_values <- length(unique(d[[x]]))
    checks$enough_unique_quantitative_values <- checks$unique_quantitative_values >= 5L
  }
  if (design$type == "gp") {
    px <- design$roles$fixed
    checks$gp_predictors_numeric <- all(vapply(d[px], is.numeric, logical(1)))
    checks$gp_unique_predictor_rows <- nrow(unique(d[px]))
    checks$enough_gp_locations <- checks$gp_unique_predictor_rows >= 5L
  }
  if (design$type == "bart") {
    px <- design$roles$fixed
    checks$bart_predictor_count <- length(px)
    checks$bart_complete_predictors <- all(stats::complete.cases(d[px]))
    checks$bart_response_complete <- all(!is.na(d[[design$response]]))
  }
  if (design$type == "spatial") {
    xy <- c(design$roles$x_coord, design$roles$y_coord)
    checks$spatial_coordinates_numeric <- all(vapply(d[xy], is.numeric, logical(1)))
    checks$spatial_unique_locations <- nrow(unique(d[xy]))
    checks$enough_spatial_locations <- checks$spatial_unique_locations >= 10L
  }
  if (design$type == "spatiotemporal") {
    xy <- c(design$roles$x_coord, design$roles$y_coord); tm <- design$roles$time; sb <- design$roles$subject
    checks$spatiotemporal_coordinates_numeric <- all(vapply(d[xy], is.numeric, logical(1)))
    checks$spatiotemporal_time_numeric <- is.numeric(d[[tm]])
    checks$spatiotemporal_unique_locations <- nrow(unique(d[xy]))
    checks$spatiotemporal_unique_times <- length(unique(d[[tm]]))
    checks$enough_spatiotemporal_locations <- checks$spatiotemporal_unique_locations >= 5L
    checks$enough_spatiotemporal_times <- checks$spatiotemporal_unique_times >= 3L
    if (!is.null(sb)) {
      key <- paste(d[[sb]], d[[tm]], sep="\r")
      checks$spatiotemporal_subject_time_unique <- !anyDuplicated(key)
      checks$spatiotemporal_times_per_subject <- tapply(d[[tm]], d[[sb]], function(x) length(unique(x)))
    }
  }
  if (design$type == "remote_sensing") {
    px <- design$roles$predictors
    checks$remote_sensing_predictors_numeric <- all(vapply(d[px],is.numeric,logical(1)))
    checks$remote_sensing_predictor_count <- length(px)
    if (isTRUE(design$model_options$spatial)) {
      xy<-c(design$roles$x_coord,design$roles$y_coord); checks$remote_sensing_coordinates_numeric<-all(vapply(d[xy],is.numeric,logical(1)))
      checks$remote_sensing_unique_locations<-nrow(unique(d[xy])); checks$enough_remote_sensing_locations<-checks$remote_sensing_unique_locations>=5L
    }
    if ((design$model_options$temporal %||% "none") != "none") {
      tm<-design$roles$time; checks$remote_sensing_time_numeric<-is.numeric(d[[tm]]); checks$remote_sensing_unique_times<-length(unique(d[[tm]])); checks$enough_remote_sensing_times<-checks$remote_sensing_unique_times>=3L
    }
    if (length(design$roles$measurement_predictors)) {
      sdc<-unname(design$roles$measurement_sd); checks$remote_sensing_measurement_sd_positive<-all(vapply(d[sdc],function(x) all(is.finite(x)&x>0),logical(1)))
    }
  }
  if (design$type == "gxe") {
    g <- design$roles$genotype; e <- design$roles$environment
    tab <- table(d[[g]], d[[e]])
    checks$gxe_cell_counts <- tab
    checks$all_genotypes_observed <- all(rowSums(tab) > 0)
    checks$all_environments_observed <- all(colSums(tab) > 0)
    checks$gxe_complete_cells <- all(tab > 0)
  }
  if (design$type == "multivariate") {
    checks$multivariate_response_count <- length(design$response)
    checks$multivariate_complete_responses <- all(stats::complete.cases(d[design$response]))
    checks$multivariate_at_least_two_responses <- length(design$response) >= 2L
  }
  if (design$type == "measurement_error") {
    sdv <- d[[design$roles$measurement_sd]]
    checks$measurement_sd_positive <- all(is.finite(sdv) & sdv > 0)
    checks$measured_predictor_complete <- all(!is.na(d[[design$roles$measured_predictor]]))
  }
  if (design$type == "missing") {
    imp <- design$roles$impute
    checks$imputation_variables_have_observed_values <- all(vapply(d[imp], function(x) any(!is.na(x)), logical(1)))
    checks$imputation_variables_numeric <- all(vapply(d[imp], is.numeric, logical(1)))
  }
  if (design$type == "censored") {
    cc <- as.character(d[[design$roles$censor]])
    checks$censoring_codes_valid <- all(cc %in% c("left","none","right","interval"))
    checks$censoring_counts <- table(cc)
  }
  if (design$type == "ordinal") {
    yy <- d[[design$response]]
    checks$ordinal_response_ordered <- is.ordered(yy)
    checks$ordinal_category_count <- nlevels(yy)
    checks$ordinal_has_at_least_three_categories <- nlevels(yy) >= 3L
  }
  if (design$type == "mixture") {
    checks$mixture_components <- design$model_options$mixture_components
    checks$mixture_component_count <- length(design$model_options$mixture_components)
    checks$mixture_at_least_two_components <- checks$mixture_component_count >= 2L
  }
  if (design$type == "distributional") {
    checks$distributional_parameters <- names(design$model_options$distributional_rhs)
    checks$distributional_parameter_count <- length(checks$distributional_parameters)
    checks$distributional_has_parameter_model <- checks$distributional_parameter_count >= 1L
  }

  failures <- character()
  if (design$type %in% c("rsm", "rsm_pseudo")) {
    model <- design$model_options$rsm_model %||% if (design$type == "rsm_pseudo") "pseudoquadratic" else "second_order"
    factors <- design$model_options$rsm_factors %||% design$roles$factors
    powers <- design$model_options$rsm_powers %||% 0.5
    ra <- bayes_rsm_audit(design, model = model, powers = powers)
    checks$rsm_estimable <- isTRUE(ra$estimable)
    checks$rsm_rank <- ra$rank
    checks$rsm_n_terms <- ra$n_terms
    checks$rsm_condition_number_scaled <- ra$condition_number_scaled
    checks$rsm_integrated_prediction_variance <- ra$integrated_prediction_variance
    checks$rsm_max_prediction_variance <- ra$max_prediction_variance
    checks$rsm_factor_count <- length(factors)
  }

  logical_checks <- unlist(checks[vapply(checks, is.logical, logical(1))])
  if (length(logical_checks)) failures <- names(logical_checks)[!logical_checks]
  if (checks$missing_response > 0L && !(design$type == "missing" && isTRUE(design$model_options$impute_response))) {
    failures <- c(failures, "missing_response")
  }

  out <- list(
    design = design,
    checks = checks,
    failures = unique(failures),
    status = if (length(failures)) "WARNING" else "PASS"
  )
  class(out) <- "bayes_design_audit"
  out
}

#' @export
print.bayes_design_audit <- function(x, ...) {
  cat("<bayes_design_audit>\n")
  cat("  Design: ", x$design$design_label, "\n", sep = "")
  cat("  Status: ", x$status, "\n", sep = "")
  if (length(x$failures)) cat("  Flagged: ", paste(x$failures, collapse = ", "), "\n", sep = "")
  invisible(x)
}

#' Create an auditable analysis plan
#'
#' @param design A `bayes_design`.
#' @param engine Requested engine: `"auto"`, `"native"`, `"bayesfactor"`,
#'   `"brms"`, or `"pymc"`.
#' @param goal Character vector containing any of `"estimation"`, `"evidence"`,
#'   `"prediction"`, and `"decision"`.
#' @return A `bayes_plan` object.
#' @export
#' @examples
#' # Example 1: default CRD plan
#' bayes_plan(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"))
#'
#' # Example 2: repeated measures route to brms
#' bayes_plan(bayes_repeated(
#'   bayes_teaching_data("repeated"), "height", "plot_id", "time", "treatment"))
#'
#' # Example 3: non-Gaussian GLMM route
#' bayes_plan(bayes_glmm(
#'   bayes_teaching_data("glmm_count"), "insects", ~ treatment, "block",
#'   family = "negbinomial"))
bayes_plan <- function(design, engine = c("auto", "native", "bayesfactor", "brms", "pymc"),
                       goal = c("estimation", "prediction")) {
  if (!inherits(design, "bayes_design")) .baf_stop("'design' must be a bayes_design object.")
  engine <- match.arg(engine)
  audit <- bayes_design_audit(design)
  caps <- bayes_capabilities()
  eligible <- caps[caps$design == design$type & caps$status %in% c("supported", "supported_optional"), , drop = FALSE]

  chosen <- engine
  reason <- "Explicit engine requested."
  complex_types <- c("split_plot", "mixed", "repeated", "split_split", "strip_plot", "glmm",
                     "nonlinear", "smooth", "gp", "spatial", "spatiotemporal", "remote_sensing", "gxe", "multivariate",
                     "measurement_error", "missing", "censored", "ordinal", "mixture", "distributional")
  needs_brms <- design$type %in% complex_types || design$family != "gaussian" ||
    !is.null(design$roles$residual_group) || length(design$random_structure$random_slopes) > 0L ||
    length(design$random_structure$nested) > 0L || length(design$roles$crossed) > 0L

  if (engine == "auto") {
    if (design$type == "bart") {
      chosen <- "pymc"
      reason <- paste(
        "Bayesian additive regression trees are implemented through the optional",
        "PyMC/PyMC-BART backend in version 1.3.0."
      )
    } else if (needs_brms) {
      chosen <- "brms"
      reason <- paste(
        "The requested response family, residual structure, or hierarchical design",
        "requires the brms/Stan path in version 1.3.0."
      )
    } else {
      chosen <- "native"
      reason <- "A Gaussian fixed-design teaching model can use the dependency-light conjugate engine."
    }
  }

  compatible <- chosen %in% eligible$engine
  if (!compatible) .baf_stop("Engine '", chosen, "' is not supported for design '", design$type, "' in version 1.3.0.")

  out <- list(
    design = design,
    audit = audit,
    requested_engine = engine,
    chosen_engine = chosen,
    selection_reason = reason,
    goal = unique(goal),
    eligible_engines = eligible
  )
  class(out) <- "bayes_plan"
  out
}

#' @export
print.bayes_plan <- function(x, ...) {
  cat("<bayes_plan>\n")
  cat("  Design: ", x$design$design_label, "\n", sep = "")
  cat("  Audit: ", x$audit$status, "\n", sep = "")
  cat("  Engine: ", x$chosen_engine, "\n", sep = "")
  cat("  Reason: ", x$selection_reason, "\n", sep = "")
  cat("  Goals: ", paste(x$goal, collapse = ", "), "\n", sep = "")
  invisible(x)
}
