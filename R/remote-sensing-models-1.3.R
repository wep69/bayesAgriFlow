# Remote-sensing Bayesian models introduced in 1.3.0 -------------------------

.baf_rs_unwrap <- function(x) {
  if (inherits(x, "bayes_rs_data")) return(x$data)
  x
}

.baf_rs_safe_ratio <- function(num, den) {
  out <- num / den
  out[!is.finite(out) | abs(den) < .Machine$double.eps] <- NA_real_
  out
}

.baf_rs_mvn <- function(n, mu, Sigma) {
  Sigma <- (Sigma + t(Sigma)) / 2
  ee <- eigen(Sigma, symmetric = TRUE)
  vals <- pmax(ee$values, 0)
  z <- matrix(stats::rnorm(n * length(mu)), nrow = n)
  sweep(z %*% (diag(sqrt(vals), nrow=length(vals)) %*% t(ee$vectors)), 2, mu, "+")
}

#' Prepare analysis-ready remote-sensing data
#'
#' Converts a data frame or, when the optional `terra` package is available, a
#' `SpatRaster` into a lightweight analysis-ready object. Raster conversion is
#' deliberately explicit: bayesAgriFlow does not replace specialist image
#' preprocessing, orthomosaic generation, atmospheric correction, or georegistration.
#'
#' @param x A data frame or optional `terra::SpatRaster`.
#' @param x_coord,y_coord Coordinate-column names for data frames. Raster
#'   conversion creates `x` and `y` automatically.
#' @param time Optional acquisition-time column.
#' @param id Optional plot, pixel, or sampling-unit identifier.
#' @param source Source label such as `uav`, `satellite`, `proximal`, or `ground`.
#' @param metadata Optional named list describing platform, sensor, units, CRS,
#'   preprocessing, acquisition height, or other provenance.
#' @param na.rm For raster conversion, remove cells that are missing in every layer.
#' @return A `bayes_rs_data` object containing a data frame and provenance.
#' @export
#' @noRd
#' @examples
#' # Example 1: analysis-ready UAV table with plot identity
#' d <- bayes_teaching_data("uav")
#' rs <- bayes_rs_data(d, "x", "y", id = "plot_id", source = "uav")
#' rs
#' # Example 2: satellite table with an acquisition-time role
#' sat <- bayes_rs_data(bayes_teaching_data("satellite"), "x", "y",
#'                      time = "day", source = "satellite")
#' sat$roles
#' # Example 3: provenance metadata travel with the object
#' rs2 <- bayes_rs_data(d, "x", "y", id = "plot_id", source = "uav",
#'                      metadata = list(platform = "simulated UAV",
#'                                      unit = "plot"))
#' rs2$metadata
bayes_rs_data <- function(x, x_coord = NULL, y_coord = NULL, time = NULL,
                          id = NULL, source = "unknown", metadata = list(),
                          na.rm = FALSE) {
  src_class <- class(x)[1L]
  raster <- NULL
  if (inherits(x, "SpatRaster")) {
    .baf_require("terra", "to convert a SpatRaster into analysis-ready remote-sensing data")
    raster <- x
    d <- terra::as.data.frame(x, xy = TRUE, na.rm = isTRUE(na.rm))
    x_coord <- "x"; y_coord <- "y"
  } else {
    if (!is.data.frame(x)) .baf_stop("'x' must be a data frame or terra::SpatRaster.")
    d <- as.data.frame(x)
  }
  x_coord <- .baf_resolve_name(d, x_coord, "x_coord")
  y_coord <- .baf_resolve_name(d, y_coord, "y_coord")
  time <- .baf_resolve_name(d, time, "time")
  id <- .baf_resolve_name(d, id, "id")
  if (!is.null(x_coord) && !is.numeric(d[[x_coord]])) .baf_stop("'x_coord' must be numeric.")
  if (!is.null(y_coord) && !is.numeric(d[[y_coord]])) .baf_stop("'y_coord' must be numeric.")
  if (!is.null(time) && !(is.numeric(d[[time]]) || inherits(d[[time]], c("Date","POSIXct","POSIXt")))) .baf_stop("'time' must be numeric, Date, or POSIX time.")
  if (!is.list(metadata)) .baf_stop("'metadata' must be a named list.")
  out <- list(data=d, roles=list(x_coord=x_coord,y_coord=y_coord,time=time,id=id),
              source=as.character(source)[1L], metadata=metadata,
              input_class=src_class, raster=raster, package_version="1.3.0")
  class(out) <- "bayes_rs_data"
  out
}

#' @export
print.bayes_rs_data <- function(x, ...) {
  cat("<bayes_rs_data>\n")
  cat("  Source: ", x$source, "\n", sep="")
  cat("  Rows: ", nrow(x$data), "\n", sep="")
  cat("  Variables: ", ncol(x$data), "\n", sep="")
  if (!is.null(x$roles$x_coord)) cat("  Coordinates: ", x$roles$x_coord, ", ", x$roles$y_coord, "\n", sep="")
  if (!is.null(x$roles$time)) cat("  Time: ", x$roles$time, "\n", sep="")
  invisible(x)
}

