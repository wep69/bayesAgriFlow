# API stability policy for 1.1.0

The 1.0.0 public API remains stable. Version 1.1.0 adds new response-surface design and analysis functions without removing existing exports. New classes `bayes_rsm_design`, `bayes_rsm_audit`, `bayes_rsm_canonical`, and `bayes_rsm_optimum` participate in the existing print/fit/predict workflow where applicable. Breaking changes are not permitted inside the 1.x line without a documented deprecation path.
