# Detailed local validation of bayesAgriFlow 1.3.0

This protocol validates the complete consolidated public line: 1.0.0 core + 1.1.0 Advanced Experimental Designs + 1.2.0 Spatiotemporal Models + 1.3.0 Remote-Sensing Bayesian Models.

The objective is not merely to confirm that the package installs. The final local gate must verify source integrity, API preservation, unit and integration tests, numerical behavior, optional backend routes, representative Bayesian sampling, vignette rendering, documentation, and the exact R-built tarball.

## 0. Validation principles

1. Keep the supplied frozen development archive immutable.
2. Work in a new validation directory.
3. Record R version, operating system, package versions, compiler/toolchain information, CmdStan version, and CPU information.
4. Fix random seeds for reproducible validation examples.
5. Run the complete historical test suite, not only the latest module tests.
6. Treat optional dependencies as explicit validation capabilities. Do not silently install or activate them.
7. Do not call a source snapshot "CRAN-ready" until `R CMD check --as-cran` passes on the exact tarball produced by `R CMD build`.
8. Archive the logs and the exact checked tarball.

## 1. Recommended software

Minimum package requirement:

- R >= 4.2.0

For a full local scientific/release gate, also prepare:

- a matching R build toolchain (Rtools on Windows; compiler/build tools on Linux/macOS);
- `testthat`, `knitr`, `rmarkdown`;
- `posterior`, `bayestestR`, `bayesplot`;
- `brms`, `cmdstanr`, and a working CmdStan installation;
- `loo`, `projpred`, `bridgesampling`, `BayesFactor`, `BFpack` when testing their optional routes;
- `rsm`, `AlgDesign` for Advanced Experimental Designs cross-checks;
- `terra`, `sf` for geospatial/remote-sensing interoperability;
- `lme4`, `mgcv`, `emmeans` for selected crosswalk and flexible-model routes;
- `reticulate` plus the separately configured Python environment only if PyMC/PyMC-BART routes are being validated.

The package must remain installable when optional heavy dependencies are absent. Full capability validation is a separate, stronger gate.

## 2. Create an isolated validation directory

### Windows PowerShell

```powershell
$Root = "D:\\bayesAgriFlow_validation_1.3.0"
New-Item -ItemType Directory -Force -Path $Root | Out-Null
Set-Location $Root
```

### Linux/macOS

```sh
mkdir -p ~/bayesAgriFlow_validation_1.3.0
cd ~/bayesAgriFlow_validation_1.3.0
```

Copy the frozen `bayesAgriFlow_1.3.0.tar.gz` and its `.sha256` sidecar into this directory.

## 3. Verify SHA-256 before extraction

### Windows PowerShell

```powershell
Get-FileHash .\bayesAgriFlow_1.3.0.tar.gz -Algorithm SHA256
Get-Content .\bayesAgriFlow_1.3.0.tar.gz.sha256
```

The computed hash must exactly match the sidecar.

### Linux/macOS

```sh
sha256sum -c bayesAgriFlow_1.3.0.tar.gz.sha256
```

If the checksum fails, stop. Do not validate a modified or corrupted snapshot.

## 4. Extract without modifying the archive

```sh
tar -xzf bayesAgriFlow_1.3.0.tar.gz
cd bayesAgriFlow
```

Confirm:

```r
read.dcf("DESCRIPTION")[, "Version"]
```

Expected value:

```text
1.3.0
```

Also verify the maintainer information in `DESCRIPTION` before release.

## 5. Capture the environment

From R:

```r
writeLines(capture.output(sessionInfo()), "VALIDATION_sessionInfo.txt")
writeLines(capture.output(Sys.info()), "VALIDATION_SysInfo.txt")
writeLines(capture.output(parallel::detectCores(logical = TRUE)),
           "VALIDATION_CPU.txt")
```

If `cmdstanr` is installed:

```r
cmdstanr::check_cmdstan_toolchain(fix = FALSE)
cmdstanr::cmdstan_version()
```

Save the output.

## 6. Install ordinary validation dependencies

A practical R setup is:

```r
install.packages(c(
  "testthat", "knitr", "rmarkdown", "posterior", "bayestestR",
  "bayesplot", "brms", "loo", "projpred", "bridgesampling",
  "BayesFactor", "emmeans", "lme4", "mgcv", "rsm", "AlgDesign",
  "terra", "sf", "reticulate"
))
```

Install `cmdstanr` by the route appropriate to the local R installation and then install CmdStan. After installation, require:

```r
cmdstanr::check_cmdstan_toolchain()
cmdstanr::cmdstan_version()
```

