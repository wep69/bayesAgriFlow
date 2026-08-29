# Spatiotemporal models introduced in 1.2.0 -----------------------------------

#' Specify a Bayesian spatiotemporal agricultural model
#'
#' Combines a two-dimensional Gaussian process with an explicit temporal
#' component. The default `temporal = "ar1"` compiles a brms model containing
#' a spatial Gaussian-process term and a within-series AR(1) term. Fixed,
#' factor-time, and no-temporal alternatives are available for sensitivity
#' analysis. This constructor never fits a model.
#'
#' @param data A data frame.
#' @param response Continuous response column.
#' @param x_coord,y_coord Numeric spatial-coordinate columns.
#' @param time Numeric or ordered time column.
#' @param fixed Optional one-sided fixed-effects formula or character vector.
#' @param subject Optional series/plot identifier for temporal dependence. If
#'   omitted with `temporal = "ar1"`, all observations belong to one series.
#' @param block Optional block factor.
#' @param group Optional additional random-intercept grouping factors.
#' @param family Gaussian or Student-t response family.
#' @param spatial_cov Gaussian-process covariance kernel used by brms.
#' @param temporal Temporal representation: AR(1), factor-time, linear time, or none.
#' @param k Optional approximate GP basis size.
#' @param scale Scale spatial coordinates inside the Gaussian-process term.
#' @param ar_order Autoregressive order. Version 1.2.0 validates order 1.
#' @return A `bayes_design` of type `spatiotemporal`.
#' @export
#' @examples
#' d <- bayes_teaching_data("spatiotemporal")
#' bayes_spatiotemporal(d, "yield", "x", "y", "day", ~ treatment, subject = "plot_id")
#' bayes_spatiotemporal(d, "yield", "x", "y", "day", ~ treatment, temporal = "factor")
#' bayes_plan(bayes_spatiotemporal(d, "yield", "x", "y", "day", temporal = "linear"))
bayes_spatiotemporal <- function(data, response, x_coord, y_coord, time,
                                 fixed = NULL, subject = NULL, block = NULL,
                                 group = NULL,
                                 family = c("gaussian", "student"),
                                 spatial_cov = c("exp_quad", "matern32", "matern52", "exponential"),
                                 temporal = c("ar1", "factor", "linear", "none"),
                                 k = NULL, scale = TRUE, ar_order = 1L) {
  family <- match.arg(family); spatial_cov <- match.arg(spatial_cov); temporal <- match.arg(temporal)
  response <- .baf_resolve_name(data, response, "response")
  x_coord <- .baf_resolve_name(data, x_coord, "x_coord")
  y_coord <- .baf_resolve_name(data, y_coord, "y_coord")
  time <- .baf_resolve_name(data, time, "time")
  subject <- .baf_resolve_name(data, subject, "subject")
  block <- .baf_resolve_name(data, block, "block")
  group <- .baf_validate_columns(data, group, "group")
  if (!is.numeric(data[[x_coord]]) || !is.numeric(data[[y_coord]])) .baf_stop("Spatial coordinates must be numeric.")
  if (!is.numeric(data[[time]])) .baf_stop("'time' must be numeric for spatiotemporal modeling.")
  if (any(!is.finite(data[[x_coord]])) || any(!is.finite(data[[y_coord]])) || any(!is.finite(data[[time]]))) .baf_stop("Coordinates and time must be finite.")
  if (temporal == "ar1" && as.integer(ar_order) != 1L) .baf_stop("The validated spatiotemporal route exposes AR(1); use ar_order = 1.")
  .baf_validate_family_response(data, response, family)
  fx <- .baf_fixed_spec(data, fixed)
  data <- as.data.frame(data)
  data$.baf_st_time_index <- match(data[[time]], sort(unique(data[[time]])))
  if (temporal == "ar1" && is.null(subject)) {
    data$.baf_st_series <- factor("series_1")
    subject <- ".baf_st_series"
  }
  data <- .baf_factorize(data, unique(c(subject, block, group)))
  groups <- unique(c(block, group)); groups <- groups[!is.na(groups) & nzchar(groups)]
  .baf_new_design05(data, "spatiotemporal", response, family,
    roles = list(fixed = fx$variables, group = groups, block = block,
                 subject = subject, time = time, time_index = ".baf_st_time_index", x_coord = x_coord, y_coord = y_coord),
    model_options = list(fixed_rhs = fx$rhs, spatial_cov = spatial_cov,
                         spatial_k = if (is.null(k)) NULL else as.integer(k),
                         spatial_scale = isTRUE(scale), temporal = temporal,
                         ar_order = 1L))
}

