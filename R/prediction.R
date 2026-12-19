#' Posterior predictions on the response scale
#'
#' Provides a common prediction interface for native, brms-backed, and optional
#' PyMC-BART models. For generalized models, `type = "mean"` returns expected
#' responses on the response scale rather than link-scale coefficients.
#'
#' @param fit A posterior-estimation `bayes_fit`.
#' @param newdata Optional prediction data. Defaults to the fitted data.
#' @param type `"mean"` for posterior expected responses or `"predictive"` for
#'   posterior predictive observations.
#' @param level Credible interval mass.
#' @param re_formula Group-level effects specification passed to brms. The
#'   default `NA` returns population-level predictions.
#' @param ndraws Optional number of draws retained from a brms posterior.
#' @param seed Random seed for native posterior predictive simulation.
#' @param response Optional response name for multivariate brms models.
#' @return A list with a row-wise summary and the prediction-draw matrix.
#' @export
#' @examples
#' # Example 1: fitted CRD posterior means
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"), draws = 500)
#' head(bayes_predict(f)$summary)
#'
#' # Example 2: predictions at nitrogen values from a polynomial model
#' d <- bayes_teaching_data("dose")
#' fp <- bayes_fit(bayes_polynomial(d, "yield", "nitrogen", 2), draws = 500)
#' bayes_predict(fp, data.frame(nitrogen = c(0, 100, 200)))$summary
#'
#' # Example 3: response-scale predictions from a local GLMM fit
#' if (FALSE) bayes_predict(glmm_fit, type = "mean")
# Recreate internal spatiotemporal columns in prediction data. The design
# stores a consecutive time index for the brms AR(1) term; user-supplied
# newdata naturally lacks it, which used to abort bayes_st_forecast() and
# any bayes_predict() call on new spatiotemporal data. Unseen (future)
# times extend the index by the fitted time spacing.
.baf_st_prepare_newdata <- function(design, newdata) {
  if (!identical(design$type, "spatiotemporal")) return(newdata)
  z <- design$roles
  if (!is.null(z$time_index) && !z$time_index %in% names(newdata) &&
      !is.null(z$time) && z$time %in% names(newdata)) {
    fitted_times <- sort(unique(design$data[[z$time]]))
    spacing <- if (length(fitted_times) > 1L) stats::median(diff(fitted_times)) else 1
    if (!is.finite(spacing) || spacing <= 0) spacing <- 1
    idx <- match(newdata[[z$time]], fitted_times)
    unseen <- is.na(idx)
    if (any(unseen)) {
      idx[unseen] <- length(fitted_times) +
        pmax(1L, as.integer(round((newdata[[z$time]][unseen] -
                                     max(fitted_times)) / spacing)))
    }
    newdata[[z$time_index]] <- as.integer(idx)
  }
  if (!is.null(z$subject) && identical(z$subject, ".baf_st_series") &&
      !z$subject %in% names(newdata)) {
    newdata[[z$subject]] <- factor("series_1")
  }
  newdata
}

