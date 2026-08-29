# API stability policy for 1.3.0

The 1.3.0 release is additive. Existing 1.0.0-1.2.0 exports retain their names and intended contracts. The new remote-sensing surface consists of eleven exports: `bayes_rs_data()`, `bayes_rs_extract()`, `bayes_rs_indices()`, `bayes_rs_calibrate()`, `bayes_rs_model()`, `bayes_rs_fusion()`, `bayes_rs_phenotype()`, `bayes_rs_predict()`, `bayes_rs_uncertainty()`, `bayes_rs_map()`, and `bayes_rs_change()`.

Optional geospatial packages are capabilities, not mandatory dependencies. No function may install or activate `terra`, `sf`, brms, CmdStan, or another backend silently.

Remote-sensing products are treated as measurements. API names must not imply that image-derived features are error-free biological truth.