#' Build a separable space-time covariance matrix
#'
#' Constructs `Sigma = spatial_sd^2 * C_space * C_time + nugget^2 I` for
#' numeric coordinates and times. This utility is independent of brms and is
#' useful for design studies, simulation, and teaching.
#'
#' @param data A data frame or `bayes_design`.
#' @param x_coord,y_coord,time Column names; inferred from a spatiotemporal design.
#' @param spatial_range Positive spatial range/length-scale.
#' @param temporal_rho AR(1) correlation in (-1,1).
#' @param spatial_sd Marginal process standard deviation.
#' @param nugget Independent standard deviation.
#' @param kernel Exponential, squared-exponential, or Matérn 3/2 correlation.
#' @param time_scale Positive time-step scaling.
#' @return A positive semidefinite covariance matrix up to numerical precision.
#' @export
#' @examples
#' d <- bayes_teaching_data("spatiotemporal")
#' S <- bayes_st_covariance(d, "x", "y", "day", spatial_range = 2, temporal_rho = .7)
#' dim(S)
#' range(diag(bayes_st_covariance(d, "x", "y", "day", 1.5, .4, nugget = .2)))
bayes_st_covariance <- function(data, x_coord = NULL, y_coord = NULL, time = NULL,
                                spatial_range = 1, temporal_rho = 0.5,
                                spatial_sd = 1, nugget = 0,
                                kernel = c("exponential", "exp_quad", "matern32"),
                                time_scale = 1) {
  kernel <- match.arg(kernel)
  if (inherits(data, "bayes_design")) {
    if (data$type != "spatiotemporal") .baf_stop("A design input must have type 'spatiotemporal'.")
    x_coord <- x_coord %||% data$roles$x_coord; y_coord <- y_coord %||% data$roles$y_coord; time <- time %||% data$roles$time; data <- data$data
  }
  if (!is.data.frame(data)) .baf_stop("'data' must be a data frame or spatiotemporal bayes_design.")
  x_coord <- .baf_resolve_name(data, x_coord, "x_coord"); y_coord <- .baf_resolve_name(data, y_coord, "y_coord"); time <- .baf_resolve_name(data, time, "time")
  if (!all(vapply(data[c(x_coord,y_coord,time)], is.numeric, logical(1)))) .baf_stop("Coordinates and time must be numeric.")
  if (!is.finite(spatial_range) || spatial_range <= 0 || !is.finite(time_scale) || time_scale <= 0) .baf_stop("Ranges/scales must be positive.")
  if (!is.finite(temporal_rho) || abs(temporal_rho) >= 1) .baf_stop("'temporal_rho' must lie strictly between -1 and 1.")
  if (!is.finite(spatial_sd) || spatial_sd < 0 || !is.finite(nugget) || nugget < 0) .baf_stop("Standard deviations must be non-negative.")
  xy <- as.matrix(data[c(x_coord,y_coord)]); ds <- as.matrix(stats::dist(xy)); dt <- abs(outer(data[[time]], data[[time]], "-")) / time_scale
  Cs <- switch(kernel,
    exponential = exp(-ds / spatial_range),
    exp_quad = exp(-0.5 * (ds / spatial_range)^2),
    matern32 = {q <- sqrt(3) * ds / spatial_range; (1 + q) * exp(-q)})
  Ct <- temporal_rho ^ dt
  S <- spatial_sd^2 * Cs * Ct
  diag(S) <- diag(S) + nugget^2
  S
}

#' Summarize posterior spatiotemporal process parameters
#' @param fit A brms-backed spatiotemporal `bayes_fit`.
#' @param level Credible interval mass.
#' @return A data frame of GP and AR parameters available in the posterior.
#' @export
#' @examples
#' d <- bayes_teaching_data("spatiotemporal")
#' bayes_plan(bayes_spatiotemporal(d, "yield", "x", "y", "day", subject="plot_id"))
#' if (FALSE) bayes_st_parameters(st_fit)
#' if (FALSE) bayes_st_parameters(st_fit, level = .90)
bayes_st_parameters <- function(fit, level = 0.95) {
  if (!inherits(fit, "bayes_fit") || fit$engine != "brms" || fit$design$type != "spatiotemporal") .baf_stop("'fit' must be a brms-backed spatiotemporal bayes_fit.")
  dr <- .baf_parameter_draws(fit)
  keep <- grepl("(^|_)sdgp|(^|_)lscale|(^|_)ar", colnames(dr))
  if (!any(keep)) .baf_stop("No GP/AR process parameters were found.")
  .baf_summarize_parameter_matrix(dr[,keep,drop=FALSE], level)
}