to complete successfully.

Do not make Python/PyMC a prerequisite for the ordinary R package installation. Validate that route separately only if it is intended to be enabled on the target machine.

## 7. Source-level API checks

Before installation, verify the public surface:

```r
ns <- readLines("NAMESPACE")
length(grep("^export\\(", ns))
length(grep("^S3method\\(", ns))
```

Expected:

```text
136 exports
26 S3 methods
```

Confirm that all 40 vignette sources exist:

```r
length(list.files("vignettes", pattern = "\\.Rmd$"))
```

Expected: `40`.

Confirm teaching-data assets:

```r
length(list.files("inst/extdata", pattern = "^agri_.*\\.csv$"))
```

Expected: `40` teaching datasets. `briones_martinez_2002_efficiency.csv` is a separate benchmark asset and should not be counted as a teaching dataset.

## 8. Install the source package in a clean library

Create a temporary library:

```r
lib <- file.path(getwd(), "_validation_library")
dir.create(lib, showWarnings = FALSE)
.libPaths(c(lib, .libPaths()))
```

From the shell, while in the parent directory of the source tree:

```sh
R CMD INSTALL --preclean --clean bayesAgriFlow
```

Then in R:

```r
library(bayesAgriFlow)
packageVersion("bayesAgriFlow")
bayes_capabilities()
bayes_compute_info()
```

The package version must be `1.3.0`.

## 9. Run the complete testthat suite

From the source root:

```r
library(testthat)
test_dir("tests/testthat", reporter = "summary")
```

Save output:

```r
sink("VALIDATION_testthat.log", split = TRUE)
test_dir("tests/testthat", reporter = "summary")
sink()
```

Every historical test file must be included. This verifies the core 1.0.0 API and the 1.1--1.3 additions together.

## 10. Core 1.0.0 smoke gate

Run at least one simple native workflow that does not need Stan:

```r
library(bayesAgriFlow)
set.seed(20260826)

d <- bayes_teaching_data("rcbd")
des <- bayes_rcbd(
  data = d,
  response = "yield",
  treatment = "cultivar",
  block = "block"
)

audit <- bayes_design_audit(des)
fit <- bayes_fit(des, engine = "native", draws = 2000, seed = 20260826)
sum <- bayes_summary(fit)
pred <- bayes_predict(fit)

stopifnot(inherits(des, "bayes_design"))
stopifnot(inherits(fit, "bayes_fit"))
stopifnot(!is.null(sum))
stopifnot(!is.null(pred))
```

Also exercise representative functionality from mixed/GLMM, nonlinear/flexible, complex-data, model-comparison, and decision modules through the package tests and at least one representative runtime example for each optional backend that will be supported locally.

## 11. Advanced Experimental Designs 1.1.0 gate

### CCD geometry

```r
ccd <- bayes_ccd(c("x1", "x2"), center_points = 5)
a <- bayes_rsm_audit(ccd)
stopifnot(a$estimable, a$rank == 6L)
```

### Self-relative efficiency

```r
e <- bayes_design_efficiency(ccd, ccd, style = "standard")
stopifnot(abs(e$relative_A - 1) < 1e-10)
stopifnot(abs(e$relative_D - 1) < 1e-10)
stopifnot(abs(e$relative_I - 1) < 1e-10)
```

### Native Bayesian RSM

```r
d <- bayes_teaching_data("ccd")
rsm_des <- bayes_rsm(d, "yield", c("coded_N", "coded_P"))
rsm_fit <- bayes_fit(rsm_des, engine = "native", draws = 2000, seed = 20260826)
can <- bayes_rsm_canonical(rsm_fit)
opt <- bayes_rsm_optimum(
  rsm_fit,
  bounds = list(coded_N = c(-1.5, 1.5), coded_P = c(-1.5, 1.5))
)
stopifnot(abs(sum(can$classification) - 1) < 1e-8)
stopifnot(opt$boundary_probability >= 0, opt$boundary_probability <= 1)
```

### Published benchmark asset

```r
p <- system.file("extdata", "briones_martinez_2002_efficiency.csv",
                 package = "bayesAgriFlow")
b <- read.csv(p)
stopifnot(nrow(b) == 51L)
stopifnot(abs(max(b$relative_integrated_variance_efficiency[b$factors == 2]) - 1.2968) < 1e-8)
stopifnot(abs(max(b$relative_integrated_variance_efficiency[b$factors == 3]) - 1.17365) < 1e-8)
```

If `rsm` is installed, also run the optional response-surface cross-checks.

