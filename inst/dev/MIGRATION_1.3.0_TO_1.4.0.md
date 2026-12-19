# Migration 1.3.0 -> 1.4.0

No breaking changes. Install with
`remotes::install_github("wep69/bayesAgriFlow", dependencies = TRUE, build_vignettes = TRUE, upgrade = "never", force = FALSE)`.
New entry points: `bayes_start()`, `bayes_find()`, `bayes_glossary()`; new
calibration/SBC/conformal workflows are documented in vignettes v40--v42.
Optional engines (brms/CmdStan/RStan/PyMC) remain opt-in and are never
installed silently.
