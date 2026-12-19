# bayesAgriFlow 1.5.0 — Cheatsheet (11 pages, 186 functions)

Maintained textual source for `bayesAgriFlow-cheatsheet.pdf`. Function names verified against NAMESPACE (186 exports). No numerical results are depicted; code snippets are usage patterns.


## Page 1. Quick start and experimental designs

```r
d <- bayes_teaching_data("rcbd")
des <- bayes_rcbd(d, "yield", "cultivar", "block")
bayes_design_audit(des); bayes_plan(des)
```

**Remember:** Design objects carry the randomization structure; never drop blocks or whole-plot strata for convenience.

- `bayes_start()` — Plan a first Bayesian analysis
- `bayes_find()` — Find a task in the learning path
- `bayes_glossary()` — Look up Bayesian terminology
- `bayes_teaching_data()` — Load a frozen simulated agronomic teaching dataset
- `bayes_design()` — Specify an experimental design or hierarchical model structure
- `bayes_design_audit()` — Audit an experimental design
- `bayes_plan()` — Create an auditable analysis plan
- `bayes_crd()` — Specify a completely randomized design
- `bayes_rcbd()` — Specify a randomized complete block design
- `bayes_latin_square()` — Specify a Latin square design
- `bayes_factorial()` — Specify a qualitative factorial design
- `bayes_split_plot()` — Specify a Gaussian split-plot design
- `bayes_ccd()` — Central composite design specification
- `bayes_box_behnken()` — Box-Behnken design specification
- `bayes_optimal_design()` — Optimal design generation
- `bayes_design_efficiency()` — Design efficiency criteria
- `bayes_compare_designs()` — Compare candidate designs
- `bayes_design_region_sensitivity()` — Efficiency over the design region
- `bayes_design_information()` — Design information matrix summary
- `bayes_design_rank()` — Design rank and estimability
- `bayes_design_cost_efficiency()` — Cost-adjusted design efficiency
- `bayes_rsm_assurance()` — Assurance for response-surface goals
- `bayes_rsm_augment()` — Augment an existing design

*Alternative text:* Page 1 lists 23 functions for quick start and experimental designs: bayes_start, bayes_find, bayes_glossary, bayes_teaching_data, bayes_design, bayes_design_audit, bayes_plan, bayes_crd, bayes_rcbd, bayes_latin_square, bayes_factorial, bayes_split_plot, bayes_ccd, bayes_box_behnken, bayes_optimal_design, bayes_design_efficiency, bayes_compare_designs, bayes_design_region_sensitivity, bayes_design_information, bayes_design_rank, bayes_design_cost_efficiency, bayes_rsm_assurance, bayes_rsm_augment.


## Page 2. Priors, native engine and computation

```r
pr <- bayes_prior(native_center = 0, native_reference_sd = 2)
fit <- bayes_fit(des, engine = "native", prior = pr, draws = 4000)
bayes_diagnose(fit); bayes_pp_check(fit)
```

**Remember:** The native conjugate engine needs no Stan; brms/CmdStan/RStan/PyMC are optional and never installed silently.

- `bayes_prior()` — Specify priors for bayesAgriFlow
- `bayes_prior_summary()` — Summarize a prior specification
- `bayes_prior_predictive()` — Generate prior predictive simulations
- `bayes_prior_sensitivity()` — Assess prior-scale sensitivity for the native engine
- `bayes_compute()` — Configure Bayesian computation
- `bayes_compute_info()` — Inspect computation and optional backend availability
- `bayes_capabilities()` — Show the bayesAgriFlow capability registry
- `bayes_setup_cmdstan()` — Check or explicitly install CmdStan
- `bayes_fit()` — Fit a Bayesian experimental model
- `bayes_diagnose()` — Diagnose posterior computation
- `bayes_pp_check()` — Posterior predictive check summaries
- `bayes_pymc_info()` — Inspect the optional PyMC environment
- `bayes_setup_pymc()` — Inspect or explicitly create the optional PyMC environment

