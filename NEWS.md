# bayesAgriFlow 1.5.0 (development)

## New estimand modules

* Two-part (hurdle/zero-inflated) families via explicit brms backend,
  composition estimands with overdispersion inflation, and yield-risk
  quantile estimands from predictive draws.
* Prior elicitation by quantile matching, linear pooling, prior-data
  conflict screening and targeted posterior predictive checks.
* Generic time-to-event models with interval censoring and a cure
  fraction (germination-specific workflows remain in germinaFlow).
* Dose-response curves (log-logistic, Brain-Cousens, Cedergreen) with
  ED estimands, hormesis probability and dose decisions under a
  declared loss.
* AMMI stability indices B-WAAS/B-WAASY/SM from posterior draws and
  genotype selection probabilities.
* Many-facet ordinal rater model with latent severity estimands, and
  sequential monitoring by pre-registered rules with simulation.
* Six new simulated teaching datasets; vignettes v43-v48.
* Meta-analysis / network meta-analysis deliberately out of scope.

# bayesAgriFlow 1.4.1

* Fix `bayes_st_forecast()` (and `bayes_predict()` on new spatiotemporal
  data): prediction data now regains the internal consecutive time index
  used by the brms AR(1) term, with future times extending the index by
  the fitted time spacing. Previously any forecast on user-supplied
  `newdata` aborted inside brms with a missing `.baf_st_time_index`
  column. Regression test added.
* README gains five self-contained worked examples with figures and
  result tables (one qualitative factor, two qualitative factors,
  qualitative x quantitative regression, spatiotemporal, GP surface).

# bayesAgriFlow 1.4.0

Consolidated GitHub release of the 1.3.0.90xx development line (156 exports,
26 S3 registrations, 45 vignettes). Highlights relative to 1.3.0:

* Guided entry points (`bayes_start()`, `bayes_find()`, `bayes_glossary()`)
  with bilingual start vignettes.
* Predictive calibration, simulation-based calibration (native and
  sequential), conformal and online calibration, and batch/strata
  calibration workflows.
* Publication-ready tables, visual exploration and export helpers.
* Optional engines executed end to end (brms with CmdStan and RStan,
  approximate GP under both backends, LOO/stacking, PyMC-BART), with the
  PyMC LOO path fixed for arviz >= 1.0; PyMC-BART remains below the
  diagnostic gates at the kit configuration and Windows validation remains
  manual (see `inst/validation/`).
* Labelled triple examples for all 156 exported functions, expanded
  calibration/SBC vignettes (v40--v42), executable remote-sensing vignettes
  (v36--v39), a 10-page cheatsheet with a complete function map, and shipped
  local-validation and quality-gate records.

Development entries 1.3.0.9011--1.3.0.9013 below record how this release was
built and validated.

# bayesAgriFlow 1.3.0.9013

* Execute the optional engines end to end: brms with CmdStan and RStan
  (including the approximate GP, which now completes under both backends),
  LOO/stacking under both, and PyMC-BART. The hierarchical kit model is
  marginal against the R-hat < 1.01 gate at the kit draw count and passes
  with twice the draws; PyMC-BART remains below the diagnostic gates at the
  kit configuration. Windows validation remains manual.
* Fix the PyMC LOO path for arviz >= 1.0 (`elpd_loo`/`p_loo` renamed to
  `elpd`/`p`) and replace the deprecated `idata_kwargs` log-likelihood
  request with an explicit `pm.compute_log_likelihood()` call.
* Add labelled triple examples to the remaining 39 exported functions
  (156/156 now carry Example 1/2/3) and expand vignettes v40--v42.
* Report optional-engine versions in `bayes_compute_info()` without loading
  their namespaces (about 5 s to about 2 s with all engines installed).
* Ship a 10-page cheatsheet for the current API with a function map,
  LOCAL_VALIDATION.md, a quality-gates register and the Windows guide
  under `inst/`. A vignette execution audit is recorded: most advanced
  vignette chunks still do not run at build time (see
  `inst/validation/auditoria-eval-false.md`). Vignettes v36--v39 now execute
  at build time; converting them exposed and fixed vignette code that
  referenced columns absent from the teaching data.