#' Predict a spatiotemporal response surface
#' @param fit A fitted spatiotemporal `bayes_fit`.
#' @param newdata Prediction data with required spatial/time variables.
#' @param type Posterior mean or predictive observations.
#' @param level Credible interval mass.
#' @param ndraws Optional retained posterior draws.
#' @return The standard `bayes_predict()` result.
#' @export
#' @examples
#' d <- bayes_teaching_data("spatiotemporal")
#' des <- bayes_spatiotemporal(d, "yield", "x", "y", "day", subject="plot_id")
#' if (FALSE) bayes_st_predict(st_fit, d[1:6,])
#' if (FALSE) bayes_st_predict(st_fit, d[1:6,], type="predictive", ndraws=500)
bayes_st_predict <- function(fit, newdata = NULL, type = c("mean","predictive"), level = 0.95, ndraws = NULL) {
  if (!inherits(fit,"bayes_fit") || fit$design$type != "spatiotemporal") .baf_stop("'fit' must be a fitted spatiotemporal bayes_fit.")
  bayes_predict(fit, newdata = newdata, type = match.arg(type), level = level, ndraws = ndraws)
}

#' Forecast at future spatiotemporal observation times
#' @param fit A fitted spatiotemporal `bayes_fit`.
#' @param newdata Data frame containing future time values and spatial coordinates.
#' @param allow_interpolation Allow times that are not strictly after the fitted maximum.
#' @param level Credible interval mass.
#' @param ndraws Optional retained posterior draws.
#' @return A posterior mean forecast result.
#' @export
#' @examples
#' d <- bayes_teaching_data("spatiotemporal")
#' if (FALSE) bayes_st_forecast(st_fit, transform(d[1:4,], day=max(d$day)+7))
#' if (FALSE) bayes_st_forecast(st_fit, d[1:4,], allow_interpolation=TRUE)
#' if (FALSE) bayes_st_forecast(st_fit, transform(d[1:4,], day=max(d$day)+14), ndraws=500)
bayes_st_forecast <- function(fit, newdata, allow_interpolation = FALSE, level = 0.95, ndraws = NULL) {
  if (!inherits(fit,"bayes_fit") || fit$design$type != "spatiotemporal") .baf_stop("'fit' must be a fitted spatiotemporal bayes_fit.")
  if (!is.data.frame(newdata)) .baf_stop("'newdata' must be a data frame.")
  tm <- fit$design$roles$time
  if (!tm %in% names(newdata)) .baf_stop("Future data must contain time column '",tm,"'.")
  if (!isTRUE(allow_interpolation) && any(newdata[[tm]] <= max(fit$design$data[[tm]],na.rm=TRUE))) .baf_stop("Forecast times must exceed the fitted maximum unless allow_interpolation = TRUE.")
  bayes_predict(fit,newdata=newdata,type="mean",level=level,ndraws=ndraws)
}

#' Compute posterior exceedance probabilities over space and time
#' @param fit A fitted spatiotemporal `bayes_fit`.
#' @param threshold Scientific threshold on the response scale.
#' @param newdata Optional prediction grid.
#' @param direction Probability above or below the threshold.
#' @param ndraws Optional retained posterior draws.
#' @return A data frame with prediction rows and exceedance probabilities.
#' @export
#' @examples
#' d <- bayes_teaching_data("spatiotemporal")
#' if (FALSE) head(bayes_st_exceedance(st_fit, threshold=6))
#' if (FALSE) head(bayes_st_exceedance(st_fit, threshold=4, direction="below"))
#' if (FALSE) bayes_st_exceedance(st_fit, threshold=5, newdata=d[1:10,], ndraws=500)
bayes_st_exceedance <- function(fit, threshold, newdata = NULL, direction = c("above","below"), ndraws = NULL) {
  direction <- match.arg(direction)
  if (!is.finite(threshold)) .baf_stop("'threshold' must be finite.")
  pr <- bayes_st_predict(fit,newdata=newdata,type="mean",ndraws=ndraws)
  P <- if (direction=="above") colMeans(pr$draws > threshold) else colMeans(pr$draws < threshold)
  out <- pr$newdata; out$threshold <- threshold; out$direction <- direction; out$probability <- as.numeric(P); out
}