*Alternative text:* Page 2 lists 13 functions for priors, native engine and computation: bayes_prior, bayes_prior_summary, bayes_prior_predictive, bayes_prior_sensitivity, bayes_compute, bayes_compute_info, bayes_capabilities, bayes_setup_cmdstan, bayes_fit, bayes_diagnose, bayes_pp_check, bayes_pymc_info, bayes_setup_pymc.


## Page 3. Effects, ROPE and evidence

```r
bayes_summary(fit); bayes_contrasts(fit)
bayes_rope(fit, rope = c(-0.1, 0.1))
bayes_practical_significance(fit, threshold = 0.2)
```

**Remember:** Report the estimand and the ROPE on the response scale; a Bayes factor is not a posterior probability.

- `bayes_summary()` — Summarize a fitted Bayesian model
- `bayes_effects()` — Summarize posterior effect indices
- `bayes_contrasts()` — Pairwise posterior treatment contrasts
- `bayes_hypothesis()` — Evaluate a directional posterior hypothesis for a model parameter
- `bayes_rope()` — Region of practical equivalence assessment
- `bayes_rope_sensitivity()` — Examine sensitivity to scientifically plausible ROPE definitions
- `bayes_equivalence()` — Make an explicit posterior-equivalence decision
- `bayes_practical_significance()` — Probability of a scientifically meaningful effect
- `bayes_evidence()` — Compute Bayes-factor evidence for supported fixed-design experiments
- `bayes_bf()` — Compare Bayesian models with a Bayes factor
- `bayes_inclusion_bf()` — Approximate inclusion Bayes factors from the BayesFactor model space
- `bayes_compare_frequentist()` — Frequentist crosswalk for teaching

*Alternative text:* Page 3 lists 12 functions for effects, rope and evidence: bayes_summary, bayes_effects, bayes_contrasts, bayes_hypothesis, bayes_rope, bayes_rope_sensitivity, bayes_equivalence, bayes_practical_significance, bayes_evidence, bayes_bf, bayes_inclusion_bf, bayes_compare_frequentist.


## Page 4. Hierarchical, GLMM and structured models

```r
des <- bayes_glmm(d, "count", "treatment", "block",
                  family = "poisson", exposure = "plants")
fit <- bayes_fit(des, engine = "brms")  # optional backend
```

**Remember:** Preserve hierarchy, repeated measures and exposure; check family support before fitting.

- `bayes_mixed()` — Specify a general Bayesian mixed-effects model
- `bayes_repeated()` — Specify a repeated-measures Bayesian mixed model
- `bayes_split_split_plot()` — Specify a Bayesian split-split-plot design
- `bayes_strip_plot()` — Specify a Bayesian strip-plot design
- `bayes_glmm()` — Specify a generalized linear mixed model
- `bayes_residual_structure()` — Add or replace a heterogeneous residual-variance structure
- `bayes_family_info()` — Describe response families available
- `bayes_variance_components()` — Summarize posterior variance components and dependence parameters
- `bayes_random_effects()` — Extract group-level posterior effects from a brms model
- `bayes_multivariate()` — Specify a multivariate Bayesian model
- `bayes_multivariate_correlations()` — Summarize multivariate residual correlations
- `bayes_measurement_error()` — Specify a predictor measurement-error model
- `bayes_missing()` — Specify a one-step joint missing-data model
- `bayes_censored()` — Specify a censored-response Bayesian model
- `bayes_censoring_summary()` — Summarize censoring categories
- `bayes_ordinal()` — Specify an ordinal Bayesian model
- `bayes_ordinal_probabilities()` — Posterior category probabilities for an ordinal fit
- `bayes_mixture()` — Specify a finite Bayesian mixture model
- `bayes_mixture_membership()` — Posterior mixture component memberships
- `bayes_distributional()` — Specify a distributional Bayesian regression
- `bayes_distributional_effects()` — Summarize distributional posterior coefficients