# bayesAgriFlow 1.3.0.9012

* Check LOO observation alignment in `bayes_model_weights()` before requiring
  the optional `loo` package, matching `bayes_compare_models()`; misaligned
  fits now fail with the alignment error whether or not `loo` is installed.
* Synchronize README and CITATION with the package version; CITATION now reads
  the version from the package metadata.
* Wrap over-wide usage/example lines in the grouped Rd pages and shorten the
  response-surface optimum example so it runs within CRAN example timing.

# bayesAgriFlow 1.3.0.9011

* Report effective fixed native priors and correct publication exports.
* Support named palettes and offline density and map exploration.
* Resolve package functions in parallel workers and check LOO target alignment.
* Prevent Python status checks from provisioning managed environments.
* Add scientific review and a local validation kit. See the accompanying distribution for eight worked examples.

# bayesAgriFlow 1.3.0.9010

* Add stratified calibration summaries with cluster bootstrap intervals.

# bayesAgriFlow 1.3.0.9009

* Add fixed native priors and simulation-based calibration of the native engine.

# bayesAgriFlow 1.3.0.9008

* Add chronological rolling conformal backtests with adaptive miscoverage updates.

# bayesAgriFlow 1.3.0.9007

* Add discrete SBC rank diagnostics with Monte Carlo reference bands.

# bayesAgriFlow 1.3.0.9006

* Add split conformal predictive intervals with optional group maxima.

# bayesAgriFlow 1.3.0.9005

* Add held-out calibration diagnostics with randomized ranks, coverage and CRPS.

# bayesAgriFlow 1.3.0.9004

* Add dense spatial and separable space-time Gaussian prediction on a discrete grid.
* Add paired hierarchical resampling of held-out CRPS.

# bayesAgriFlow 1.3.0.9003

* Add grouped and forward predictive validation, held-out scores and failure reporting.

# bayesAgriFlow 1.3.0.9002

* Specify scale priors for directly compiled block and split-plot group terms.
* Add tests for direct group priors.

# bayesAgriFlow 1.3.0.9001

* Add guided entry, interpretation, export, static and offline interactive graphics.
* Add scalar calibration and independent response batches. Check common LOO data and expose moment matching in weighting.
* Flag incomplete diagnostics. Exclude development history from installation.

# bayesAgriFlow 1.3.0

## Consolidated public release boundary

- Consolidates the public package line at 1.3.0: stable 1.0.0 core + 1.1.0 Advanced Experimental Designs + 1.2.0 Spatiotemporal Models + 1.3.0 Remote-Sensing Bayesian Models.
- Keeps causal inference, mediation, path analysis, CFA, and SEM outside this package release so those methods can be developed in a separate companion package.
- Preserves the 136-function public API and 26 registered S3 methods of the frozen 1.3.0 line.
- Adds a release-level consolidation record and expanded local-validation harness covering the complete 1.0.0--1.3.0 lineage.

## Remote-Sensing Bayesian Models