#' Extract raster values for plots, points, or polygons
#'
#' Thin optional wrapper around `terra::extract()`. It keeps extraction explicit
#' and returns ordinary tabular data suitable for the Bayesian modeling layer.
#'
#' @param raster A `terra::SpatRaster`.
#' @param locations A `terra::SpatVector`, `sf` object, two-column matrix/data
#'   frame, or data frame containing coordinate columns.
#' @param x_coord,y_coord Coordinate columns when `locations` is a data frame.
#' @param id Optional identifier column copied to point extraction results.
#' @param fun Summary for polygon extraction: mean, median, min, max, or sum.
#' @param method Point extraction method, `simple` or `bilinear`.
#' @param exact Use exact polygon-cell fractions where supported by terra.
#' @param na.rm Remove missing raster values inside polygon summaries.
#' @return A data frame of extracted remote-sensing features.
#' @export
#' @noRd
#' @examples
#' # Example 1: locations are prepared before any raster work
#' d <- bayes_teaching_data("uav")
#' head(d[c("plot_id", "x", "y")])
#' # Example 2: guarded point extraction from a terra raster
#' if (requireNamespace("terra", quietly = TRUE)) {
#'   r <- terra::rast(system.file("ex/elev.tif", package = "terra"))
#'   pts <- data.frame(x = c(6.0, 6.2), y = c(49.7, 49.9))
#'   bayes_rs_extract(r, pts, "x", "y")
#' }
#' # Example 3: bilinear support is an explicit choice, never a default
#' if (requireNamespace("terra", quietly = TRUE)) {
#'   bayes_rs_extract(r, pts, "x", "y", method = "bilinear")
#' }
bayes_rs_extract <- function(raster, locations, x_coord = NULL, y_coord = NULL,
                             id = NULL, fun = c("mean","median","min","max","sum"),
                             method = c("simple","bilinear"), exact = FALSE,
                             na.rm = TRUE) {
  .baf_require("terra", "for raster extraction")
  if (!inherits(raster, "SpatRaster")) .baf_stop("'raster' must inherit from terra::SpatRaster.")
  fun <- match.arg(fun); method <- match.arg(method)
  original <- locations
  if (inherits(locations, "sf")) locations <- terra::vect(locations)
  if (is.data.frame(locations)) {
    x_coord <- .baf_resolve_name(locations, x_coord, "x_coord")
    y_coord <- .baf_resolve_name(locations, y_coord, "y_coord")
    id <- .baf_resolve_name(locations, id, "id")
    if (!all(vapply(locations[c(x_coord,y_coord)], is.numeric, logical(1)))) .baf_stop("Point coordinates must be numeric.")
    z <- terra::extract(raster, as.matrix(locations[c(x_coord,y_coord)]), method=method)
    z <- as.data.frame(z)
    if (!is.null(id)) z <- cbind(setNames(data.frame(locations[[id]], stringsAsFactors=FALSE), id), z)
    return(z)
  }
  if (is.matrix(locations)) return(as.data.frame(terra::extract(raster, locations, method=method)))
  if (!inherits(locations, "SpatVector")) .baf_stop("'locations' must be a data frame, matrix, sf object, or terra::SpatVector.")
  gt <- tryCatch(as.character(terra::geomtype(locations)), error=function(e) "")
  if (grepl("points", tolower(gt))) return(as.data.frame(terra::extract(raster, locations, method=method, ID=TRUE)))
  as.data.frame(terra::extract(raster, locations, fun=fun, exact=isTRUE(exact), na.rm=isTRUE(na.rm), ID=TRUE))
}

