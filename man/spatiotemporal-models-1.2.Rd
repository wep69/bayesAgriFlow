\name{spatiotemporal-models-1.2}
\alias{bayes_spatiotemporal}
\alias{bayes_st_covariance}
\alias{bayes_st_parameters}
\alias{bayes_st_predict}
\alias{bayes_st_forecast}
\alias{bayes_st_exceedance}
\alias{bayes_st_change}
\alias{bayes_st_monitor}
\alias{print.bayes_st_monitor}
\title{Spatiotemporal Bayesian models and monitoring utilities}
\description{Version 1.2.0 functions for explicit space-time agricultural model specification, separable covariance construction, posterior process summaries, prediction, forecasting, exceedance/change probabilities, and monitoring coverage diagnostics.}
\usage{
bayes_spatiotemporal(data, response, x_coord, y_coord, time, fixed = NULL,
  subject = NULL, block = NULL, group = NULL,
  family = c("gaussian", "student"),
  spatial_cov = c("exp_quad", "matern32", "matern52", "exponential"),
  temporal = c("ar1", "factor", "linear", "none"), k = NULL,
  scale = TRUE, ar_order = 1L)

bayes_st_covariance(data, x_coord = NULL, y_coord = NULL, time = NULL,
  spatial_range = 1, temporal_rho = 0.5, spatial_sd = 1, nugget = 0,
  kernel = c("exponential", "exp_quad", "matern32"), time_scale = 1)

bayes_st_parameters(fit, level = 0.95)
bayes_st_predict(fit, newdata = NULL, type = c("mean", "predictive"),
  level = 0.95, ndraws = NULL)
bayes_st_forecast(fit, newdata, allow_interpolation = FALSE, level = 0.95, ndraws = NULL)
bayes_st_exceedance(fit, threshold, newdata = NULL,
  direction = c("above", "below"), ndraws = NULL)
bayes_st_change(fit, newdata, baseline_time, comparison_time,
  pair_by = NULL, threshold = 0, ndraws = NULL)
bayes_st_monitor(design, x_coord = NULL, y_coord = NULL, time = NULL, subject = NULL)
}
\details{The validated 1.2.0 estimation route uses brms/Stan. The default model combines a two-dimensional Gaussian process with AR(1) temporal dependence. The covariance utility is dependency-light and implements a separable space-time correlation for design studies and simulation.}
\arguments{
\item{data}{Teaching or experimental data frame or a \code{bayes_design} (monitor).}
\item{response}{Response column name for model constructors.}
\item{x_coord, y_coord}{Spatial coordinate column names.}
\item{time}{Temporal column name.}
\item{fixed}{Optional fixed-effect specification.}
\item{subject}{Repeated-measure subject identifier.}
\item{block}{Optional block column name.}
\item{group}{Optional grouping column name.}
\item{family}{Gaussian or Student-t family.}
\item{spatial_cov}{Spatial covariance kernel.}
\item{temporal}{Temporal structure: ar1, factor, linear, or none.}
\item{k}{Optional GP basis size.}
\item{scale}{Whether coordinates are scaled.}
\item{ar_order}{AR order (currently 1).}
\item{spatial_range}{Spatial range parameter for covariance utility.}
\item{temporal_rho}{Temporal AR(1) correlation for covariance utility.}
\item{spatial_sd}{Spatial process standard deviation.}
\item{nugget}{Nugget standard deviation.}
\item{kernel}{Kernel choice for covariance utility.}
\item{time_scale}{Temporal scaling factor for covariance utility.}
\item{fit}{A fitted \code{bayes_fit} object.}
\item{level}{Credible interval level.}
\item{newdata}{New data for prediction, forecast, exceedance, or change.}
\item{type}{Posterior mean or predictive type.}
\item{ndraws}{Number of posterior draws to retain.}
\item{allow_interpolation}{Whether temporal interpolation is allowed for forecast.}
\item{threshold}{Threshold for exceedance or change.}
\item{direction}{Direction above or below threshold for exceedance.}
\item{baseline_time, comparison_time}{Two time points for posterior change.}
\item{pair_by}{Optional pairing column for change.}
\item{design}{A \code{bayes_design} or data frame for monitoring.}
}
\value{Constructors return a bayes_design; prediction functions return posterior summaries and draws; covariance returns a matrix; monitoring returns a bayes_st_monitor list.}
\examples{
d <- bayes_teaching_data("spatiotemporal")
des <- bayes_spatiotemporal(d, "yield", "x", "y", "day", ~ treatment, subject="plot_id")
bayes_st_monitor(des)
S <- bayes_st_covariance(des, spatial_range=2, temporal_rho=.7)
dim(S)
}