- Preserves the frozen 1.2.0 Spatiotemporal Models release and all earlier stable 1.x APIs.
- Adds `bayes_rs_data()` for analysis-ready UAV, satellite, proximal-sensor, and field-phenotyping tables with explicit provenance and optional `terra::SpatRaster` conversion.
- Adds optional `terra`/`sf` interoperability through `bayes_rs_extract()` without making geospatial packages mandatory dependencies.
- Adds transparent NDVI, EVI, SAVI, and NDRE calculations through `bayes_rs_indices()`.
- Adds `bayes_rs_calibrate()` for lightweight sensor-to-reference calibration with approximate coefficient uncertainty.
- Adds `bayes_rs_model()` and `bayes_rs_phenotype()` for design-aware Bayesian sensor-feature models with optional spatial Gaussian processes, temporal structure, blocks/groups, and Student-t sensitivity.
- Adds explicit known predictor measurement uncertainty through latent `brms::mi()` submodels rather than treating sensor features as error-free truth.
- Adds `bayes_rs_fusion()` for auditable multi-sensor covariate fusion across UAV, satellite, proximal, and ground sources.
- Adds `bayes_rs_predict()`, `bayes_rs_uncertainty()`, and `bayes_rs_map()` for posterior prediction, uncertainty products, threshold probabilities, and map-ready output.
- Adds `bayes_rs_change()` for posterior matched-location change between acquisition times.
- Adds four frozen simulated teaching datasets and four extensive English vignettes v36-v39.
- Adds tests for provenance, vegetation indices, calibration, capability routing, spatial/temporal model construction, measurement uncertainty, and sensor fusion.
- Image preprocessing, orthomosaic generation, atmospheric correction, segmentation, and georegistration remain deliberately outside the package; version 1.3.0 begins with analysis-ready scientific variables.
- Runtime R/brms/CmdStan and optional terra/sf validation remain mandatory local gates; this development environment does not provide R or Rscript.

# bayesAgriFlow 1.2.0

## Spatiotemporal Models

- Added `bayes_spatiotemporal()` for explicit two-dimensional spatial Gaussian-process plus temporal workflows.
- Added a validated AR(1) temporal route, with factor-time, linear-time, and no-temporal sensitivity alternatives.
- Added `bayes_st_covariance()` for separable space-time covariance construction independent of heavy backends.
- Added `bayes_st_parameters()`, `bayes_st_predict()`, and `bayes_st_forecast()`.
- Added posterior threshold mapping through `bayes_st_exceedance()` and matched-location temporal change through `bayes_st_change()`.
- Added `bayes_st_monitor()` for pre-fit location-time coverage diagnostics.
- Added two frozen simulated teaching datasets and vignettes v33-v35.
- Version 1.1.0 remains the frozen Advanced Experimental Designs baseline.

# bayesAgriFlow 1.1.0

## Advanced experimental designs and Bayesian response surfaces

- Preserves the locally validated 1.0.0 API as the stable baseline while adding an additive 1.x experimental-design layer.
- Adds central composite designs (circumscribed, face-centered, and inscribed) and Box-Behnken designs with explicit coded and optional natural scales.
- Adds candidate-set A-, D-, I-, and G-optimal design search with deterministic seeds and explicit information criteria.
- Adds experimental-matrix auditing for rank, estimability, conditioning, coefficient covariance, trace, determinant, integrated prediction variance, and maximum prediction variance.
- Adds relative design-efficiency comparisons, region-sensitivity analysis, multi-criterion ranking, and cost-efficiency summaries.
- Adds pseudoquadratic fertilizer-response models with identifiable fractional-power transformations and explicit documentation of the model interpretation.
- Adds prior-informed Bayesian A-, D-, and I-style design information plus simulation-based assurance for precision, curvature, and interior-optimum targets.
- Adds native-Gaussian and optional brms/Stan response-surface fitting, posterior canonical analysis, bounded biological and economic optima, steepest ascent/descent, ridge search, and multiresponse desirability.
- Adds sequential design augmentation driven by A/D/I/G or prior-informed predictive criteria.
- Adds an optional `rsm` bridge for cross-checking compatible response-surface objects without making `rsm` a mandatory dependency.
- Adds three frozen teaching datasets, a published efficiency benchmark asset, and three extensive English vignettes.
- Adds unit tests for design geometry, information criteria, pseudoquadratic identifiability, posterior response-surface geometry, assurance, augmentation, prediction, and benchmark assets.
- Runtime R/CmdStan validation remains a mandatory local gate; this development environment does not provide R or Rscript.

# bayesAgriFlow 1.0.0

## First stable consolidated release

