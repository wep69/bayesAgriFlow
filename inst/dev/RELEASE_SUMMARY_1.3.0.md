# bayesAgriFlow 1.3.0 release summary

## Scope

Version 1.3.0 adds the Remote-Sensing Bayesian Models module to the frozen 1.2.0 line. It is additive and preserves the previous public API.

## Public surface

- 136 exported functions;
- 26 registered S3 methods;
- 40 extensive English vignettes;
- 40 frozen simulated `agri_*.csv` teaching datasets;
- 36 BibTeX methodological references;
- 11 new remote-sensing exports.

## New capabilities

1. Analysis-ready UAV, satellite, proximal-sensor, and field-phenotyping provenance through `bayes_rs_data()`.
2. Optional `terra`/`sf` extraction without mandatory geospatial dependencies.
3. NDVI, EVI, SAVI, and NDRE calculation.
4. Lightweight sensor-reference calibration with approximate coefficient uncertainty.
5. Design-aware remote-sensing and phenotyping models with optional spatial GP and temporal structure.
6. Known predictor uncertainty through explicit latent `brms::mi()` submodels.
7. Explicit multi-sensor covariate fusion.
8. Posterior remote-sensing prediction and uncertainty summaries.
9. Map-ready posterior products and optional rasterization.
10. Matched-location posterior change between acquisition times.

## Scientific boundary

Version 1.3.0 does not attempt raw image processing. Orthomosaic construction, radiometric or atmospheric correction, cloud/shadow masking, segmentation, and georegistration remain upstream specialist operations. The Bayesian layer starts from analysis-ready scientific variables.

## Validation boundary

Static source validation passes in the development environment. R/Rscript and CmdStan are unavailable here. Full `testthat`, optional terra/sf runtime routes, brms/CmdStan sampling, all vignette renders, `R CMD build`, and `R CMD check --as-cran` on the exact R-built tarball remain local release gates.
