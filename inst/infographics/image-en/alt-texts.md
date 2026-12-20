# Alternative texts — image infographics (English)

Dense illustrated series of sixteen vertical infographics (1024 × 1536 px) in
English on the main functions and uses of bayesAgriFlow 1.5.0. Each
infographic maps the functions of one layer, with purpose, guidance on when
to use each function, and a minimal usage example. Coefficients, intervals
and other numbers in the illustrations are schematic and do not represent
results from a real analysis.

## 01_overview — Overview

Title "bayesAgriFlow — Bayesian analysis for agronomy", subtitle "186
exported functions · design-aware · Version 1.5.0". Core workflow table
with eight functions: bayes_design() declares the experimental design;
bayes_prior() sets and documents priors; bayes_fit() fits the Bayesian
model; bayes_summary() gives posterior summaries; bayes_contrasts() gives
treatment contrasts with ROPE; bayes_diagnose() runs MCMC diagnostics;
bayes_predict() gives posterior prediction; bayes_report() builds an
auditable report. Quick-start code: fit <- bayes_fit(design, data = trial),
then bayes_contrasts(fit).

## 02_designs — Experimental designs

Title "Experimental designs", subtitle "The design enters the model".
Function table: bayes_crd() (completely randomized design), bayes_rcbd()
(randomized complete blocks), bayes_latin_square() (Latin square),
bayes_factorial() (factorial arrangements), bayes_split_plot() /
bayes_split_split_plot() (split plots), bayes_strip_plot() (strip-plot
design), bayes_design_audit() (audit units and strata) and bayes_plan()
(plan the analysis before data). Note: randomisation structure equals model
structure; blocks and strata are declared, not guessed. Example:
d <- bayes_rcbd(treatment = 'cultivar', block = 'block').

## 03_priors — Priors, elicitation and conflict

Title "Priors, elicitation and conflict", subtitle "Say what you believe,
then check it". Function table: bayes_prior() (declare priors per
parameter), bayes_prior_elicit() (elicit from expert judgement),
bayes_prior_pool() (pool expert priors), bayes_prior_predictive() (prior
predictive checks), bayes_prior_sensitivity() (sensitivity to prior
choice), bayes_check_prior_conflict() (prior-data conflict),
bayes_prior_summary() (prior summary table) and bayes_rope_sensitivity()
(ROPE width sensitivity). Note: weakly informative by default; every prior
is documented and stress-tested. Examples: bayes_prior_predictive(design)
and bayes_check_prior_conflict(fit).

## 04_fitting_engines — Fitting and engines

Title "Fitting and engines", subtitle "One workflow, several samplers".
Function table: bayes_fit() (fit with the chosen engine), bayes_analyze()
(full analysis pipeline), bayes_compute() / bayes_compute_info() (compute
settings), bayes_capabilities() (what each engine can do),
bayes_setup_cmdstan() (CmdStan backend setup), bayes_setup_pymc() /
bayes_pymc_info() (PyMC backend), bayes_bootstrap() (bootstrap fallback and
checks) and bayes_batch() (batch fitting of many trials). Note: brms/Stan
first; teaching engines labelled as such; seeds recorded. Example:
fit <- bayes_fit(design, data = trial, chains = 4).

## 05_contrasts_rope — Contrasts, ROPE and evidence

Title "Contrasts, ROPE and evidence", subtitle "Relevant, not only
non-zero". Function table: bayes_contrasts() (pairwise contrasts, pd,
ROPE %), bayes_effects() (effects on the response scale), bayes_rope() /
bayes_equivalence() (practical equivalence),
bayes_practical_significance() (P(|effect| > delta)), bayes_hypothesis()
(directional hypotheses), bayes_bf() / bayes_inclusion_bf() (Bayes
factors), bayes_evidence() (evidence summary) and
bayes_compare_frequentist() (unofficial frequentist bridge). Note: pd is
the probability of direction; ROPE % is the posterior mass inside the
equivalence band; Bayes factors need prior care. Example:
bayes_contrasts(fit, rope = 0.10).