## 12. Spatiotemporal Models 1.2.0 gate

### Design and monitoring

```r
d <- bayes_teaching_data("spatiotemporal")
st <- bayes_spatiotemporal(
  d, "yield", "x", "y", "day",
  ~ treatment,
  subject = "plot_id"
)
mon <- bayes_st_monitor(d, "x", "y", "day", "plot_id")
stopifnot(mon$n_locations == 30L)
stopifnot(mon$n_times == 5L)
stopifnot(mon$complete_location_time_fraction == 1)
```

### Covariance matrix

```r
S <- bayes_st_covariance(
  d[1:20, ], "x", "y", "day",
  spatial_range = 2,
  temporal_rho = 0.6,
  spatial_sd = 1.2,
  nugget = 0.3
)
stopifnot(max(abs(S - t(S))) < 1e-10)
stopifnot(min(eigen(S, symmetric = TRUE, only.values = TRUE)$values) > -1e-8)
```

### Heavy Bayesian space-time gate

Fit at least one small `brms`/CmdStan model using the package's space-time design route. Record:

- R-hat;
- bulk and tail ESS;
- MCSE;
- divergences;
- max-treedepth events;
- posterior predictive checks;
- spatial-range and temporal-persistence summaries.

Do not accept a model merely because sampling completed.

## 13. Remote-Sensing Models 1.3.0 gate

### Analysis-ready data and provenance

```r
d <- bayes_teaching_data("uav")
rs <- bayes_rs_data(d, "x", "y", id = "plot_id", source = "uav")
stopifnot(nrow(rs$data) == 120L)
stopifnot(rs$source == "uav")
```

### Vegetation indices

```r
z <- bayes_rs_indices(
  d,
  nir = "nir",
  red = "red",
  blue = "blue",
  red_edge = "red_edge"
)
stopifnot(all(is.finite(z$rs_ndvi)))
stopifnot(all(z$rs_ndvi > -1 & z$rs_ndvi < 1))
```

Independently recalculate NDVI on selected rows using:

```r
(d$nir - d$red) / (d$nir + d$red)
```

and compare numerically.

### Calibration

```r
c <- bayes_teaching_data("rs_calibration")
cal <- bayes_rs_calibrate(
  c,
  reference = "ground_biomass",
  sensor = "uav_biomass",
  draws = 1000,
  seed = 20260826
)
pr <- predict(cal, c[1:10, ])
stopifnot(nrow(pr) == 10L)
stopifnot(all(is.finite(pr$mean)))
```

### terra/sf interoperability

If `terra` is installed, create a small synthetic raster, compute NDVI/EVI, extract to point coordinates and polygons, and create a raster from a regular posterior grid. Compare selected outputs with direct `terra` calculations.

If `sf` is installed, repeat extraction using an `sf` geometry and verify the same coordinate reference system is preserved.

### Known sensor-error route

```r
des_me <- bayes_rs_model(
  d,
  response = "biomass",
  predictors = "ndvi",
  predictor_sd = c(ndvi = "ndvi_se"),
  spatial = FALSE
)
a <- bayes_design_audit(des_me)
stopifnot(a$checks$remote_sensing_measurement_sd_positive)
```

Fit this route with `brms`/CmdStan and confirm that the predictor uncertainty is represented through the intended latent measurement-error model.

### Sensor fusion

```r
f <- bayes_teaching_data("sensor_fusion")
fus <- bayes_rs_fusion(
  f,
  "biomass",
  sources = list(
    uav = c("uav_ndvi", "height"),
    satellite = "sat_ndvi"
  ),
  x_coord = "x",
  y_coord = "y"
)
stopifnot(all(c("uav_ndvi", "height", "sat_ndvi") %in% fus$roles$predictors))
```

## 14. MCMC quality gate

For every representative Stan model used for release validation, require a documented diagnostic review. At minimum inspect:

```r
bayes_diagnose(fit)
bayes_pp_check(fit)
```

Recommended release expectations are:

- R-hat approximately 1.00 and below 1.01 for monitored parameters;
- adequate bulk/tail ESS for the scientific quantities being reported;
- no unexplained divergent transitions;
- no unexplained max-treedepth saturation;
- acceptable Monte Carlo error relative to posterior uncertainty;
- posterior predictive behavior consistent with the observed scientific structure.

If diagnostics fail, modify model specification, priors, parameterization, or computation controls and refit. Do not simply increase iterations to hide structural problems.

## 15. Numerical-control gate

For selected representative fits, repeat the model with at least one stronger computational setting. For example:

