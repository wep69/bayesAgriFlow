# bayesAgriFlow 1.3.0 public consolidation

## Public release boundary

`bayesAgriFlow` 1.3.0 is the consolidated public line for the package in this release cycle. It includes the stable 1.0.0 API and the additive 1.1.0, 1.2.0, and 1.3.0 modules. Causal inference, mediation, path analysis, CFA, and SEM are intentionally outside this package boundary and are candidates for a separate companion package.

## Consolidated lineage

### 1.0.0: stable Bayesian agronomic workflow

The 1.0.0 baseline consolidates the former 0.1.0--0.6.0 development series. It covers randomized experimental designs, factorial and split-plot families, quantitative regression and ANCOVA, posterior biological and economic optima, mixed and repeated-measures models, GLMMs, nonlinear and flexible regression, spatial and genotype-by-environment models, multivariate and imperfect-observation workflows, Bayesian model uncertainty, model comparison, projection-predictive selection, prediction, explicit decision analysis, and reporting.

### 1.1.0: Advanced Experimental Designs

The 1.1.0 layer adds central composite and Box-Behnken designs, A/D/I/G candidate-set optimality, experimental-matrix efficiency, pseudoquadratic response surfaces, prior-informed design information, assurance, Bayesian response-surface fitting, posterior canonical analysis, bounded optima, ridge and steepest paths, multiresponse desirability, sequential augmentation, and optional `rsm` interoperability.

### 1.2.0: Spatiotemporal Models

The 1.2.0 layer adds explicit space-time design objects, two-dimensional Gaussian-process structure, temporal AR(1) workflows, separable covariance utilities, process-parameter summaries, prediction, forecasting, exceedance probabilities, matched-location temporal change, and monitoring diagnostics.

### 1.3.0: Remote-Sensing Bayesian Models

The 1.3.0 layer adds analysis-ready UAV, satellite, proximal-sensor, and field-phenotyping workflows, optional `terra`/`sf` interoperability, vegetation indices, sensor calibration, remote-sensing model constructors, multi-sensor fusion, known predictor measurement-error propagation, posterior phenotyping, uncertainty summaries, map-ready products, and posterior change analysis.

## Public surface at consolidation

- Version: 1.3.0
- Exported functions: 136
- Registered S3 methods: 26
- Extensive English vignettes: 40
- Frozen simulated teaching datasets: 40 `agri_*.csv` files
- Additional benchmark asset: `briones_martinez_2002_efficiency.csv`
- Primary optional Bayesian backend: `brms` with `cmdstanr`/CmdStan
- Optional geospatial interoperability: `terra`, `sf`
- Optional response-surface interoperability: `rsm`, `AlgDesign`

## Stability rule

No public function from 1.0.0 through 1.2.0 is intentionally removed in 1.3.0. The 1.3.0 release is additive. Existing analysis scripts should continue to use the same design-first workflow unless an explicitly new 1.1--1.3 capability is requested.

## Release-validation rule

A deterministic development snapshot is not the final R release artifact. The authoritative release candidate is the tarball produced locally by `R CMD build` from the validated source tree. `R CMD check --as-cran` must be run on that exact R-built tarball. Static validation, source hashes, and non-R archive checks are necessary but are not substitutes for runtime and CRAN-style validation.
