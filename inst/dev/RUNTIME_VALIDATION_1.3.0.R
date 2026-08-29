args <- commandArgs(trailingOnly = TRUE)
if (length(args) >= 1L && nzchar(args[1L])) setwd(args[1L])

stopifnot(file.exists("DESCRIPTION"), dir.exists("tests/testthat"))
stopifnot(read.dcf("DESCRIPTION")[1, "Version"] == "1.3.0")

library(testthat)
library(bayesAgriFlow)

cat("== bayesAgriFlow 1.3.0 consolidated runtime validation ==\n")
cat("R version:", R.version.string, "\n")
cat("Package version:", as.character(packageVersion("bayesAgriFlow")), "\n")

# 1. Complete historical suite.
test_dir("tests/testthat", reporter = "summary")

# 2. Stable 1.0 native smoke gate.
d0 <- bayes_teaching_data("rcbd")
des0 <- bayes_rcbd(d0, "yield", "cultivar", "block")
fit0 <- bayes_fit(des0, engine = "native", draws = 500, seed = 20260826)
stopifnot(inherits(des0, "bayes_design"), inherits(fit0, "bayes_fit"))
stopifnot(!is.null(bayes_summary(fit0)))
stopifnot(!is.null(bayes_predict(fit0)))

# 3. Advanced Experimental Designs 1.1.
ccd <- bayes_ccd(c("x1", "x2"), center_points = 5)
a <- bayes_rsm_audit(ccd)
stopifnot(a$estimable, a$rank == 6L)
e <- bayes_design_efficiency(ccd, ccd, style = "standard")
stopifnot(abs(e$relative_A - 1) < 1e-10,
          abs(e$relative_D - 1) < 1e-10,
          abs(e$relative_I - 1) < 1e-10)

d1 <- bayes_teaching_data("ccd")
fit1 <- bayes_fit(
  bayes_rsm(d1, "yield", c("coded_N", "coded_P")),
  engine = "native", draws = 500, seed = 20260826
)
can <- bayes_rsm_canonical(fit1, max_draws = 250)
opt <- bayes_rsm_optimum(
  fit1,
  list(coded_N = c(-1.5, 1.5), coded_P = c(-1.5, 1.5)),
  max_draws = 250
)
stopifnot(abs(sum(can$classification) - 1) < 1e-8)
stopifnot(opt$boundary_probability >= 0, opt$boundary_probability <= 1)

p <- system.file("extdata", "briones_martinez_2002_efficiency.csv",
                 package = "bayesAgriFlow")
b <- utils::read.csv(p)
stopifnot(nrow(b) == 51L)

# 4. Spatiotemporal Models 1.2.
d2 <- bayes_teaching_data("spatiotemporal")
st <- bayes_spatiotemporal(d2, "yield", "x", "y", "day",
                           ~ treatment, subject = "plot_id")
mon <- bayes_st_monitor(d2, "x", "y", "day", "plot_id")
stopifnot(mon$n_locations == 30L, mon$n_times == 5L,
          mon$complete_location_time_fraction == 1)
S <- bayes_st_covariance(d2[1:20, ], "x", "y", "day",
                         spatial_range = 2, temporal_rho = .6,
                         spatial_sd = 1.2, nugget = .3)
stopifnot(max(abs(S - t(S))) < 1e-10)
stopifnot(min(eigen(S, symmetric = TRUE, only.values = TRUE)$values) > -1e-8)
stopifnot(bayes_plan(st)$chosen_engine == "brms")

# 5. Remote-Sensing Models 1.3.
d3 <- bayes_teaching_data("uav")
rs <- bayes_rs_data(d3, "x", "y", id = "plot_id", source = "uav")
stopifnot(nrow(rs$data) == 120L, rs$source == "uav")
z <- bayes_rs_indices(d3, "nir", "red", blue = "blue", red_edge = "red_edge")
stopifnot(all(is.finite(z$rs_ndvi)), all(z$rs_ndvi > -1 & z$rs_ndvi < 1))

caldat <- bayes_teaching_data("rs_calibration")
cal <- bayes_rs_calibrate(caldat, "ground_biomass", "uav_biomass",
                          draws = 500, seed = 20260826)
pr <- predict(cal, caldat[1:10, ])
stopifnot(nrow(pr) == 10L, all(is.finite(pr$mean)))

des3 <- bayes_rs_model(d3, "biomass", c("ndvi", "canopy_height"),
                       block = "block", spatial = FALSE)
stopifnot(bayes_plan(des3)$engine == "brms")

des_me <- bayes_rs_model(d3, "biomass", "ndvi",
                         predictor_sd = c(ndvi = "ndvi_se"), spatial = FALSE)
stopifnot(bayes_design_audit(des_me)$checks$remote_sensing_measurement_sd_positive)

fusdat <- bayes_teaching_data("sensor_fusion")
fus <- bayes_rs_fusion(
  fusdat, "biomass",
  list(uav = c("uav_ndvi", "height"), satellite = "sat_ndvi"),
  x_coord = "x", y_coord = "y"
)
stopifnot(all(c("uav_ndvi", "height", "sat_ndvi") %in% fus$roles$predictors))

# 6. Optional terra/sf interoperability.
if (requireNamespace("terra", quietly = TRUE)) {
  r <- terra::rast(nrows = 2, ncols = 2, nlyrs = 3,
                   xmin = 0, xmax = 2, ymin = 0, ymax = 2)
  terra::values(r) <- cbind(c(.2, .3, .4, .5),
                            c(.1, .1, .2, .2),
                            c(.05, .06, .07, .08))
  names(r) <- c("nir", "red", "blue")
  vi <- bayes_rs_indices(r, "nir", "red", blue = "blue",
                         indices = c("NDVI", "EVI"))
  stopifnot(inherits(vi, "SpatRaster"), terra::nlyr(vi) == 2L)
  pts <- data.frame(x = c(.5, 1.5), y = c(.5, 1.5))
  ex <- bayes_rs_extract(r, pts, "x", "y")
  stopifnot(nrow(ex) == 2L)
}

cat("\nCore/non-heavy consolidated runtime gates passed.\n")
cat("Heavy release gates still required: brms/CmdStan representative fits,\n")
cat("MCMC diagnostics/PPC, optional sf/terra full interoperability, all vignette renders,\n")
cat("R CMD build, and R CMD check --as-cran on the exact R-built tarball.\n")