```r
ctrl <- bayes_compute(
  backend = "cmdstanr",
  chains = 4,
  parallel_chains = 4,
  n_cpus = 4
)
```

Then repeat with a different seed and, when supported by the wrapper/backend, stricter sampler controls. Confirm that substantive conclusions and posterior summaries are stable within Monte Carlo uncertainty.

## 16. Prior and sensitivity gate

For representative models:

1. document the prior;
2. run prior-predictive checks where supported;
3. fit at least one reasonable alternative prior;
4. compare the scientific conclusions;
5. record whether conclusions depend materially on the prior choice.

Do not use Bayes factors without recording the prior used for the competing hypotheses/models.

## 17. Prediction gate

Exercise:

- in-sample posterior mean predictions;
- predictive observations where supported;
- new-data prediction;
- RSM prediction at new factor combinations;
- space-time prediction/forecasting;
- remote-sensing posterior prediction;
- threshold/exceedance probabilities;
- map-ready posterior SD/CrI products;
- matched-location change.

Verify row identity, coordinates, time, factor levels, and units after each transformation.

## 18. Render all 40 vignettes

Install the package first. Then render the vignettes against the installed package, not by sourcing internal R files.

A simple validation loop is:

```r
files <- sort(list.files("vignettes", pattern = "\\.Rmd$", full.names = TRUE))
stopifnot(length(files) == 40L)

dir.create("_vignette_validation", showWarnings = FALSE)
for (f in files) {
  message("Rendering: ", basename(f))
  rmarkdown::render(
    f,
    output_dir = "_vignette_validation",
    quiet = FALSE,
    envir = new.env(parent = globalenv())
  )
}
```

Heavy chunks intentionally stored with `eval=FALSE` should remain so for normal vignette builds, but representative heavy workflows must have already been executed separately during runtime validation.

Visually inspect the rendered HTML files for:

- broken figures;
- clipped tables;
- malformed equations;
- stale version statements;
- missing citations;
- code/output mismatch;
- broken internal links.

## 19. Documentation consistency gate

From R, run documentation tools if available:

```r
# If roxygen2 is used to regenerate docs:
# roxygen2::roxygenise()
```

Then inspect changes. Regeneration should not unexpectedly change the public API.

Check that:

- every exported function has an Rd alias;
- examples remain valid;
- README and NEWS state version 1.3.0;
- the public scope stops at Remote-Sensing Bayesian Models;
- no causal/mediation/SEM code is present in this package release.

## 20. R CMD build

Run from the parent directory of the source tree:

```sh
R CMD build bayesAgriFlow
```

This creates the authoritative R-built source tarball, normally:

```text
bayesAgriFlow_1.3.0.tar.gz
```

Record its SHA-256 immediately.

### Windows PowerShell

```powershell
Get-FileHash .\bayesAgriFlow_1.3.0.tar.gz -Algorithm SHA256
```

### Linux/macOS

```sh
sha256sum bayesAgriFlow_1.3.0.tar.gz
```

## 21. R CMD check on the exact R-built tarball

Run:

```sh
R CMD check --as-cran bayesAgriFlow_1.3.0.tar.gz
```

Do not rebuild between `R CMD build` and this check. The checked tarball must be exactly the artifact whose hash was recorded in the previous step.

Review the complete log, not only the final status line.

The target release gate is:

```text
0 ERRORs
0 WARNINGs
0 unexpected NOTEs
```

Any NOTE must be understood and explicitly classified before release.

## 22. Install and retest the R-built tarball

Install the exact checked artifact into a fresh library:

```sh
R CMD INSTALL --preclean --clean bayesAgriFlow_1.3.0.tar.gz
```

Then run a compact post-install smoke test:

```r
library(bayesAgriFlow)
stopifnot(packageVersion("bayesAgriFlow") == "1.3.0")
stopifnot(nrow(bayes_capabilities()) > 0)
head(bayes_teaching_data("rcbd"))
head(bayes_teaching_data("uav"))
```

## 23. Final archive

Keep together:

- exact R-built tarball;
- SHA-256 of that tarball;
- complete `R CMD check --as-cran` directory/log;
- `sessionInfo()`;
- CmdStan version and toolchain check;
- package dependency versions;
- testthat log;
- representative MCMC diagnostic output;
- vignette-render log;
- this validation protocol;
- any deviations and their justification.

## 24. Release decision

Only mark the consolidated 1.3.0 release as locally validated after all mandatory gates applicable to the intended release configuration have passed.

A development archive passing static validation is a verified source snapshot, not a substitute for the local R-built/check-tested release artifact.