*Alternative text:* Page 4 lists 21 functions for hierarchical, glmm and structured models: bayes_mixed, bayes_repeated, bayes_split_split_plot, bayes_strip_plot, bayes_glmm, bayes_residual_structure, bayes_family_info, bayes_variance_components, bayes_random_effects, bayes_multivariate, bayes_multivariate_correlations, bayes_measurement_error, bayes_missing, bayes_censored, bayes_censoring_summary, bayes_ordinal, bayes_ordinal_probabilities, bayes_mixture, bayes_mixture_membership, bayes_distributional, bayes_distributional_effects.


## Page 5. Regression, optima and response surfaces

```r
des <- bayes_rsm(bayes_teaching_data("ccd"), "yield",
                 c("coded_N", "coded_P"))
fit <- bayes_fit(des, engine = "native", draws = 200)
bayes_rsm_optimum(fit, list(coded_N=c(-1.5,1.5), coded_P=c(-1.5,1.5)), max_draws=20)
```

**Remember:** Optima are draw-by-draw and bounded to the experimental region; economic optima need explicit prices.

- `bayes_regression()` — Specify a quantitative-factor regression
- `bayes_polynomial()` — Specify polynomial regression for a quantitative factor
- `bayes_ancova()` — Specify a Bayesian ANCOVA design
- `bayes_qual_quant()` — Specify a qualitative-by-quantitative regression
- `bayes_optimum()` — Posterior optimum for a fitted quantitative response curve
- `bayes_economic_optimum()` — Bayesian economic optimum from posterior response curves
- `bayes_rsm_import()` — Import an rsm design object
- `bayes_rsm_audit()` — Audit an imported RSM design
- `bayes_rsm()` — Bayesian response-surface design
- `bayes_pseudoquadratic()` — Pseudoquadratic fertilizer response model
- `bayes_rsm_canonical()` — Canonical geometry per posterior draw
- `bayes_rsm_optimum()` — Bounded biological optimum per draw
- `bayes_rsm_economic_optimum()` — Economic optimum per draw
- `bayes_rsm_steepest()` — Steepest ascent/descent path
- `bayes_rsm_ridge()` — Ridge path of constrained optima
- `bayes_rsm_desirability()` — Multiresponse desirability optimization
- `bayes_compare_rsmflow()` — Optional rsmFlow audit crosswalk

*Alternative text:* Page 5 lists 17 functions for regression, optima and response surfaces: bayes_regression, bayes_polynomial, bayes_ancova, bayes_qual_quant, bayes_optimum, bayes_economic_optimum, bayes_rsm_import, bayes_rsm_audit, bayes_rsm, bayes_pseudoquadratic, bayes_rsm_canonical, bayes_rsm_optimum, bayes_rsm_economic_optimum, bayes_rsm_steepest, bayes_rsm_ridge, bayes_rsm_desirability, bayes_compare_rsmflow.


## Page 6. Spatial, spatiotemporal and remote sensing

```r
rs <- bayes_rs_data(d, "x", "y", id = "plot_id", source = "uav")
z <- bayes_rs_indices(d, nir="nir", red="red", blue="blue")
bayes_rs_map(fit_rs, threshold = 5)
```

**Remember:** Remote-sensing input is analysis-ready tabular data; terra/sf extraction is explicit and optional.

- `bayes_spatial_field()` — Specify a Bayesian spatial field-trial model
- `bayes_spatial_parameters()` — Summarize spatial-process parameters
- `bayes_gxe()` — Specify a hierarchical genotype-by-environment model
- `bayes_gxe_components()` — Extract genotype-by-environment variance components
- `bayes_spatiotemporal()` — Spatiotemporal design specification
- `bayes_st_covariance()` — Separable space-time covariance
- `bayes_st_parameters()` — GP/AR process parameter summaries
- `bayes_st_predict()` — Predict the space-time surface
- `bayes_st_forecast()` — Forecast future observation times
- `bayes_st_exceedance()` — Exceedance probabilities in space-time
- `bayes_st_change()` — Posterior change between two times
- `bayes_st_monitor()` — Monitoring coverage diagnostics
- `bayes_rs_data()` — Prepare analysis-ready remote-sensing data
- `bayes_rs_extract()` — Extract raster values at locations
- `bayes_rs_indices()` — Vegetation indices (NDVI, EVI, SAVI, NDRE)
- `bayes_rs_calibrate()` — Sensor-reference calibration
- `bayes_rs_model()` — Design-aware remote-sensing model
- `bayes_rs_fusion()` — Multi-sensor fusion model
- `bayes_rs_phenotype()` — Bayesian phenotyping model
- `bayes_rs_predict()` — Predict from a remote-sensing fit
- `bayes_rs_uncertainty()` — Propagate predictor uncertainty
- `bayes_rs_map()` — Posterior map and exceedance
- `bayes_rs_change()` — Posterior change between acquisitions