#' Compute posterior change probabilities between two times
#' @param fit A fitted spatiotemporal `bayes_fit`.
#' @param newdata Prediction data containing both requested times.
#' @param baseline_time,comparison_time Two numeric time values.
#' @param pair_by Columns that identify matched spatial units; defaults to x/y coordinates.
#' @param threshold Minimum change defining a scientifically relevant increase.
#' @param ndraws Optional retained posterior draws.
#' @return A data frame containing posterior mean change, credible limits, and probability of change exceeding the threshold.
#' @export
#' @examples
#' d <- bayes_teaching_data("spatiotemporal")
#' if (FALSE) bayes_st_change(st_fit, d, min(d$day), max(d$day))
#' if (FALSE) bayes_st_change(st_fit, d, min(d$day), max(d$day), threshold=.5)
#' if (FALSE) bayes_st_change(st_fit, d, min(d$day), max(d$day), pair_by=c("x","y"), ndraws=500)
bayes_st_change <- function(fit, newdata, baseline_time, comparison_time, pair_by = NULL, threshold = 0, ndraws = NULL) {
  if (!inherits(fit,"bayes_fit") || fit$design$type != "spatiotemporal") .baf_stop("'fit' must be a fitted spatiotemporal bayes_fit.")
  if (!is.data.frame(newdata)) .baf_stop("'newdata' must be a data frame.")
  tm <- fit$design$roles$time; pair_by <- pair_by %||% c(fit$design$roles$x_coord,fit$design$roles$y_coord)
  pair_by <- .baf_validate_columns(newdata,pair_by,"pair_by",allow_null=FALSE)
  a <- newdata[newdata[[tm]]==baseline_time,,drop=FALSE]; b <- newdata[newdata[[tm]]==comparison_time,,drop=FALSE]
  if (!nrow(a) || !nrow(b)) .baf_stop("Both requested times must occur in 'newdata'.")
  key <- function(z) do.call(paste,c(z[pair_by],sep="
")); ka<-key(a); kb<-key(b); common<-intersect(ka,kb)
  if (!length(common)) .baf_stop("No matched spatial units were found across the two times.")
  a<-a[match(common,ka),,drop=FALSE]; b<-b[match(common,kb),,drop=FALSE]
  pr <- bayes_st_predict(fit,rbind(a,b),type="mean",ndraws=ndraws)
  n<-nrow(a); D<-pr$draws[,(n+1):(2*n),drop=FALSE]-pr$draws[,1:n,drop=FALSE]
  alpha=.025; out<-a[pair_by]
  out$baseline_time<-baseline_time; out$comparison_time<-comparison_time
  out$mean_change<-colMeans(D); out$median_change<-apply(D,2,stats::median)
  out$lower<-apply(D,2,stats::quantile,probs=alpha,names=FALSE); out$upper<-apply(D,2,stats::quantile,probs=1-alpha,names=FALSE)
  out$threshold<-threshold; out$probability_change_gt_threshold<-colMeans(D>threshold); out
}

#' Audit space-time coverage before fitting
#' @param design A spatiotemporal `bayes_design` or raw data frame.
#' @param x_coord,y_coord,time,subject Roles used when raw data are supplied.
#' @return A list of coverage diagnostics.
#' @export
#' @examples
#' d <- bayes_teaching_data("spatiotemporal")
#' bayes_st_monitor(bayes_spatiotemporal(d,"yield","x","y","day",subject="plot_id"))
#' bayes_st_monitor(d,"x","y","day","plot_id")
#' bayes_st_monitor(d,"x","y","day")$complete_location_time_fraction
bayes_st_monitor <- function(design, x_coord=NULL, y_coord=NULL, time=NULL, subject=NULL) {
  if (inherits(design,"bayes_design")) {
    if (design$type!="spatiotemporal") .baf_stop("A design input must have type 'spatiotemporal'.")
    d<-design$data; x_coord<-x_coord %||% design$roles$x_coord; y_coord<-y_coord %||% design$roles$y_coord; time<-time %||% design$roles$time; subject<-subject %||% design$roles$subject
  } else { d<-design }
  if (!is.data.frame(d)) .baf_stop("Input must be a data frame or spatiotemporal bayes_design.")
  x_coord<-.baf_resolve_name(d,x_coord,"x_coord"); y_coord<-.baf_resolve_name(d,y_coord,"y_coord"); time<-.baf_resolve_name(d,time,"time")
  loc<-paste(d[[x_coord]],d[[y_coord]],sep="
"); lt<-paste(loc,d[[time]],sep="
")
  nloc<-length(unique(loc)); nt<-length(unique(d[[time]])); observed<-length(unique(lt)); full<-nloc*nt
  out<-list(n_observations=nrow(d),n_locations=nloc,n_times=nt,n_location_time_cells=observed,
            complete_location_time_fraction=if(full) observed/full else NA_real_,duplicated_location_time=sum(duplicated(lt)),
            time_range=range(d[[time]],na.rm=TRUE),observations_per_time=table(d[[time]]))
  if (!is.null(subject) && subject %in% names(d)) out$times_per_subject<-tapply(d[[time]],d[[subject]],function(x) length(unique(x)))
  class(out)<-"bayes_st_monitor"; out
}

#' @export
print.bayes_st_monitor <- function(x, ...) {
  cat("<bayes_st_monitor>
")
  cat("  Observations: ",x$n_observations,"
",sep="")
  cat("  Locations: ",x$n_locations,"
",sep="")
  cat("  Times: ",x$n_times,"
",sep="")
  cat("  Location-time coverage: ",format(round(100*x$complete_location_time_fraction,1),nsmall=1),"%
",sep="")
  invisible(x)
}