#' Calculate common vegetation indices
#'
#' Computes NDVI, EVI, SAVI, and NDRE from either a data frame, a
#' `bayes_rs_data`, or an optional `terra::SpatRaster`. The caller is responsible
#' for supplying reflectance bands on scientifically appropriate scales and for
#' documenting radiometric/atmospheric preprocessing.
#'
#' @param data Data frame, `bayes_rs_data`, or `terra::SpatRaster`.
#' @param nir,red,blue,green,red_edge Band names.
#' @param indices Character vector containing NDVI, EVI, SAVI, and/or NDRE.
#' @param L Soil-adjustment constant for SAVI.
#' @param prefix Prefix used for output names.
#' @return The input data with requested indices for tabular inputs; a
#'   multi-layer SpatRaster containing the requested indices for raster input.
#' @export
#' @noRd
#' @examples
#' # Example 1: all four indices from the UAV bands
#' d <- bayes_teaching_data("uav")
#' z <- bayes_rs_indices(d, nir = "nir", red = "red", blue = "blue",
#'                       red_edge = "red_edge")
#' head(z[c("rs_ndvi", "rs_evi", "rs_savi", "rs_ndre")])
#' # Example 2: NDVI alone, the usual first check
#' bayes_rs_indices(d, nir = "nir", red = "red", indices = "NDVI")$rs_ndvi[1:3]
#' # Example 3: SAVI soil adjustment is a stated constant, not a tuning knob
#' bayes_rs_indices(d, nir = "nir", red = "red", indices = "SAVI",
#'                  L = 0.5)$rs_savi[1:3]
bayes_rs_indices <- function(data, nir, red, blue = NULL, green = NULL,
                             red_edge = NULL,
                             indices = c("NDVI","EVI","SAVI","NDRE"),
                             L = 0.5, prefix = "rs_") {
  indices <- unique(toupper(indices))
  allowed <- c("NDVI","EVI","SAVI","NDRE")
  if (any(!indices %in% allowed)) .baf_stop("Unsupported vegetation index: ", paste(setdiff(indices,allowed),collapse=", "))
  if (!is.finite(L) || L < 0) .baf_stop("'L' must be non-negative and finite.")
  is_rs <- inherits(data,"bayes_rs_data")
  if (inherits(data,"SpatRaster")) {
    .baf_require("terra", "to calculate vegetation indices on a SpatRaster")
    nm <- names(data)
    if ("EVI" %in% indices && is.null(blue)) .baf_stop("'blue' is required for EVI.")
    if ("NDRE" %in% indices && is.null(red_edge)) .baf_stop("'red_edge' is required for NDRE.")
    need <- unique(c(nir, red, if ("EVI" %in% indices) blue, if ("NDRE" %in% indices) red_edge))
    if (any(!need %in% nm)) .baf_stop("Required raster bands are missing: ", paste(setdiff(need, nm), collapse=", "), ".")
    N <- data[[nir]]; R <- data[[red]]; layers <- list(); nms <- character()
    if ("NDVI" %in% indices) { layers[[length(layers)+1L]] <- (N-R)/(N+R); nms<-c(nms,paste0(prefix,"ndvi")) }
    if ("EVI" %in% indices) { B<-data[[blue]]; layers[[length(layers)+1L]]<-2.5*(N-R)/(N+6*R-7.5*B+1); nms<-c(nms,paste0(prefix,"evi")) }
    if ("SAVI" %in% indices) { layers[[length(layers)+1L]]<-(1+L)*(N-R)/(N+R+L); nms<-c(nms,paste0(prefix,"savi")) }
    if ("NDRE" %in% indices) { E<-data[[red_edge]]; layers[[length(layers)+1L]]<-(N-E)/(N+E); nms<-c(nms,paste0(prefix,"ndre")) }
    out <- do.call(c,layers); names(out)<-nms; return(out)
  }
  d <- if (is_rs) data$data else data
  if (!is.data.frame(d)) .baf_stop("'data' must be a data frame, bayes_rs_data, or terra::SpatRaster.")
  resolve <- function(v,label,required=TRUE) { if (is.null(v) && !required) return(NULL); .baf_resolve_name(d,v,label) }
  nir<-resolve(nir,"nir"); red<-resolve(red,"red")
  if (!is.numeric(d[[nir]]) || !is.numeric(d[[red]])) .baf_stop("NIR and red bands must be numeric.")
  if ("EVI" %in% indices) { blue<-resolve(blue,"blue"); if(!is.numeric(d[[blue]])) .baf_stop("Blue band must be numeric.") }
  if ("NDRE" %in% indices) { red_edge<-resolve(red_edge,"red_edge"); if(!is.numeric(d[[red_edge]])) .baf_stop("Red-edge band must be numeric.") }
  N<-d[[nir]]; R<-d[[red]]
  if ("NDVI" %in% indices) d[[paste0(prefix,"ndvi")]] <- .baf_rs_safe_ratio(N-R,N+R)
  if ("EVI" %in% indices) d[[paste0(prefix,"evi")]] <- .baf_rs_safe_ratio(2.5*(N-R),N+6*R-7.5*d[[blue]]+1)
  if ("SAVI" %in% indices) d[[paste0(prefix,"savi")]] <- .baf_rs_safe_ratio((1+L)*(N-R),N+R+L)
  if ("NDRE" %in% indices) d[[paste0(prefix,"ndre")]] <- .baf_rs_safe_ratio(N-d[[red_edge]],N+d[[red_edge]])
  if (is_rs) { data$data<-d; data$metadata$derived_indices<-indices; return(data) }
  d
}

#' Calibrate a remote-sensing proxy against a reference measurement
#'
#' Fits a transparent Gaussian linear calibration model and generates
#' approximate coefficient draws from the fitted sampling covariance. This
#' utility is intended for sensor/reference calibration and teaching. It is not
#' a substitute for a full hierarchical measurement-error model when reference
#' measurements are themselves uncertain.
#'
#' @param data Data frame or `bayes_rs_data`.
#' @param reference Reference/ground-truth response.
#' @param sensor Sensor-derived predictor.
#' @param group Optional calibration group; separate calibrations are fitted.
#' @param draws Number of approximate coefficient draws per calibration.
#' @param seed Reproducibility seed.
#' @return A `bayes_rs_calibration` object with fits, diagnostics, and draws.
#' @export
#' @noRd
#' @examples
#' # Example 1: sensor against ground reference, few draws for speed
#' c <- bayes_teaching_data("rs_calibration")
#' bayes_rs_calibrate(c, "ground_biomass", "uav_biomass", draws = 200)
#' # Example 2: one calibration per platform
#' bayes_rs_calibrate(c, "ground_biomass", "uav_biomass",
#'                    group = "platform", draws = 200)
#' # Example 3: reproducibility is controlled by the seed
#' bayes_rs_calibrate(c, "ground_biomass", "uav_biomass", draws = 100,
#'                    seed = 1)
bayes_rs_calibrate <- function(data, reference, sensor, group = NULL,
                               draws = 2000L, seed = 20260826) {
  d <- .baf_rs_unwrap(data)
  if (!is.data.frame(d)) .baf_stop("'data' must be a data frame or bayes_rs_data.")
  reference <- .baf_resolve_name(d,reference,"reference"); sensor <- .baf_resolve_name(d,sensor,"sensor")
  group <- .baf_resolve_name(d,group,"group")
  if (!is.numeric(d[[reference]]) || !is.numeric(d[[sensor]])) .baf_stop("Calibration variables must be numeric.")
  if (anyNA(d[c(reference,sensor)])) .baf_stop("Calibration data must be complete for reference and sensor variables.")
  draws <- as.integer(draws); if (draws < 50L) .baf_stop("'draws' must be at least 50.")
  set.seed(as.integer(seed))
  lev <- if (is.null(group)) "__all__" else unique(as.character(d[[group]]))
  fits <- list(); diagnostics <- list(); coef_draws <- list()
  for (g in lev) {
    dd <- if (is.null(group)) d else d[as.character(d[[group]])==g,,drop=FALSE]
    f <- stats::lm(stats::reformulate(sensor,response=reference),data=dd)
    pr <- stats::predict(f); res <- dd[[reference]]-pr
    fits[[g]] <- f
    diagnostics[[g]] <- data.frame(group=if(g=="__all__") NA_character_ else g,n=nrow(dd),
      rmse=sqrt(mean(res^2)),mae=mean(abs(res)),r_squared=summary(f)$r.squared,stringsAsFactors=FALSE)
    coef_draws[[g]] <- .baf_rs_mvn(draws,stats::coef(f),stats::vcov(f))
    colnames(coef_draws[[g]]) <- names(stats::coef(f))
  }
  out<-list(reference=reference,sensor=sensor,group=group,fits=fits,
            diagnostics=do.call(rbind,diagnostics),coefficient_draws=coef_draws,
            seed=as.integer(seed),package_version="1.3.0")
  rownames(out$diagnostics)<-NULL; class(out)<-"bayes_rs_calibration"; out
}