- Consolidates all implemented functionality from development versions 0.1.0 through 0.6.0 into the initial stable 1.x API.
- Confirms 0.6.0 as the final pre-1.0 development release; the previously reserved 0.7.0 development release is not used.
- Freezes the design -> prior -> fit -> diagnose -> summarize/evidence -> predict/compare -> decide -> report workflow as the principal public contract.
- Carries forward 95 exported functions, 17 registered S3 methods, 30 extensive English vignettes, 31 simulated teaching datasets, and 29 double-verified methodological references.
- Consolidates classical randomized designs, split-plot families, quantitative regression and optima, mixed/repeated/GLMM workflows, flexible models, complex experimental systems, model uncertainty, projection predictive selection, and Bayesian decision analysis.
- Adds final 1.0 release documentation, an API stability policy, consolidation audit, package citation metadata, and a 1.0-specific runtime validation harness.
- Does not claim runtime validation in environments where R/CmdStan are unavailable; the frozen 1.0 source candidate must still pass the documented R-built tarball release gates.

## Fixes (local runtime validation, 2026-08-25)

- `bayes_multivariate()` now evaluates the residual-correlation family compatibility gate before the response-versus-family validator. Previously, declaring a count family together with continuous data made the documented "Residual correlation is enabled only for Gaussian/Student" error unreachable; both validations remain in force and only their order changed.
- Confirmed maintainer address recorded in DESCRIPTION; package URL now includes the published documentation site.

# bayesAgriFlow 0.6.0

## Model uncertainty, predictive reduction, and Bayesian decisions

- Added predictive model weights based on PSIS-LOO stacking, pseudo-BMA+, and pseudo-BMA.
- Added formal Bayesian model-averaging weights from marginal likelihoods and prior model probabilities.
- Added posterior predictive mixtures that retain between-model uncertainty.
- Added projection predictive variable selection through optional `projpred`, including cross-validated search, ranking, suggested size, projection, and projected prediction.
- Added a transparent utility layer for agronomic outcomes, action costs, and custom nonlinear utility functions.
- Added Bayes actions based on expected utility, posterior probability of optimality, and expected regret.
- Added expected value of perfect information (EVPI) and a generic expected value of sample information (EVSI) interface with an explicit nested-simulation contract.
- Added direct treatment-decision workflows and sensitivity analysis over output-value scenarios.
- Added 3 frozen simulated teaching/validation datasets and 4 extensive vignettes devoted to model uncertainty, projection predictive selection, decision analysis, and value of information.
- Extended the reporting and validation infrastructure to keep posterior-model probabilities, predictive weights, decision utility, regret, and information value conceptually distinct.

# bayesAgriFlow 0.5.0

## Complex experimental systems and imperfect observations

- Added spatial field-trial models with two-dimensional Gaussian-process terms.
- Added hierarchical genotype-by-environment workflows with explicit genotype, environment, interaction, and environment-specific block roles.
- Added multivariate Bayesian models with response-specific families and optional residual correlation when supported.
- Added predictor measurement-error models using the current brms `mi()` formulation rather than the soft-deprecated `me()` interface.
- Added one-step joint models for continuous predictors with missing values, with optional response imputation.
- Added left-, right-, and interval-censored continuous-response workflows.
- Added cumulative, continuation-ratio, stopping-ratio, and adjacent-category ordinal models.
- Added finite mixture models with posterior component-membership probabilities.
- Added distributional regression for scale, shape, precision, and related distributional parameters.
- Added 9 frozen simulated teaching/validation datasets and 8 extensive vignettes.
- Extended validation gates for spatial recovery, G x E variance components, multivariate residual correlation, missing-data recovery, censoring, ordinal probabilities, mixture membership, and distributional parameters.

# bayesAgriFlow 0.4.0

* Added nonlinear Bayesian agronomic response templates for Michaelis-Menten,
  Mitscherlich, four-parameter logistic, and Gompertz curves through brms/Stan.
* Added Bayesian smoothing splines through brms smooth terms with explicit basis
  dimensions and optional factor-specific smooths.
* Added one- and multi-predictor Gaussian-process regression with exponentiated
  quadratic, Matern, and exponential kernels, including optional Hilbert-space
  approximations.