*Alternative text:* Page 6 lists 23 functions for spatial, spatiotemporal and remote sensing: bayes_spatial_field, bayes_spatial_parameters, bayes_gxe, bayes_gxe_components, bayes_spatiotemporal, bayes_st_covariance, bayes_st_parameters, bayes_st_predict, bayes_st_forecast, bayes_st_exceedance, bayes_st_change, bayes_st_monitor, bayes_rs_data, bayes_rs_extract, bayes_rs_indices, bayes_rs_calibrate, bayes_rs_model, bayes_rs_fusion, bayes_rs_phenotype, bayes_rs_predict, bayes_rs_uncertainty, bayes_rs_map, bayes_rs_change.


## Page 7. Model selection, LOO and decision analysis

```r
bayes_loo(fit); bayes_compare_models(fit1, fit2)
w <- bayes_model_weights(list(a = fit1, b = fit2))
bayes_treatment_decision(fit, rope = c(-0.1, 0.1))
```

**Remember:** LOO compares pointwise predictive performance on identical observations; stacking weights are not model probabilities.

- `bayes_loo()` — Compute PSIS-LOO for a brms-backed model
- `bayes_compare_models()` — Compare brms-backed models by PSIS-LOO
- `bayes_predict()` — Posterior predictions on the response scale
- `bayes_model_weights()` — Compute predictive model weights
- `bayes_bma_weights()` — Compute formal Bayesian model-averaging weights
- `bayes_bma_from_fits()` — Compute BMA posterior model probabilities from fitted brms models
- `bayes_model_average()` — Average posterior predictive distributions across Bayesian models
- `bayes_projection_select()` — Run projection predictive variable selection
- `bayes_projection_summary()` — Summarize a projection predictive selection path
- `bayes_projection_predict()` — Predict from a projection-selected submodel
- `bayes_utility()` — Convert posterior outcomes into utility draws
- `bayes_decision()` — Choose a Bayes action from posterior utility draws
- `bayes_expected_regret()` — Compute expected regret for each action
- `bayes_value_of_information()` — Compute expected value of perfect information
- `bayes_evsi()` — Compute expected value of sample information from nested simulation output
- `bayes_treatment_decision()` — Make a posterior treatment decision from a fitted experiment
- `bayes_decision_sensitivity()` — Evaluate treatment decisions over an outcome-value grid

*Alternative text:* Page 7 lists 17 functions for model selection, loo and decision analysis: bayes_loo, bayes_compare_models, bayes_predict, bayes_model_weights, bayes_bma_weights, bayes_bma_from_fits, bayes_model_average, bayes_projection_select, bayes_projection_summary, bayes_projection_predict, bayes_utility, bayes_decision, bayes_expected_regret, bayes_value_of_information, bayes_evsi, bayes_treatment_decision, bayes_decision_sensitivity.


## Page 8. Flexible models, calibration, SBC and conformal

```r
s <- bayes_sbc_native(des, bayes_prior(), reps = 100)
bayes_sbc_check(s)
cal <- bayes_conformal_calibrate(pred, y); bayes_conformal_predict(cal, new_pred)
```

**Remember:** Calibration claims need held-out data and stated exchangeability; short SBC runs are operational checks.