#' @export
print.bayes_rs_calibration <- function(x, ...) {
  cat("<bayes_rs_calibration>\n")
  cat("  Reference: ",x$reference,"\n",sep="")
  cat("  Sensor: ",x$sensor,"\n",sep="")
  cat("  Calibration models: ",length(x$fits),"\n",sep="")
  cat("  Mean RMSE: ",format(mean(x$diagnostics$rmse),digits=4),"\n",sep="")
  invisible(x)
}

#' @export
predict.bayes_rs_calibration <- function(object, newdata = NULL, level = 0.95, ...) {
  if (is.null(newdata)) .baf_stop("Supply 'newdata' to predict calibrated values.")
  d <- .baf_rs_unwrap(newdata); if(!is.data.frame(d)) .baf_stop("'newdata' must be tabular.")
  if (!object$sensor %in% names(d)) .baf_stop("Sensor column is missing from 'newdata'.")
  alpha<-(1-level)/2; if(!is.finite(level)||level<=0||level>=1) .baf_stop("'level' must lie between 0 and 1.")
  gvec <- if(is.null(object$group)) rep("__all__",nrow(d)) else as.character(d[[object$group]])
  out <- data.frame(row=seq_len(nrow(d)),mean=NA_real_,median=NA_real_,lower=NA_real_,upper=NA_real_)
  for(g in unique(gvec)) {
    if(!g %in% names(object$coefficient_draws)) .baf_stop("No calibration model for group '",g,"'.")
    idx<-which(gvec==g); B<-object$coefficient_draws[[g]]; X<-cbind(1,d[[object$sensor]][idx]); P<-B %*% t(X)
    out$mean[idx]<-colMeans(P); out$median[idx]<-apply(P,2,stats::median)
    out$lower[idx]<-apply(P,2,stats::quantile,probs=alpha,names=FALSE); out$upper[idx]<-apply(P,2,stats::quantile,probs=1-alpha,names=FALSE)
  }
  out
}

.baf_rs_prepare_time <- function(d, time, temporal, subject) {
  if (is.null(time) || temporal=="none") return(list(data=d,time=NULL,time_index=NULL,subject=subject))
  if (inherits(d[[time]], c("Date","POSIXct","POSIXt"))) {
    origin <- min(d[[time]],na.rm=TRUE); d$.baf_rs_time_numeric <- as.numeric(difftime(d[[time]],origin,units="days")); time_num <- ".baf_rs_time_numeric"
  } else { time_num <- time }
  d$.baf_rs_time_index <- match(d[[time_num]],sort(unique(d[[time_num]])))
  if (temporal=="ar1" && is.null(subject)) { d$.baf_rs_series<-factor("series_1"); subject<-".baf_rs_series" }
  list(data=d,time=time_num,time_index=".baf_rs_time_index",subject=subject)
}

