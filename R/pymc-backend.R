# Optional PyMC/PyMC-BART backend. No Python package is imported at package load.

.baf_pymc_module <- function() {
  .baf_require("reticulate", "for the optional PyMC backend")
  info <- bayes_pymc_info()
  if (!isTRUE(info$pymc) || !isTRUE(info$pymc_bart)) {
    .baf_stop("PyMC and PyMC-BART are required. Use bayes_setup_pymc() to inspect status or install explicitly.")
  }
  path <- system.file("python", package = "bayesAgriFlow")
  if (!nzchar(path)) {
    local <- file.path("inst", "python")
    if (dir.exists(local)) path <- local
  }
  if (!nzchar(path) || !dir.exists(path)) .baf_stop("Internal PyMC helper module was not found.")
  reticulate::import_from_path("bayesagriflow_pymc", path = path, convert = TRUE)
}

.baf_bart_matrix <- function(design, newdata = NULL) {
  if (design$type != "bart") .baf_stop("BART matrix requested for a non-BART design.")
  if (is.null(newdata)) newdata <- design$data
  if (!is.data.frame(newdata)) .baf_stop("'newdata' must be a data frame.")
  vars <- design$roles$fixed
  miss <- setdiff(vars, names(newdata)); if (length(miss)) .baf_stop("Missing BART predictor(s): ", paste(miss, collapse = ", "))
  train <- design$data[vars]
  # Preserve training factor levels and construct a deterministic no-intercept matrix.
  for (nm in vars) {
    if (is.factor(train[[nm]])) {
      newdata[[nm]] <- factor(newdata[[nm]], levels = levels(train[[nm]]))
      if (anyNA(newdata[[nm]])) .baf_stop("Prediction data contain unseen level(s) for factor '", nm, "'.")
    }
  }
  f <- stats::as.formula(paste("~ 0 +", paste(vars, collapse = " + ")))
  X <- stats::model.matrix(f, data = newdata)
  if (!is.null(design$model_options$bart_matrix_columns)) {
    want <- design$model_options$bart_matrix_columns
    missc <- setdiff(want, colnames(X)); if (length(missc)) .baf_stop("Prediction matrix is missing BART column(s): ", paste(missc, collapse = ", "))
    extra <- setdiff(colnames(X), want); if (length(extra)) X <- X[, setdiff(colnames(X), extra), drop = FALSE]
    X <- X[, want, drop = FALSE]
  }
  storage.mode(X) <- "double"
  X
}

.baf_fit_pymc <- function(design, prior, compute, ...) {
  if (design$type != "bart") .baf_stop("The PyMC engine in version 1.0.0 is validated for BART designs; other PyMC adapters are reserved for later releases.")
  if (compute$backend != "pymc") .baf_stop("PyMC fitting requires bayes_compute(backend = 'pymc').")
  mod <- .baf_pymc_module()
  X <- .baf_bart_matrix(design)
  design$model_options$bart_matrix_columns <- colnames(X)
  y <- design$data[[design$response]]
  pyfit <- mod$fit_bart(
    X, y, design$family,
    as.integer(design$model_options$bart_trees),
    as.numeric(design$model_options$bart_alpha),
    as.numeric(design$model_options$bart_beta),
    as.character(design$model_options$bart_leaf_response),
    as.integer(compute$iter_sampling), as.integer(compute$iter_warmup),
    as.integer(compute$chains), as.integer(compute$parallel_chains),
    as.integer(compute$n_cpus), as.integer(compute$seed),
    as.numeric(compute$adapt_delta), as.integer(compute$max_treedepth)
  )
  scalar <- pyfit$scalar_draws
  if (!is.null(scalar) && length(scalar)) {
    scalar <- as.matrix(scalar)
    if (is.null(colnames(scalar))) colnames(scalar) <- as.character(pyfit$scalar_names)
  } else scalar <- matrix(numeric(), nrow = 0, ncol = 0)
  list(
    formula = stats::reformulate(design$roles$fixed, response = design$response),
    fit = pyfit$idata,
    python_fit = pyfit,
    family = design$family,
    scalar_draws = scalar,
    predictor_names = colnames(X),
    design_matrix = X,
    backend = "pymc"
  )
}
