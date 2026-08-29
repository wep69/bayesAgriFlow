# bayesAgriFlow 1.3.0 static validation

**Result: 75 PASS, 0 FAIL.**

This is static/source validation only. It is not a substitute for R runtime tests, brms/CmdStan sampling, vignette rendering, `R CMD build`, or `R CMD check --as-cran`.

| Check | Result | Detail |
|---|---|---|
| DESCRIPTION version 1.3.0 | PASS |  |
| Maintainer email confirmed | PASS |  |
| terra and sf optional Suggests | PASS |  |
| 136 public exports | PASS | 136 |
| 26 registered S3 methods | PASS | 26 |
| 1.2.0 exports preserved | PASS | 0 missing |
| 1.2.0 S3 methods preserved | PASS | 0 missing |
| 11 remote-sensing exports | PASS | bayes_rs_data,bayes_rs_extract,bayes_rs_indices,bayes_rs_calibrate,bayes_rs_model,bayes_rs_fusion,bayes_rs_phenotype,bayes_rs_predict,bayes_rs_uncertainty,bayes_rs_map,bayes_rs_change |
| All exports have function definitions | PASS |  |
| All S3 methods defined | PASS |  |
| R delimiter/string static screen | PASS |  |
| No pre-1.3 runtime package_version constants | PASS |  |
| No hardcoded Windows personal paths | PASS |  |
| Remote data provenance object | PASS |  |
| Raster extraction delegates to terra | PASS |  |
| Vegetation index guards explicit bands | PASS |  |
| NDVI EVI SAVI NDRE implemented | PASS |  |
| Calibration coefficient draws implemented | PASS |  |
| Known predictor uncertainty is explicit | PASS |  |
| Remote measurement-error brms mi route | PASS |  |
| Remote spatial GP compiler | PASS |  |
| Remote AR1 compiler | PASS |  |
| Capability registry includes remote_sensing | PASS |  |
| Fusion source mapping implemented | PASS |  |
| Posterior uncertainty function implemented | PASS |  |
| Map-ready output implemented | PASS |  |
| Matched-location change implemented | PASS |  |
| Rd aliases cover all exports | PASS |  |
| Remote manual has arguments and details | PASS |  |
| bayes_rs_data has at least 3 manual examples | PASS | 4 |
| bayes_rs_extract has at least 3 manual examples | PASS | 4 |
| bayes_rs_indices has at least 3 manual examples | PASS | 4 |
| bayes_rs_calibrate has at least 3 manual examples | PASS | 4 |
| bayes_rs_model has at least 3 manual examples | PASS | 4 |
| bayes_rs_fusion has at least 3 manual examples | PASS | 4 |
| bayes_rs_phenotype has at least 3 manual examples | PASS | 4 |
| bayes_rs_predict has at least 3 manual examples | PASS | 4 |
| bayes_rs_uncertainty has at least 3 manual examples | PASS | 4 |
| bayes_rs_map has at least 3 manual examples | PASS | 4 |
| bayes_rs_change has at least 3 manual examples | PASS | 4 |
| Remote test file present | PASS |  |
| Remote tests cover indices | PASS |  |
| Remote tests cover calibration | PASS |  |
| Remote tests cover measurement | PASS |  |
| Remote tests cover fusion | PASS |  |
| Remote tests cover temporal | PASS |  |
| Remote tests cover capability | PASS |  |
| 40 teaching datasets | PASS | 40 |
| Teaching metadata uses consolidated datasets registry | PASS | seed,status,datasets |
| Teaching metadata covers all CSVs | PASS | 40 |
| agri_uav.csv row count | PASS | 120 |
| agri_satellite.csv row count | PASS | 240 |
| agri_sensor_fusion.csv row count | PASS | 100 |
| agri_rs_calibration.csv row count | PASS | 120 |
| agri_spatiotemporal.csv row count | PASS | 150 |
| agri_st_monitoring.csv row count | PASS | 144 |
| 40 vignettes | PASS | 40 |
| All vignettes >=300 source lines | PASS | [] |
| Unique VignetteIndexEntry values | PASS | 40/40 |
| Vignette code fences balanced | PASS |  |
| Vignette citations resolve | PASS |  |
| Remote references in BibTeX | PASS |  |
| Remote references in RIS | PASS |  |
| Remote references double-source ledger | PASS |  |
| Developer asset CONSOLIDATION_1.3.0.md | PASS |  |
| Developer asset API_STABILITY_1.3.0.md | PASS |  |
| Developer asset MIGRATION_1.2.0_TO_1.3.0.md | PASS |  |
| Developer asset RELEASE_CHECKLIST_1.3.0.md | PASS |  |
| Developer asset LOCAL_VALIDATION_1.3.0.md | PASS |  |
| Developer asset RUNTIME_VALIDATION_1.3.0.R | PASS |  |
| Developer asset API_INVENTORY_1.3.0.csv | PASS |  |
| README documents 1.3.0 | PASS |  |
| NEWS documents 1.3.0 | PASS |  |
| README states preprocessing boundary | PASS |  |
| Runtime gate explicitly not claimed | PASS |  |