#' Specify a Bayesian remote-sensing response model
#'
#' Creates a design-aware model that can combine remote-sensing predictors,
#' optional spatial Gaussian-process adjustment, optional temporal structure,
#' hierarchy, and known predictor measurement uncertainty. The heavy model is
#' routed to `brms`; no backend is installed or activated silently.
#'
#' @param data Data frame or `bayes_rs_data`.
#' @param response Ground, plot, or phenotypic response.
#' @param predictors Numeric remote-sensing predictor columns.
#' @param fixed Optional additional one-sided formula or character predictors.
#' @param x_coord,y_coord Optional spatial coordinates.
#' @param time Optional acquisition time.
#' @param subject Optional plot/pixel series identifier for AR(1).
#' @param block Optional block factor.
#' @param group Optional grouping factors.
#' @param predictor_sd Optional named character vector mapping error-prone
#'   predictors to columns containing known positive standard errors.
#' @param family Gaussian or Student-t response family.
#' @param spatial Include a two-dimensional Gaussian process when coordinates exist.
#' @param temporal Temporal structure: none, AR(1), factor, or linear.
#' @param spatial_cov GP covariance kernel.
#' @param k Optional approximate GP basis size.
#' @param scale Scale spatial coordinates inside the GP term.
#' @return A `bayes_design` of type `remote_sensing`.
#' @export
#' @noRd
#' @examples
#' # Example 1: non-spatial phenotyping model from NDVI
#' d <- bayes_teaching_data("uav")
#' des <- bayes_rs_model(d, "biomass", "ndvi", spatial = FALSE)
#' des
#' # Example 2: realistic spatial model with block and two predictors
#' z <- bayes_rs_indices(d, nir = "nir", red = "red", blue = "blue",
#'                       red_edge = "red_edge")
#' des2 <- bayes_rs_model(z, "biomass", c("rs_ndvi", "canopy_height"),
#'                        x_coord = "x", y_coord = "y", block = "block")
#' bayes_plan(des2)
#' # Example 3: known predictor measurement error is declared, not ignored
#' des3 <- bayes_rs_model(d, "biomass", "ndvi",
#'                        predictor_sd = c(ndvi = "ndvi_se"),
#'                        spatial = FALSE)
#' des3$model_options
bayes_rs_model <- function(data, response, predictors, fixed = NULL,
                           x_coord = NULL, y_coord = NULL, time = NULL,
                           subject = NULL, block = NULL, group = NULL,
                           predictor_sd = NULL,
                           family = c("gaussian","student"), spatial = NULL,
                           temporal = c("none","ar1","factor","linear"),
                           spatial_cov = c("exp_quad","matern32","matern52","exponential"),
                           k = NULL, scale = TRUE) {
  family<-match.arg(family); temporal<-match.arg(temporal); spatial_cov<-match.arg(spatial_cov)
  d <- .baf_rs_unwrap(data); if(!is.data.frame(d)) .baf_stop("'data' must be a data frame or bayes_rs_data.")
  response<-.baf_resolve_name(d,response,"response"); predictors<-.baf_validate_columns(d,predictors,"predictors",allow_null=FALSE)
  if(any(!vapply(d[predictors],is.numeric,logical(1)))) .baf_stop("Remote-sensing predictors must be numeric in version 1.3.0.")
  fx<-.baf_fixed_spec(d,fixed); x_coord<-.baf_resolve_name(d,x_coord,"x_coord"); y_coord<-.baf_resolve_name(d,y_coord,"y_coord")
  time<-.baf_resolve_name(d,time,"time"); subject<-.baf_resolve_name(d,subject,"subject"); block<-.baf_resolve_name(d,block,"block"); group<-.baf_validate_columns(d,group,"group")
  if (is.null(spatial)) spatial <- !is.null(x_coord) && !is.null(y_coord)
  if (isTRUE(spatial) && (is.null(x_coord)||is.null(y_coord))) .baf_stop("Spatial remote-sensing models require x_coord and y_coord.")
  if (isTRUE(spatial) && !all(vapply(d[c(x_coord,y_coord)],is.numeric,logical(1)))) .baf_stop("Spatial coordinates must be numeric.")
  if (temporal!="none" && is.null(time)) .baf_stop("A temporal remote-sensing model requires 'time'.")
  psd <- character()
  if (!is.null(predictor_sd)) {
    if (is.null(names(predictor_sd)) || any(!nzchar(names(predictor_sd)))) .baf_stop("'predictor_sd' must be a named character vector predictor = standard_error_column.")
    if (any(!names(predictor_sd) %in% predictors)) .baf_stop("Every measurement-error predictor must be listed in 'predictors'.")
    psd <- as.character(predictor_sd); names(psd)<-names(predictor_sd)
    for (j in seq_along(psd)) {
      col <- .baf_resolve_name(d,psd[j],paste0("predictor_sd for ",names(psd)[j])); psd[j]<-col
      if(!is.numeric(d[[col]]) || any(!is.finite(d[[col]]) | d[[col]]<=0)) .baf_stop("Known predictor standard errors must be positive and finite.")
    }
  }
  .baf_validate_family_response(d,response,family)
  tt <- .baf_rs_prepare_time(as.data.frame(d),time,temporal,subject); d<-tt$data; time_num<-tt$time; subject<-tt$subject
  groups<-unique(c(block,group)); groups<-groups[!is.na(groups)&nzchar(groups)]; d<-.baf_factorize(d,unique(c(subject,groups)))
  rhs <- paste(predictors,collapse=" + "); if (fx$rhs != "1") rhs <- paste(rhs,fx$rhs,sep=" + "); if(!nzchar(rhs)) rhs<-"1"
  .baf_new_design05(d,"remote_sensing",response,family,
    roles=list(fixed=unique(c(predictors,fx$variables)),predictors=predictors,group=groups,block=block,
               x_coord=x_coord,y_coord=y_coord,time=time_num,time_original=time, time_index=tt$time_index,subject=subject,
               measurement_predictors=names(psd),measurement_sd=psd),
    model_options=list(fixed_rhs=rhs,spatial=isTRUE(spatial),spatial_cov=spatial_cov,
                       spatial_k=if(is.null(k)) NULL else as.integer(k),spatial_scale=isTRUE(scale),temporal=temporal,
                       measurement_aux_rhs=stats::setNames(rep("1",length(psd)),names(psd)),fusion_sources=NULL))
}

