# Migration from 1.2.0 to 1.3.0

No migration is required for existing 1.2.0 code. The 1.3.0 release adds a new `remote_sensing` design type and related utilities.

## New optional dependencies

`terra` and `sf` appear in Suggests for explicit raster/vector interoperability. Plot-level data-frame workflows do not require them.

## Recommended new workflow

1. Complete sensor-specific preprocessing upstream.
2. Freeze an analysis-ready table or raster.
3. Use `bayes_rs_data()` to record roles and provenance.
4. Calculate indices only when scientifically justified.
5. Declare the response model with `bayes_rs_model()` or `bayes_rs_phenotype()`.
6. Use `predictor_sd` when known feature uncertainty is available.
7. Fit through the common `bayes_fit()` interface.
8. Diagnose the posterior before creating maps.
9. Use `bayes_rs_uncertainty()`, `bayes_rs_map()`, and `bayes_rs_change()` for explicit posterior products.