- `bayes_nonlinear_models()` — Available nonlinear response templates
- `bayes_nonlinear()` — Specify a Bayesian nonlinear response model
- `bayes_smooth()` — Specify a Bayesian smooth response model
- `bayes_gp()` — Specify a Bayesian Gaussian-process response model
- `bayes_gp_draws()` — Predict with a Gaussian process on a discrete grid
- `bayes_bart()` — Specify Bayesian additive regression trees
- `bayes_bart_variable_importance()` — Variable inclusion information for a PyMC-BART fit
- `bayes_bootstrap()` — Bayesian bootstrap for means or medians
- `bayes_bootstrap_contrasts()` — Posterior contrasts from a grouped Bayesian bootstrap
- `bayes_sbc()` — Simulation based calibration for a scalar estimand
- `bayes_sbc_check()` — Diagnose discrete uniformity of SBC ranks
- `bayes_sbc_native()` — Run simulation-based calibration through the native engine
- `bayes_cv_folds()` — Create grouped or forward validation folds
- `bayes_cv()` — Evaluate held-out predictive draws
- `bayes_cv_compare()` — Compare paired predictive scores by hierarchical resampling
- `bayes_calibration()` — Summarize predictive calibration on held-out observations
- `bayes_calibration_strata()` — Audit predictive calibration by stratum
- `bayes_conformal_calibrate()` — Calibrate split conformal predictive intervals
- `bayes_conformal_predict()` — Predict split conformal intervals
- `bayes_conformal_online()` — Backtest sequential conformal intervals

*Alternative text:* Page 8 lists 20 functions for flexible models, calibration, sbc and conformal: bayes_nonlinear_models, bayes_nonlinear, bayes_smooth, bayes_gp, bayes_gp_draws, bayes_bart, bayes_bart_variable_importance, bayes_bootstrap, bayes_bootstrap_contrasts, bayes_sbc, bayes_sbc_check, bayes_sbc_native, bayes_cv_folds, bayes_cv, bayes_cv_compare, bayes_calibration, bayes_calibration_strata, bayes_conformal_calibrate, bayes_conformal_predict, bayes_conformal_online.


## Page 9. Graphics, reports and export

```r
bayes_plot(fit); bayes_table(fit)
bayes_report(fit, file = "analysis.md")
bayes_export_table(fit, file = "table.docx")  # officer optional
```

**Remember:** Tables are the authoritative numeric record; check report completeness before submission.

- `bayes_plot()` — Plot a posterior summary or treatment contrasts
- `bayes_table()` — Convert a fit to a compact table
- `bayes_report()` — Generate a reproducible Markdown analysis report
- `bayes_report_check()` — Audit report completeness against core Bayesian reporting items
- `bayes_interpret()` — Interpret posterior tables and prepare manuscript text
- `bayes_export_table()` — Export an interpreted table with methods, results and optional notes
- `bayes_visual()` — Plot draws or prediction summaries without fitting a model
- `bayes_explore()` — Export an offline interactive companion

*Alternative text:* Page 9 lists 8 functions for graphics, reports and export: bayes_plot, bayes_table, bayes_report, bayes_report_check, bayes_interpret, bayes_export_table, bayes_visual, bayes_explore.


## Page 10. Integrated end-to-end workflow

```r
res <- bayes_analyze(des, engine = "native")
res$summary; res$contrasts; res$diagnostics
bayes_report(res$fit, file = "report.md")
```

**Remember:** Design -> audit -> prior -> fit -> diagnose -> effects/ROPE -> decision -> report. Record seed, engine and versions.

- `bayes_analyze()` — Run the integrated Bayesian workflow
- `bayes_batch()` — Fit one design per response

*Alternative text:* Page 10 lists 2 functions for integrated end-to-end workflow: bayes_analyze, bayes_batch.


## Page 11. 1.5.0 estimand modules: zeros, risk, priors, events, dose, stability, raters, sequential