#' Build a multi-sensor Bayesian fusion model
#'
#' Combines named groups of UAV, satellite, proximal-sensor, or ground-derived
#' features in one auditable model. The 1.3.0 implementation treats sensor
#' products as explicit covariates, with optional known measurement errors,
#' rather than claiming an unidentified latent fusion model.
#'
#' @param data Data frame or `bayes_rs_data`.
#' @param response Scientific response.
#' @param sources Named list mapping source names to predictor columns.
#' @param predictor_sd Optional named measurement-error mapping.
#' @param ... Additional arguments passed to `bayes_rs_model()`.
#' @return A remote-sensing `bayes_design` with source provenance.
#' @export
#' @noRd
#' @examples
#' # Example 1: UAV and satellite features in one design
#' f <- bayes_teaching_data("sensor_fusion")
#' fus <- bayes_rs_fusion(f, "biomass",
#'                        list(uav = c("uav_ndvi", "height"),
#'                             satellite = "sat_ndvi"),
#'                        x_coord = "x", y_coord = "y")
#' fus
#' # Example 2: non-spatial fusion with a proximal sensor
#' fus2 <- bayes_rs_fusion(f, "biomass",
#'                         list(uav = "uav_ndvi",
#'                              proximal = "soil_moisture"),
#'                         spatial = FALSE)
#' bayes_plan(fus2)
#' # Example 3: per-source measurement error from the supplied SE columns
#' fus3 <- bayes_rs_fusion(f, "biomass",
#'                         list(uav = "uav_ndvi", satellite = "sat_ndvi"),
#'                         predictor_sd = c(uav_ndvi = "uav_ndvi_se",
#'                                          sat_ndvi = "sat_ndvi_se"),
#'                         spatial = FALSE)
#' fus3$model_options
bayes_rs_fusion <- function(data, response, sources, predictor_sd = NULL, ...) {
  if(!is.list(sources)||is.null(names(sources))||any(!nzchar(names(sources)))) .baf_stop("'sources' must be a named list of predictor columns.")
  predictors<-unique(unlist(sources,use.names=FALSE)); if(!length(predictors)) .baf_stop("At least one source predictor is required.")
  des<-bayes_rs_model(data,response,predictors,predictor_sd=predictor_sd,...)
  des$model_options$fusion_sources<-lapply(sources,as.character); des$design_label<-"Bayesian multi-sensor remote-sensing fusion model"; des
}

#' Specify a Bayesian field-phenotyping model
#'
#' Convenience wrapper around `bayes_rs_model()` for traits such as biomass,
#' nitrogen status, water stress, canopy traits, disease severity proxies, or
#' yield. It records the phenotyping target without creating a separate modeling engine.
#'
#' @param data Data frame or `bayes_rs_data`.
#' @param trait Phenotypic response column.
#' @param features Remote-sensing feature columns.
#' @param ... Additional arguments passed to `bayes_rs_model()`.
#' @return A remote-sensing design with phenotype metadata.
#' @export
#' @noRd
#' @examples
#' # Example 1: biomass phenotyping from two UAV features
#' d <- bayes_teaching_data("uav")
#' ph <- bayes_rs_phenotype(d, "biomass", c("ndvi", "canopy_height"),
#'                         x_coord = "x", y_coord = "y")
#' ph
#' # Example 2: single-index, non-spatial screening model
#' bayes_rs_phenotype(d, "biomass", "ndvi", spatial = FALSE)
#' # Example 3: red-edge index with the experimental block respected
#' bayes_plan(bayes_rs_phenotype(d, "biomass", "ndre", block = "block",
#'                               spatial = FALSE))
bayes_rs_phenotype <- function(data, trait, features, ...) {
  des<-bayes_rs_model(data,trait,features,...); des$model_options$phenotype_trait<-as.character(trait)[1L]; des$design_label<-"Bayesian remote-sensing phenotyping model"; des
}

.baf_rs_prepare_newdata <- function(fit, newdata) {
  d <- as.data.frame(newdata)
  des <- fit$design
  tm0 <- des$roles$time_original
  tm <- des$roles$time
  temporal <- des$model_options$temporal %||% "none"
  if (!is.null(tm0) && tm0 %in% names(d) && !identical(tm, tm0)) {
    train_original <- des$data[[tm0]]
    if (inherits(train_original, c("Date", "POSIXct", "POSIXt"))) {
      if (!inherits(d[[tm0]], c("Date", "POSIXct", "POSIXt"))) {
        .baf_stop("Prediction time must use the same Date/POSIX class as the training data.")
      }
      origin <- min(train_original, na.rm = TRUE)
      d[[tm]] <- as.numeric(difftime(d[[tm0]], origin, units = "days"))
    }
  }
  if (temporal == "ar1" && !is.null(tm) && tm %in% names(d)) {
    all_times <- sort(unique(c(des$data[[tm]], d[[tm]])))
    d[[des$roles$time_index]] <- match(d[[tm]], all_times)
  }
  d
}

