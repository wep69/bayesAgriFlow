# Local validation of bayesAgriFlow 1.3.0

## 1. Freeze and verify the input

Start from the supplied frozen development tarball and verify its SHA-256 sidecar before extraction. Do not edit the frozen archive in place.

## 2. Install validation dependencies

Use R >= 4.2 and install the package's ordinary test/documentation dependencies. For the full 1.3.0 gate also configure `brms`, `cmdstanr`, and CmdStan. Install optional `terra` and `sf` when validating the geospatial interoperability routes.

## 3. Run source and unit tests

```r
library(testthat)
test_dir("tests/testthat")
```

The full historical suite must pass, not only `test-remote-sensing-1.3.R`.

## 4. Validate analysis-ready data and indices

```r
d <- bayes_teaching_data("uav")
rs <- bayes_rs_data(d, "x", "y", id = "plot_id", source = "uav")
z <- bayes_rs_indices(d, "nir", "red", blue = "blue", red_edge = "red_edge")
stopifnot(nrow(rs$data) == 120L)
stopifnot(all(is.finite(z$rs_ndvi)))
```

Verify formulas independently on selected rows.

## 5. Validate calibration

```r
c <- bayes_teaching_data("rs_calibration")
cal <- bayes_rs_calibrate(c, "ground_biomass", "uav_biomass", draws = 1000)
print(cal)
print(head(predict(cal, c)))
```

Confirm finite coefficient draws and reproducibility under a fixed seed.

## 6. Optional terra/sf gate

Create a small synthetic `SpatRaster`, calculate at least NDVI and EVI, extract values to point coordinates and a polygon, and convert a regular posterior grid to a raster. If `sf` is installed, repeat extraction using an sf geometry. Verify values against direct terra calculations.

## 7. brms/CmdStan gate

First fit a lightweight nonspatial model:

```r
d <- bayes_teaching_data("uav")
des <- bayes_rs_model(d, "biomass", c("ndvi", "canopy_height"), block = "block", spatial = FALSE)
fit <- bayes_fit(des, engine = "brms", compute = bayes_compute(backend = "cmdstanr", chains = 4))
bayes_diagnose(fit)
bayes_pp_check(fit)
```

Then validate the measurement-error route:

```r
des_me <- bayes_rs_model(d, "biomass", "ndvi", predictor_sd = c(ndvi = "ndvi_se"), spatial = FALSE)
fit_me <- bayes_fit(des_me, engine = "brms", compute = bayes_compute(backend = "cmdstanr", chains = 4))
bayes_diagnose(fit_me)
```

Finally fit one spatial or spatiotemporal remote-sensing model. Confirm acceptable R-hat/ESS, no unexplained divergences, and scientifically plausible PPCs.

## 8. Prediction and mapping gate

Validate posterior mean predictions, predictive observations, threshold probability, map-ready posterior SD, and matched-location change. Confirm row ordering and coordinates survive every transformation.

## 9. Render all vignettes

Render all 40 vignettes, including v36-v39, against the installed package. Heavy examples remain `eval=FALSE` in source but developer validation should execute representative code separately.

## 10. Build and CRAN-style check

```sh
R CMD build bayesAgriFlow
R CMD check --as-cran bayesAgriFlow_1.3.0.tar.gz
```

The tarball passed to `R CMD check --as-cran` must be exactly the tarball produced by `R CMD build`. A deterministic development archive created outside R is not a substitute for this final gate.