bayes_predict <- function(fit, newdata = NULL, type = c("mean", "predictive"),
                          level = 0.95, re_formula = NA, ndraws = NULL,
                          seed = 20260824, response = NULL) {
  if (!inherits(fit, "bayes_fit")) .baf_stop("'fit' must be a bayes_fit.")
  if (fit$engine == "bayesfactor") .baf_stop("Prediction requires a posterior-estimation engine.")
  type <- match.arg(type)
  if (!is.finite(level) || level <= 0 || level >= 1) .baf_stop("'level' must lie between 0 and 1.")
  if (is.null(newdata)) newdata <- fit$design$data
  if (!is.data.frame(newdata)) .baf_stop("'newdata' must be a data frame.")
  if (fit$design$type %in% c("rsm", "rsm_pseudo")) {
    newdata <- .baf_rsm_prepare_newdata(fit$design, newdata)
  }
  newdata <- .baf_st_prepare_newdata(fit$design, newdata)

  if (fit$engine == "native") {
    tt <- stats::delete.response(stats::terms(fit$backend_fit$formula))
    X <- stats::model.matrix(tt, data = newdata, contrasts.arg = fit$backend_fit$contrasts)
    B <- fit$backend_fit$coefficient_draws
    miss <- setdiff(colnames(B), colnames(X))
    if (length(miss)) .baf_stop("Prediction matrix is missing coefficient columns: ", paste(miss, collapse = ", "))
    X <- X[, colnames(B), drop = FALSE]
    draws <- B %*% t(X)
    if (type == "predictive") {
      set.seed(seed)
      sig <- fit$backend_fit$sigma_draws
      eps <- matrix(stats::rnorm(nrow(draws) * ncol(draws)), nrow(draws), ncol(draws))
      draws <- draws + eps * sig
    }
  } else if (fit$engine == "pymc") {
    if (fit$design$type != "bart") .baf_stop("PyMC prediction is currently implemented for BART fits.")
    X <- .baf_bart_matrix(fit$design, newdata = newdata)
    want <- fit$backend_fit$predictor_names
    missc <- setdiff(want, colnames(X))
    if (length(missc)) .baf_stop("Prediction matrix is missing BART column(s): ", paste(missc, collapse = ", "))
    extra <- setdiff(colnames(X), want)
    if (length(extra)) X <- X[, setdiff(colnames(X), extra), drop = FALSE]
    X <- X[, want, drop = FALSE]
    mod <- .baf_pymc_module()
    pred <- mod$predict_bart(fit$backend_fit$python_fit, X, type, as.integer(seed))
    draws <- as.matrix(pred$draws)
    if (!is.null(ndraws)) {
      ndraws <- as.integer(ndraws)
      if (ndraws < 2L) .baf_stop("'ndraws' must be at least 2.")
      if (nrow(draws) > ndraws) draws <- draws[seq_len(ndraws), , drop = FALSE]
    }
  } else {
    .baf_require("brms", "for posterior prediction")
    # brms strips non-alphanumeric characters from multivariate response
    # labels; the cleaned name must be used in 'resp'.
    # Fixed during local runtime validation 2026-08-25.
    resp_brms <- if (is.null(response)) NULL else gsub("[^a-zA-Z0-9]", "", as.character(response))
    if (type == "mean") {
      draws <- brms::posterior_epred(fit$backend_fit$fit, newdata = newdata,
                                     re_formula = re_formula, allow_new_levels = TRUE,
                                     resp = resp_brms)
    } else {
      draws <- brms::posterior_predict(fit$backend_fit$fit, newdata = newdata,
                                       re_formula = re_formula, allow_new_levels = TRUE,
                                       resp = resp_brms)
    }
    if (!is.null(ndraws)) {
      ndraws <- as.integer(ndraws)
      if (ndraws < 2L) .baf_stop("'ndraws' must be at least 2.")
      if (nrow(draws) > ndraws) draws <- draws[seq_len(ndraws), , drop = FALSE]
    }
  }

  alpha <- (1 - level) / 2
  if (length(dim(draws)) == 2L) {
    sm <- lapply(seq_len(ncol(draws)), function(j) {
      q <- stats::quantile(draws[, j], c(alpha, 0.5, 1 - alpha), names = FALSE)
      data.frame(row = j, mean = mean(draws[, j]), median = q[2], lower = q[1], upper = q[3], stringsAsFactors = FALSE)
    })
    sm <- do.call(rbind, sm)
  } else if (length(dim(draws)) == 3L) {
    dn <- dimnames(draws)[[3]]; if (is.null(dn)) dn <- paste0("dimension_", seq_len(dim(draws)[3]))
    sm <- list(); kk <- 1L
    for (j in seq_len(dim(draws)[2])) for (h in seq_len(dim(draws)[3])) {
      x <- draws[,j,h]; q <- stats::quantile(x, c(alpha,.5,1-alpha), names=FALSE)
      sm[[kk]] <- data.frame(row=j, response_or_category=dn[h], mean=mean(x), median=q[2], lower=q[1], upper=q[3], stringsAsFactors=FALSE); kk<-kk+1L
    }
    sm <- do.call(rbind,sm)
  } else .baf_stop("Unsupported posterior prediction array shape.")
  rownames(sm) <- NULL
  list(summary = sm, draws = draws, newdata = newdata, type = type, response = response, credible_mass = level)
}