#' Predict remote-sensing phenotypes or responses
#'
#' @param fit A fitted remote-sensing `bayes_fit`.
#' @param newdata Optional prediction data.
#' @param type Posterior mean or posterior predictive observations.
#' @param level Credible interval mass.
#' @param re_formula Group-level effect specification passed to `bayes_predict()`.
#' @param ndraws Optional number of retained posterior draws.
#' @return The standard `bayes_predict()` result with remote-sensing provenance.
#' @export
#' @noRd
#' @examples
#' # Example 1: design first; prediction needs a fitted remote-sensing model
#' d <- bayes_teaching_data("uav")
#' des <- bayes_rs_model(d, "biomass", "ndvi", spatial = FALSE)
#' bayes_plan(des)
#' # Example 2: guarded posterior mean prediction
#' if (requireNamespace("brms", quietly = TRUE)) {
#'   fit <- bayes_fit(des, engine = "brms")
#'   head(bayes_rs_predict(fit)$summary)
#' }
#' # Example 3: predictive draws add observation noise to the mean draws
#' if (requireNamespace("brms", quietly = TRUE)) {
#'   head(bayes_rs_predict(fit, type = "predictive")$summary)
#' }
bayes_rs_predict <- function(fit,newdata=NULL,type=c("mean","predictive"),level=.95,re_formula=NA,ndraws=NULL) {
  if(!inherits(fit,"bayes_fit")||fit$design$type!="remote_sensing") .baf_stop("'fit' must be a remote-sensing bayes_fit.")
  type<-match.arg(type); if(!is.null(newdata)) newdata<-.baf_rs_prepare_newdata(fit,newdata)
  out <- bayes_predict(fit, newdata=newdata, type=type, level=level, re_formula=re_formula, ndraws=ndraws)
  out$remote_sensing <- TRUE
  attr(out, "x_coord") <- fit$design$roles$x_coord
  attr(out, "y_coord") <- fit$design$roles$y_coord
  out
}

#' Summarize posterior remote-sensing uncertainty
#'
#' @param prediction Result from `bayes_rs_predict()` or another prediction
#'   object containing a draws matrix and prediction data.
#' @param threshold Optional scientific threshold.
#' @param direction Probability above or below the threshold.
#' @return Row-wise posterior SD, interval width, relative uncertainty, and optional exceedance probability.
#' @export
#' @noRd
#' @examples
#' # Example 1: uncertainty of a native prediction object with draws
#' d <- bayes_teaching_data("spatial")
#' fit <- bayes_fit(bayes_regression(d, "yield", "x"),
#'                  engine = "native", draws = 500, seed = 1)
#' pred <- bayes_predict(fit, newdata = d)
#' head(bayes_rs_uncertainty(pred))
#' # Example 2: probability of exceeding an agronomic threshold
#' head(bayes_rs_uncertainty(pred, threshold = 6, direction = "above"))
#' # Example 3: the complementary stress direction
#' head(bayes_rs_uncertainty(pred, threshold = 4, direction = "below"))
bayes_rs_uncertainty <- function(prediction, threshold = NULL,
                                 direction = c("above","below")) {
  direction<-match.arg(direction)
  if(!is.list(prediction)||is.null(prediction$draws)||is.null(prediction$summary)) .baf_stop("'prediction' must contain posterior draws and a summary.")
  D<-prediction$draws; if(length(dim(D))!=2L) .baf_stop("Remote-sensing uncertainty currently expects a draws-by-location matrix.")
  sm<-prediction$summary; sm$posterior_sd<-apply(D,2,stats::sd); sm$interval_width<-sm$upper-sm$lower
  sm$relative_sd<-sm$posterior_sd/pmax(abs(sm$mean),sqrt(.Machine$double.eps))
  if(!is.null(threshold)) {
    if(length(threshold)!=1L||!is.finite(threshold)) .baf_stop("'threshold' must be one finite value.")
    sm$threshold<-threshold; sm$probability<-if(direction=="above") colMeans(D>threshold) else colMeans(D<threshold); sm$direction<-direction
  }
  sm
}

#' Create a map-ready posterior remote-sensing product
#'
#' @param prediction Result from `bayes_rs_predict()`.
#' @param x_coord,y_coord Coordinate columns in the prediction data; inferred from the fitted design when available.
#' @param quantity One of posterior mean, median, lower, upper, posterior SD, or interval width.
#' @param as_raster If TRUE, attempt to return a `terra::SpatRaster`; otherwise return a map-ready data frame.
#' @param crs Optional CRS passed to `terra::rast()` when rasterizing a regular grid.
#' @return A `bayes_rs_map` data frame or optional SpatRaster.
#' @export
#' @noRd
#' @examples
#' # Example 1: map-ready posterior mean at the observed locations
#' d <- bayes_teaching_data("spatial")
#' fit <- bayes_fit(bayes_regression(d, "yield", "x"),
#'                  engine = "native", draws = 500, seed = 1)
#' pred <- bayes_predict(fit, newdata = d)
#' head(bayes_rs_map(pred, "x", "y", quantity = "mean"))
#' # Example 2: map the uncertainty, not only the mean
#' head(bayes_rs_map(pred, "x", "y", quantity = "posterior_sd"))
#' # Example 3: interval width shows where more sampling would help most
#' head(bayes_rs_map(pred, "x", "y", quantity = "interval_width"))
bayes_rs_map <- function(prediction,x_coord=NULL,y_coord=NULL,
                         quantity=c("mean","median","lower","upper","posterior_sd","interval_width"),
                         as_raster=FALSE,crs=NULL) {
  quantity<-match.arg(quantity)
  if(!is.list(prediction)||is.null(prediction$newdata)||is.null(prediction$summary)) .baf_stop("'prediction' must contain newdata and summary components.")
  d<-prediction$newdata
  x_coord<-x_coord %||% attr(prediction,"x_coord"); y_coord<-y_coord %||% attr(prediction,"y_coord")
  if(is.null(x_coord)||is.null(y_coord)) {
    candx<-intersect(c("x","lon","longitude","easting"),names(d)); candy<-intersect(c("y","lat","latitude","northing"),names(d));
    if(length(candx)) x_coord<-candx[1]; if(length(candy)) y_coord<-candy[1]
  }
  x_coord<-.baf_resolve_name(d,x_coord,"x_coord"); y_coord<-.baf_resolve_name(d,y_coord,"y_coord")
  sm<-prediction$summary
  if(quantity %in% c("posterior_sd","interval_width") && !quantity %in% names(sm)) sm<-bayes_rs_uncertainty(prediction)
  out<-data.frame(x=d[[x_coord]],y=d[[y_coord]],value=sm[[quantity]],stringsAsFactors=FALSE); attr(out,"quantity")<-quantity; class(out)<-c("bayes_rs_map","data.frame")
  if(!isTRUE(as_raster)) return(out)
  .baf_require("terra","to rasterize a posterior map")
  z<-terra::rast(out,type="xyz",crs=crs %||% ""); names(z)<-quantity; z
}