## 06_diagnostics — Diagnostics and checking

Title "Diagnostics and checking", subtitle "Trust, but verify the sampler
and the model". Function table: bayes_diagnose() (R-hat, ESS, divergences,
MCSE), bayes_pp_check() (posterior predictive checks),
bayes_check_ppc_targeted() (targeted PPC statistics), bayes_sbc() /
bayes_sbc_check() (simulation-based calibration), bayes_calibration()
(predictive calibration), bayes_conformal_calibrate() /
bayes_conformal_predict() (conformal layer), bayes_cv() / bayes_cv_folds()
(cross-validation) and bayes_bootstrap_contrasts() (bootstrap cross-check).
Note: R-hat near 1, ESS large, PPC targeted at the agronomic question.
Examples: bayes_diagnose(fit) and bayes_pp_check(fit).

## 07_model_comparison_prediction — Model comparison and prediction

Title "Model comparison and prediction", subtitle "Which model predicts
the next season?". Function table: bayes_loo() (PSIS-LOO, elpd, Pareto k),
bayes_compare_models() (compare candidate models), bayes_model_weights() /
bayes_bma_weights() (stacking weights), bayes_model_average() (Bayesian
model averaging), bayes_projection_select() (projection predictive
selection), bayes_predict() (posterior predictive draws), bayes_cv_compare()
(cross-validated comparison) and bayes_gp() / bayes_bart() (GP and BART
flexibility). Note: report elpd differences with their standard error;
Pareto k flags influential plots. Examples: bayes_loo(fit) and
bayes_compare_models(fit1, fit2).

## 08_regression_optimum — Regression and economic optimum

Title "Regression and economic optimum", subtitle "How much nitrogen
pays?". Function table: bayes_regression() (Bayesian regression on doses),
bayes_polynomial() (polynomial response curves), bayes_ancova() (covariance
adjustment), bayes_qual_quant() (qualitative by quantitative factors),
bayes_optimum() (agronomic optimum dose), bayes_economic_optimum()
(economic optimum with prices), bayes_nonlinear() /
bayes_nonlinear_models() (nonlinear curves) and bayes_smooth() (smooth
terms). Note: the optimum comes with a credible interval; the price ratio
moves the economic optimum. Example:
bayes_economic_optimum(fit, price_ratio = 0.05).

## 09_mixed_glmm — Mixed models and GLMM

Title "Mixed models and GLMM", subtitle "Blocks, sites, seasons and
counts". Function table: bayes_mixed() (mixed models with random effects),
bayes_glmm() (generalised linear mixed models), bayes_repeated() (repeated
measures over time), bayes_variance_components() (variance partition),
bayes_random_effects() (group-level effects), bayes_residual_structure()
(residual correlation), bayes_family_info() (choose the response family)
and bayes_distributional() (model mean and dispersion). Note: count,
proportion and ordinal responses get their own families; bayes_ordinal()
handles scores. Example: bayes_glmm(design, data = trial, family =
'poisson').

## 10_spatial_gxe — Spatial fields and GxE

Title "Spatial fields and GxE", subtitle "Fertility gradients and genotype
by environment". Function table: bayes_spatial_field() (spatial random
field), bayes_spatial_parameters() (range and spatial variance),
bayes_gxe() (genotype by environment models), bayes_gxe_components() (G, E
and GxE variance), bayes_design_met() (multi-environment trial design),
bayes_fit_ammi() (Bayesian AMMI stability), bayes_estimand_stability()
(stability indices with credible intervals) and bayes_decide_select()
(selection under uncertainty). Note: spatial adjustment removes field
trend; stability with credible intervals, not ranks alone. Example:
bayes_fit_ammi(design_met, data = met).

## 11_spatiotemporal — Spatiotemporal models

