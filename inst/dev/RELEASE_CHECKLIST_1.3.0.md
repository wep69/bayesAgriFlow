# Release checklist for consolidated bayesAgriFlow 1.3.0

## Integrity and metadata

- [ ] Verify the supplied frozen development tarball SHA-256 before extraction.
- [ ] Confirm `DESCRIPTION` version is 1.3.0.
- [ ] Confirm maintainer metadata and URLs.
- [ ] Confirm the public package boundary stops at 1.3.0.
- [ ] Confirm no causal/mediation/SEM code was merged into this release.

## Public surface

- [ ] Confirm 136 exports.
- [ ] Confirm 26 registered S3 methods.
- [ ] Confirm all historical 1.0.0--1.2.0 exports remain available.
- [ ] Confirm every export has an Rd alias.
- [ ] Confirm 40 teaching `agri_*.csv` files plus the separate Briones-Martínez benchmark asset.
- [ ] Confirm 40 vignette source files and unique `VignetteIndexEntry` values.

## Complete test suite

- [ ] Install into a clean validation library.
- [ ] Run the full `tests/testthat` suite.
- [ ] Run the stable 1.0.0 native smoke workflow.
- [ ] Run Advanced Experimental Designs/RSM checks.
- [ ] Check the Briones-Martínez benchmark values.
- [ ] Run Spatiotemporal covariance and monitoring checks.
- [ ] Run Remote-Sensing provenance/index/calibration/fusion checks.

## Optional scientific capabilities

- [ ] Test `rsm`/`AlgDesign` routes when installed.
- [ ] Test `terra` raster index, extraction, and rasterization routes.
- [ ] Test `sf` geometry extraction and CRS preservation.
- [ ] Configure `brms` + `cmdstanr` + CmdStan.
- [ ] Fit a representative nonspatial Bayesian model.
- [ ] Fit a representative spatial or spatiotemporal model.
- [ ] Fit a known predictor-measurement-error remote-sensing model.
- [ ] Inspect R-hat, ESS, MCSE, divergences, treedepth, and PPCs.
- [ ] Run prior-sensitivity checks on representative models.

## Documentation

- [ ] Render all 40 vignettes against the installed package.
- [ ] Visually inspect rendered HTML outputs.
- [ ] Confirm README/NEWS/consolidation docs consistently describe 1.3.0.
- [ ] Confirm heavy vignette examples remain appropriately guarded while representative heavy workflows have been run separately.

## Release artifact

- [ ] Run `R CMD build bayesAgriFlow`.
- [ ] Record the SHA-256 of the exact R-built tarball.
- [ ] Run `R CMD check --as-cran` on that exact tarball.
- [ ] Review the full check log.
- [ ] Resolve or explicitly classify every ERROR/WARNING/NOTE.
- [ ] Reinstall the exact checked tarball into a fresh library and run a compact smoke test.
- [ ] Archive the tarball, hash, check logs, session information, CmdStan version, test log, vignette log, and validation notes.