#' @export
print.bayes_rs_map <- function(x, ...) {
  cat("<bayes_rs_map>\n"); cat("  Cells/locations: ",nrow(x),"\n",sep=""); cat("  Quantity: ",attr(x,"quantity") %||% "value","\n",sep=""); invisible(x)
}

#' Summarize remote-sensing change between two acquisition times
#'
#' Computes posterior differences at matched spatial locations. It is useful
#' for monitoring biomass, stress, vegetation indices, or other modeled
#' phenotypes over time while carrying posterior uncertainty into the change map.
#'
#' @param fit Fitted remote-sensing `bayes_fit` with a time role.
#' @param newdata Prediction data containing both requested times.
#' @param baseline_time,comparison_time Two acquisition times on the model time scale.
#' @param threshold Scientifically meaningful change threshold.
#' @param level Credible interval mass.
#' @return A data frame with posterior change and probability of exceeding the threshold.
#' @export
#' @noRd
#' @examples
#' # Example 1: satellite visits define the change contrast
#' d <- bayes_teaching_data("satellite")
#' des <- bayes_rs_model(d, "biomass", "ndvi", x_coord = "x", y_coord = "y",
#'                       time = "day", spatial = FALSE)
#' sort(unique(d$day))
#' # Example 2: guarded posterior change between first and last visits
#' if (requireNamespace("brms", quietly = TRUE)) {
#'   fit <- bayes_fit(des, engine = "brms")
#'   head(bayes_rs_change(fit, d, min(d$day), max(d$day)))
#' }
#' # Example 3: require a practically relevant gain
#' if (requireNamespace("brms", quietly = TRUE)) {
#'   head(bayes_rs_change(fit, d, min(d$day), max(d$day), threshold = 0.5))
#' }
bayes_rs_change <- function(fit,newdata,baseline_time,comparison_time,threshold=0,level=.95) {
  if(!inherits(fit,"bayes_fit")||fit$design$type!="remote_sensing") .baf_stop("'fit' must be a remote-sensing bayes_fit.")
  tm<-fit$design$roles$time; if(is.null(tm)) .baf_stop("The remote-sensing model has no time role.")
  d<-.baf_rs_prepare_newdata(fit,newdata); if(!tm %in% names(d)) .baf_stop("Prediction data do not contain the model time variable.")
  b<-d[d[[tm]]==baseline_time,,drop=FALSE]; c<-d[d[[tm]]==comparison_time,,drop=FALSE]
  if(!nrow(b)||!nrow(c)) .baf_stop("Both requested times must be represented in 'newdata'.")
  xy<-c(fit$design$roles$x_coord,fit$design$roles$y_coord); xy<-xy[!is.na(xy)&nzchar(xy)]
  if(length(xy)==2L) {
    kb<-paste(b[[xy[1]]],b[[xy[2]]],sep="\r"); kc<-paste(c[[xy[1]]],c[[xy[2]]],sep="\r"); common<-intersect(kb,kc)
    if(!length(common)) .baf_stop("No matched spatial locations exist at both times.")
    b<-b[match(common,kb),,drop=FALSE]; c<-c[match(common,kc),,drop=FALSE]
  } else if(nrow(b)!=nrow(c)) .baf_stop("Without coordinates, both times must have the same row count.")
  pb<-bayes_rs_predict(fit,b,type="mean",level=level); pc<-bayes_rs_predict(fit,c,type="mean",level=level); D<-pc$draws-pb$draws
  alpha<-(1-level)/2; out<-if(length(xy)==2L) b[xy] else data.frame(row=seq_len(nrow(b)))
  out$baseline_time<-baseline_time; out$comparison_time<-comparison_time; out$mean_change<-colMeans(D); out$median_change<-apply(D,2,stats::median)
  out$lower<-apply(D,2,stats::quantile,probs=alpha,names=FALSE); out$upper<-apply(D,2,stats::quantile,probs=1-alpha,names=FALSE)
  out$threshold<-threshold; out$probability_change_gt_threshold<-colMeans(D>threshold); out
}