Title "Spatiotemporal models", subtitle "Plots through the season,
forecast ahead". Function table: bayes_spatiotemporal() (spatiotemporal
model), bayes_st_covariance() (space-time covariance),
bayes_st_parameters() (range, decay, variance), bayes_st_predict() (predict
unobserved plot-days), bayes_st_forecast() (forecast future days),
bayes_st_exceedance() (probability above threshold), bayes_st_change()
(change between dates) and bayes_st_monitor() (in-season monitoring).
Note: forecast with full posterior uncertainty; exceedance maps for
intervention. Example: bayes_st_forecast(fit, horizon = 14).

## 12_remote_sensing — Remote sensing

Title "Remote sensing", subtitle "From pixels to plot-level inference".
Function table: bayes_rs_data() (ingest remote-sensing data),
bayes_rs_extract() (extract plot-level values), bayes_rs_indices()
(vegetation indices), bayes_rs_calibrate() (calibrate against ground
truth), bayes_rs_model() (model index versus response), bayes_rs_fusion()
(fuse sensors and dates), bayes_rs_phenotype() (phenotyping traits) and
bayes_rs_map() / bayes_rs_change() (maps and change). Note: calibration
uncertainty propagates; bayes_rs_uncertainty() and bayes_rs_predict()
complete the layer. Example: bayes_rs_calibrate(rs, ground = trial).

## 13_rsm — Response surface methodology

Title "Response surface methodology", subtitle "Design, fit and optimise
the surface". Function table: bayes_ccd() (central composite design),
bayes_box_behnken() (Box-Behnken design), bayes_optimal_design() (optimal
designs), bayes_design_efficiency() (design efficiency),
bayes_compare_designs() (compare candidate designs), bayes_rsm() (fit the
response surface), bayes_rsm_canonical() (canonical analysis) and
bayes_rsm_optimum() / bayes_rsm_economic_optimum() (surface optimum,
agronomic and economic). Note: steepest ascent, ridge analysis and
desirability complete the layer. Example: bayes_rsm(design, data = trial).

## 14_dose_hormesis — Dose-response and hormesis

Title "Dose-response and hormesis", subtitle "Effective doses with
posterior uncertainty". Function table: bayes_design_dose() (dose design),
bayes_fit_dose_response() (fit dose-response curves), bayes_estimand_ed()
(effective-dose estimands ED10/ED50/ED90), bayes_estimand_hormesis()
(hormesis estimands), bayes_decide_dose() (dose decision under
uncertainty), bayes_nonlinear() (nonlinear curve families),
bayes_optimum() (agronomic optimum) and bayes_economic_optimum() (economic
optimum). Note: ED values with credible intervals; hormesis is estimated,
not assumed. Example: bayes_estimand_ed(fit, levels = c(10, 50, 90)).

## 15_events_zeros_composition_risk — Events, zeros, composition and risk

Title "Events, zeros, composition and risk", subtitle "Named estimands for
hard responses". Function table: bayes_design_event() /
bayes_fit_time_to_event() (time-to-event with cure fraction),
bayes_estimand_event_time() (event-time estimands), bayes_predict_event_by()
(probability of the event by a date), bayes_fit_two_part() (hurdle and
zero-inflated models), bayes_estimand_two_part() (occurrence and amount
estimands), bayes_estimand_composition() (composition estimands) and
bayes_estimand_yield_quantile() (yield-risk predictive quantile). Note:
zeros are information; risk is a quantile, not only a mean. Example:
bayes_estimand_yield_quantile(fit, prob = 0.10).

## 16_decision_reporting — Decision and reporting

Title "Decision and reporting", subtitle "From posterior to the
recommendation". Function table: bayes_utility() (utility functions),
bayes_decision() (decision under uncertainty), bayes_expected_regret()
(expected regret), bayes_value_of_information() / bayes_evsi() (value of
information), bayes_treatment_decision() (treatment choice),
bayes_table() / bayes_export_table() (publication tables), bayes_plot() /
bayes_visual() (figures) and bayes_report() / bayes_report_check()
(auditable report). Note: sequential monitoring and rater/severity models
complete the 1.5.0 layer. Example: bayes_treatment_decision(fit).