* Added Rubin's Bayesian bootstrap for posterior means or medians and grouped
  pairwise contrasts with ROPE and meaningful-effect probabilities.
* Added an optional PyMC/PyMC-BART backend for Bayesian additive regression
  trees, including response-scale prediction, ArviZ diagnostics, PSIS-LOO, and
  normalized variable-inclusion summaries.
* Added explicit PyMC environment inspection and opt-in setup functions; Python
  remains entirely optional and is never installed on package load.
* Added four frozen simulated teaching datasets for nonlinear, spline, Gaussian-
  process, and BART workflows.
* Added four extensive English vignettes for flexible response models, Bayesian
  bootstrap inference, and PyMC/PyMC-BART workflows.
* Extended the capability registry, posterior prediction, diagnostics, LOO
  assessment, source validation, and forward architecture for future spatial,
  multivariate, measurement-error, censoring, and missing-data models.

# bayesAgriFlow 0.3.0

* Added general Gaussian and Student-t mixed models with random intercepts,
  random slopes, nested grouping chains, and crossed grouping factors.
* Added heterogeneous residual SD structures for Gaussian and Student-t mixed
  models.
* Added repeated-measures designs with explicit subject and time roles,
  subject-specific time slopes, and optional Gaussian AR(1) residual
  dependence.
* Added split-split-plot and strip-plot design objects with explicit
  experimental-unit identifiers and structural audits.
* Added GLMM support for Bernoulli, binomial, Poisson, negative-binomial,
  Gamma, lognormal, and Beta responses through the optional `brms` backend.
* Added explicit binomial trial counts and count exposure offsets.
* Added `bayes_variance_components()` and `bayes_random_effects()` for
  hierarchical posterior summaries.
* Added `bayes_predict()` for unified response-scale posterior mean and
  predictive distributions.
* Added `bayes_loo()` and `bayes_compare_models()` for PSIS-LOO predictive
  assessment.
* Extended the frequentist teaching crosswalk to mixed and selected GLMM
  structures while explicitly warning when AR or heterogeneous residual
  structures are not reproduced.
* Added seven new frozen simulated teaching datasets for mixed, repeated,
  split-split, strip-plot, count GLMM, binomial GLMM, and heterogeneous-residual
  workflows.
* Expanded the quantitative-regression and optimum vignettes.
* Added four extensive vignettes covering mixed models, repeated measures,
  split-split/strip-plot designs, and non-Gaussian GLMMs.
* Added and double-verified mixed-model and GLMM references.

# bayesAgriFlow 0.2.0

* Added quantitative-factor regression and polynomial regression (degrees 1--3).
* Added ANCOVA with optional treatment-by-covariate interaction.
* Added qualitative-by-quantitative regression.
* Added posterior biological optimum over an explicit experimental domain.
* Added posterior economic optimum with fixed output-price and linear input-cost assumptions.
* Added three frozen simulated teaching datasets for dose response, ANCOVA, and qualitative-by-quantitative models.
* Added two extensive vignettes covering quantitative models and Bayesian optima.
* Preserved the design-first API and CmdStanR parallel-computing layer introduced in 0.1.0.

# bayesAgriFlow 0.1.0

- Added unified design objects for CRD, RCBD, Latin square, factorial, and
  Gaussian split-plot experiments.
- Added design auditing with explicit experimental-unit checks.
- Added a conjugate Gaussian teaching engine for fixed-effect designs.
- Added optional `BayesFactor` evidence and optional `brms`/Stan estimation.
- Added `cmdstanr` computation controls, explicit CPU budgets, parallel chains,
  and optional within-chain threading.
- Added posterior summaries, treatment contrasts, direction probabilities,
  ROPE, equivalence, and meaningful-effect probabilities.
- Added prior predictive checks, posterior predictive checks, and diagnostic
  summaries.
- Added a frequentist crosswalk for teaching only.
- Added five frozen simulated agronomic teaching datasets.
- Added eight extensive English vignettes and reference-verification assets.
- Added developer validation scripts and local release instructions.
