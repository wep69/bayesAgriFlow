# Local validation of bayesAgriFlow 1.2.0

## Core gate
Run the full 1.1.0 suite plus `tests/testthat/test-spatiotemporal-1.2.R`.

## Spatiotemporal runtime gate
```r
d <- bayes_teaching_data("spatiotemporal")
des <- bayes_spatiotemporal(d,"yield","x","y","day",~treatment,subject="plot_id")
mon <- bayes_st_monitor(des)
fit <- bayes_fit(des, engine="brms", compute=bayes_compute(backend="cmdstanr"))
bayes_diagnose(fit)
bayes_st_parameters(fit)
bayes_st_predict(fit)
bayes_st_exceedance(fit,6)
```
Confirm finite posterior output, acceptable R-hat/ESS, no unexplained divergences, plausible length scale and AR parameter, and calibrated PPC.

## Covariance gate
Check symmetry, diagonal, and non-negative eigenvalues within numerical tolerance for `bayes_st_covariance()`.

## Vignette and release gate
Render all 36 vignettes, then run `R CMD build` and `R CMD check --as-cran` on the exact R-built tarball.