```r
bayes_estimand_two_part(fit); bayes_estimand_yield_quantile(pred, threshold = 6.5)
bayes_check_prior_conflict(pr, y); bayes_check_ppc_targeted(fit, y)
bayes_estimand_ed(fit_dose); bayes_decide_select(fit_ammi)
```

**Remember:** Name the agronomic estimand first (P(zero), yield-risk quantile, ED50, P(top-q), latent severity); teaching Metropolis engines carry no hierarchy -- declared in each Rd.

- `bayes_fit_two_part()` — Fit a two-part (zero-inflated or hurdle) model via brms
- `bayes_two_part_families()` — Two-part families supported by the 1.5.0 module
- `bayes_estimand_two_part()` — Two-part estimands: P(zero), positive mean and marginal mean
- `bayes_design_composition()` — Declare a composition design (counts with a fixed total)
- `bayes_estimand_composition()` — Composition estimands under a Dirichlet-multinomial posterior
- `bayes_estimand_yield_quantile()` — Yield-risk quantile estimands from predictive draws
- `bayes_prior_elicit()` — Elicit a prior by quantile matching (base R)
- `bayes_prior_pool()` — Linear pooling of elicited priors
- `bayes_check_prior_conflict()` — Prior-data conflict and sensitivity check (base R)
- `bayes_check_ppc_targeted()` — Targeted posterior predictive check
- `bayes_design_event()` — Declare a time-to-event design (emergence, disease onset, phenology)
- `bayes_fit_time_to_event()` — Fit a cure-fraction AFT event-time model (base-R Metropolis)
- `bayes_estimand_event_time()` — Event-time estimands: t10/t50/t90 and final fraction
- `bayes_predict_event_by()` — Predict event probability by a horizon (decision layer)
- `bayes_design_dose()` — Declare a dose-response design
- `bayes_fit_dose_response()` — Fit a Bayesian dose-response curve (base-R Metropolis)
- `bayes_estimand_ed()` — Effective-dose estimands (ED10/ED50/ED90)
- `bayes_estimand_hormesis()` — Hormesis estimand: stimulation probability and peak dose
- `bayes_decide_dose()` — Dose decision under a declared loss (decision layer)
- `bayes_design_met()` — Declare a multi-environment trial (MET) design
- `bayes_fit_ammi()` — AMMI fit as posterior draws of cell means (base R)
- `bayes_estimand_stability()` — Stability estimands: B-WAAS, B-WAASY and SM
- `bayes_decide_select()` — Genotype selection decision: P(top-q) under B-WAASY
- `bayes_design_scoring()` — Declare a visual scoring design (raters and ordinal severity)
- `bayes_fit_rater()` — Fit a many-facet ordinal rater model (base-R Metropolis)
- `bayes_estimand_severity()` — Latent severity estimands by treatment
- `bayes_estimand_rater()` — Rater severity estimands
- `bayes_design_sequential()` — Declare a sequential monitoring design with a pre-registered rule
- `bayes_simulate_sequential()` — Simulate a sequential design under null and alternative
- `bayes_monitor_interim()` — Apply the pre-registered interim rule to observed data

*Alternative text:* Page 11 lists 30 functions for 1.5.0 estimand modules: zeros, risk, priors, events, dose, stability, raters, sequential: bayes_fit_two_part, bayes_two_part_families, bayes_estimand_two_part, bayes_design_composition, bayes_estimand_composition, bayes_estimand_yield_quantile, bayes_prior_elicit, bayes_prior_pool, bayes_check_prior_conflict, bayes_check_ppc_targeted, bayes_design_event, bayes_fit_time_to_event, bayes_estimand_event_time, bayes_predict_event_by, bayes_design_dose, bayes_fit_dose_response, bayes_estimand_ed, bayes_estimand_hormesis, bayes_decide_dose, bayes_design_met, bayes_fit_ammi, bayes_estimand_stability, bayes_decide_select, bayes_design_scoring, bayes_fit_rater, bayes_estimand_severity, bayes_estimand_rater, bayes_design_sequential, bayes_simulate_sequential, bayes_monitor_interim.
