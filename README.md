# bayesAgriFlow 1.5.0

Release with 156 exports, 26 S3 registrations and 45 vignettes. Version 1.4.0
consolidates the 1.3.0.90xx development line: guided entry points, predictive
calibration, simulation-based calibration, conformal and online calibration,
batch calibration, publication-ready tables and visual exploration, on top of
the 1.3.0 remote-sensing, 1.2.0 spatiotemporal and 1.1.0 advanced-design
modules. See NEWS.md. Historical notes below describe the 1.3.0 baseline.

`bayesAgriFlow` provides a unified, design-aware Bayesian workflow for agricultural and biological experiments. Version 1.3.0 preserves the frozen 1.2.0 line and adds **Remote-Sensing Bayesian Models** for analysis-ready UAV, satellite, proximal-sensor, and field-phenotyping workflows. The module reuses the established spatial, spatiotemporal, measurement-error, prediction, and decision layers rather than creating a separate image-analysis architecture.

## Comece aqui | Start here

Read the guides
`start-pt` or `start-en` after building vignettes.

```r
library(bayesAgriFlow)
bayes_start()
bayes_find("quero comparar cultivares")
d <- bayes_rcbd(bayes_teaching_data("rcbd"), "yield", "cultivar", "block")
guide <- bayes_start(d, quick = TRUE)
guide$guidance
guide$prior_summary
bayes_glossary("ROPE", lang = "en")
```

```mermaid
flowchart TD
    A["Randomization stages"] -->|Two| B["Split plots v05"]
    A -->|One| C["Complete blocks?"]
    C -->|Yes| D["RCBD v02"]
    C -->|No| E["Check independence before CRD v02"]
    D --> F["Check response family"]
    E --> F
    B --> F
    F -->|Counts| G["GLMM v13"]
    F -->|Gaussian| H["Review priors v01 and design-specific engine"]
```

| Randomization or outcome | Start | Continue |
|---|---|---|
| Independent plots or complete blocks | v02 | v04 contrasts |
| Factorial or split plots | v03 or v05 | v10 hierarchy |
| Quantitative dose | v08 | v09 economics |
| Counts | v13 | v06 diagnostics |
| Repeated maps | v33 | v39 change |

## Installation

To install the published GitHub branch with all optional dependencies and rebuild its vignettes, use the following command. Development features may differ.

```r
remotes::install_github(
    "wep69/bayesAgriFlow",
    dependencies = TRUE,
    build_vignettes = TRUE,
    upgrade = "never",
    force = FALSE
)
```

Documentation: <https://wep69.github.io/bayesAgriFlow/>

Cheatsheet 1.4.0 (PDF, 10 pages, complete 156-function map): <https://github.com/wep69/bayesAgriFlow/blob/main/cheatsheet/bayesAgriFlow_cheatsheets_1.4.0.pdf> (also installed under `inst/cheatsheets/`)

## New in 1.5.0: named agronomic estimands

Thirty new functions in six modules, same philosophy (design-aware,
four layers, Imports base R only, optional backends in Suggests):
two-part hurdle/zero-inflated models, composition and yield-risk
quantiles; prior elicitation, pooling, conflict screening and
targeted predictive checks; generic time-to-event with a cure
fraction (germination-specific workflows remain in germinaFlow);
dose-response with hormesis, ED estimands and dose decisions; AMMI
stability indices B-WAAS/B-WAASY/SM with selection probabilities;
many-facet rater models and pre-registered sequential monitoring.
Vignettes v43-v48. Meta-analysis is deliberately out of scope.

## Five worked examples

Each example below is self-contained: it uses a frozen teaching dataset
shipped with the package, fits the model, and reports executed results
(posterior summaries, contrasts, figures). The Bayesian analogues of the
classical ANOVA table are the parameter summary with credible intervals and
`P(>0)`, the pairwise contrasts with direction probabilities and ROPE, and
the residual scale `sigma`.

### Example 1 - One qualitative factor (RCBD, the Bayesian ANOVA)

Five cultivars in four randomized complete blocks.

```r
library(bayesAgriFlow)
d <- bayes_teaching_data("rcbd")
fit <- bayes_fit(bayes_rcbd(d, "yield", "cultivar", "block"),
                 engine = "native", draws = 4000, seed = 42)
bayes_summary(fit)                                   # estimation
bayes_contrasts(fit, "cultivar", rope = c(-0.25, 0.25),
                meaningful = 0.25)                   # comparisons
bayes_evidence(fit)                                  # Bayes factor
bayes_inclusion_bf(fit)                              # term evidence
bayes_diagnose(fit)
```

![Example 1: yield by cultivar with posterior means](man/figures/ex1-rcbd.svg)

Posterior cultivar means (t/ha):

| Cultivar | Posterior mean |
|---|---|
| C1 | 7.25 |
| C2 | 7.64 |
| C3 | 8.06 |
| C4 | 8.03 |
| C5 | 7.64 |

Comparison indices. `pd` is the probability of direction (posterior mass
on the dominant side of zero); `ROPE %` is the posterior mass inside the
region of practical equivalence, here +/-0.25 t/ha, i.e. differences too
small to matter agronomically; `P(|diff|>0.25)` is the probability the
difference exceeds that relevance threshold in either direction. A
contrast is practically decided when pd is near 1 **and** ROPE % is near
0; pd alone only says the sign is certain, not that the effect matters.

![Example 1: pairwise contrasts against the ROPE](man/figures/ex1-contrasts.svg)

| Contrast | Mean | 95% CI | pd | ROPE % | P(|diff|>0.25) |
|---|---|---|---|---|---|
| C1 - C2 | -0.39 | [-0.80, 0.01] | 0.971 | 23.6 | 0.764 |
| C1 - C3 | -0.81 | [-1.21, -0.41] | 1.000 | 0.5 | 0.996 |
| C1 - C4 | -0.79 | [-1.21, -0.38] | 1.000 | 0.6 | 0.995 |
| C1 - C5 | -0.40 | [-0.81, 0.02] | 0.970 | 22.9 | 0.771 |
| C2 - C3 | -0.42 | [-0.86, 0.02] | 0.968 | 21.7 | 0.783 |
| C2 - C4 | -0.39 | [-0.82, 0.04] | 0.965 | 25.1 | 0.749 |
| C2 - C5 | -0.00 | [-0.42, 0.42] | 0.507 | 75.1 | 0.249 |
| C3 - C4 | 0.03 | [-0.39, 0.45] | 0.547 | 76.4 | 0.236 |
| C3 - C5 | 0.42 | [-0.01, 0.85] | 0.972 | 20.7 | 0.793 |
| C4 - C5 | 0.39 | [-0.03, 0.80] | 0.965 | 24.9 | 0.751 |

C3 and C4 form the top group (about 8.0 t/ha), clearly above C1
(ROPE mass under 1%). C2 and C5 are indistinguishable from each other
(pd = 0.51, ROPE 75.1%), as are C3 and C4 (pd = 0.55, ROPE 76.4%). The
intermediate contrasts are the instructive ones: pd near 0.97 says the
sign is almost certain, yet 21-25% of the posterior still lies inside
the ROPE, so practical relevance at the 0.25 t/ha threshold is probable
(`P(|diff|>0.25)` about 0.75-0.79) but not decided. That gap between pd
and ROPE is exactly why both indices are reported. (Note:
`bayes_contrasts()` returns `rope_pct` on the 0-1 proportion scale; the
table above shows percentages.)

Bayes-factor evidence (fitted separately with `BayesFactor` priors, as
`bayes_evidence()` records; BF is relative evidence, not an effect size
and not a posterior probability): the cultivar + block model has
**BF = 12.2** against the block-only denominator (log BF = 2.50,
posterior probability vs denominator 0.92 at prior odds 1), and the
inclusion BF for `cultivar` is **12.3**. On the usual Jeffreys wording
that is strong evidence that cultivar matters, before looking at which
cultivars differ - the contrasts above answer that second question.

**Unofficial frequentist equivalence.** There is no official conversion
between the Bayesian indices above and classical ANOVA/Tukey outputs:
they answer different questions (posterior probabilities about effects
versus error rates under a null), use different conditioning, and the BF
additionally depends on its priors. The table below is only a familiar
reference point computed on the same data, not a translation of the
Bayesian results and not a significance verdict on them.

Classical RCBD ANOVA on the same data:

| Source | df | Sum Sq | Mean Sq | F | p |
|---|---|---|---|---|---|
| block |  3 | 0.47 | 0.16 | 1.46 | 0.276 |
| cultivar |  4 | 2.38 | 0.59 | 5.48 | 0.00955 |
| Residuals | 12 | 1.30 | 0.11 | - | - |

Tukey HSD pairwise comparisons (same data, for reference only):

| Contrast | Diff | 95% CI | p adj |
|---|---|---|---|
| C2-C1 | 0.50 | [-0.24, 1.25] | 0.255 |
| C3-C1 | 0.95 | [0.20, 1.69] | 0.0112 |
| C4-C1 | 0.92 | [0.18, 1.66] | 0.0137 |
| C5-C1 | 0.51 | [-0.23, 1.25] | 0.248 |
| C3-C2 | 0.44 | [-0.30, 1.18] | 0.371 |
| C4-C2 | 0.41 | [-0.33, 1.15] | 0.43 |
| C5-C2 | 0.00 | [-0.74, 0.75] |    1 |
| C4-C3 | -0.03 | [-0.77, 0.71] |    1 |
| C5-C3 | -0.44 | [-1.18, 0.31] | 0.38 |
| C5-C4 | -0.41 | [-1.15, 0.33] | 0.44 |

The qualitative reading agrees here (cultivar effect present, C3/C4 on
top), but note what each framework cannot say: the p-value does not give
`P(C3 > C1)`, Tukey does not give the probability a difference exceeds
0.25 t/ha, and neither frequentist table can express the ROPE statement
that C2 and C5 are practically equivalent - absence of significance is
not evidence of equivalence, whereas ROPE mass is.

### Example 2 - Two qualitative factors (factorial with interaction)

Two cultivars x three fertilizer levels in blocks; the interaction terms
answer whether the fertilizer response depends on the cultivar.

```r
d <- bayes_teaching_data("factorial")
fit <- bayes_fit(bayes_factorial(d, "yield", c("cultivar", "fertilizer"),
                                 block = "block"),
                 engine = "native", draws = 4000, seed = 42)
bayes_summary(fit)
bayes_contrasts(fit, "fertilizer", rope = c(-0.25, 0.25),
                meaningful = 0.25)
bayes_evidence(fit)
bayes_inclusion_bf(fit)
```

![Example 2: cultivar by fertilizer interaction](man/figures/ex2-factorial.svg)

Term indices (ROPE = +/-0.25 t/ha):

| Term | Mean | 95% CI | pd | ROPE % |
|---|---|---|---|---|
| cultivarB | 0.45 | [0.05, 0.85] | 0.988 | 15.8 |
| fertilizerF1 | 0.51 | [0.10, 0.92] | 0.992 | 9.9 |
| fertilizerF2 | 0.70 | [0.29, 1.10] | 0.999 | 1.5 |
| cultivarB:fertilizerF1 | 0.13 | [-0.43, 0.68] | 0.682 | 57.9 |
| cultivarB:fertilizerF2 | 0.65 | [0.11, 1.24] | 0.989 | 7.2 |

![Example 2: fertilizer contrasts against the ROPE](man/figures/ex2-contrasts.svg)

Both main effects are positive with high probability. The
`cultivarB:fertilizerF2` interaction (0.65, 95% CI [0.11, 1.24],
pd = 0.989, ROPE 7.2%) shows cultivar B responds extra to the highest
fertilizer level, while the F1 interaction is practically undecided
(pd = 0.68, ROPE 57.9% - most of its posterior mass is inside the
equivalence region).

Bayes-factor evidence over the model space (vs block-only denominator):
cultivar + block BF = 10.5; fertilizer + block BF = 29.3; additive
cultivar + fertilizer + block BF = 17,732; full interaction model
BF = 20,301. Inclusion BFs: cultivar 841, fertilizer 2,211, interaction
4.9. The interaction model is only about 1.14 times as supported as the
additive model (20,301/17,732), so term-level evidence for the
interaction is positive but modest - consistent with one strong and one
undecided interaction contrast above, and a reminder to read inclusion
BFs together with the contrast table, not instead of it.

**Unofficial frequentist equivalence** (same caveat as Example 1: a
reference point on the same data, not a conversion). Classical factorial
ANOVA:

| Source | df | Sum Sq | Mean Sq | F | p |
|---|---|---|---|---|---|
| block |  3 | 0.11 | 0.04 | 0.36 | 0.781 |
| cultivar |  1 | 3.10 | 3.10 | 31.89 | 4.64e-05 |
| fertilizer |  2 | 4.56 | 2.28 | 23.50 | 2.39e-05 |
| cultivar:fertilizer |  2 | 0.49 | 0.24 | 2.51 | 0.114 |
| Residuals | 15 | 1.46 | 0.10 | - | - |

The classical interaction test pools both interaction degrees of freedom
into one F test; the Bayesian table separates F1 (undecided, mostly
inside the ROPE) from F2 (decided), which is the agronomically useful
distinction the pooled test cannot make.

### Example 3 - Qualitative x quantitative (cultivar-specific regression)

Three cultivars over a nitrogen gradient; each cultivar gets its own
intercept and slope.

```r
d <- bayes_teaching_data("qual_quant")
fit <- bayes_fit(bayes_qual_quant(d, "yield", "cultivar", "nitrogen"),
                 engine = "native", draws = 4000, seed = 42)
bayes_summary(fit)
grid <- expand.grid(cultivar = c("C1", "C2", "C3"),
                    nitrogen = seq(0, 240, by = 10))
pred <- bayes_predict(fit, newdata = grid)$summary
```

![Example 3: cultivar-specific nitrogen response](man/figures/ex3-qual-quant.svg)

Parameter indices (pd = probability of direction):

| Parameter | Mean | 95% CI | pd |
|---|---|---|---|
| (Intercept) | 5.9221 | [5.2530, 6.5869] | 1.000 |
| cultivarC2 | 0.5430 | [-0.3955, 1.5075] | 0.867 |
| cultivarC3 | -0.2277 | [-1.1782, 0.7318] | 0.688 |
| nitrogen | 0.0223 | [0.0166, 0.0279] | 1.000 |
| cultivarC2:nitrogen | 0.0006 | [-0.0073, 0.0083] | 0.554 |
| cultivarC3:nitrogen | 0.0009 | [-0.0070, 0.0089] | 0.588 |

The common nitrogen slope is firmly positive (0.022 t/ha per kg/ha,
pd = 1.000), but the slope differences between cultivars are small and
uncertain (pd near 0.55-0.59): the data support parallel response lines
with a possible intercept advantage for C2, not cultivar-specific
nitrogen recommendations. That negative result is itself the
decision-relevant output. Automatic Bayes-factor evidence in this
package covers ANOVA-like designs (Examples 1-2); for regression models
like this one, model comparison should use an explicit route (for
example bridge-sampled brms fits via `bayes_bf()`, or LOO stacking),
because a BF without stated priors on slopes would be a number without
a meaning.

**Unofficial frequentist equivalence** (reference only, not a
conversion). Classical ANCOVA-style ANOVA and coefficient table on the
same data:

| Source | df | Sum Sq | Mean Sq | F | p |
|---|---|---|---|---|---|
| cultivar |  2 | 7.78 | 3.89 | 4.16 | 0.0198 |
| nitrogen |  1 | 173.46 | 173.46 | 185.64 | 7.47e-21 |
| cultivar:nitrogen |  2 | 0.03 | 0.02 | 0.02 | 0.983 |
| Residuals | 66 | 61.67 | 0.93 | - | - |

| Parameter | Estimate | Std. error | t | p |
|---|---|---|---|---|
| (Intercept) | 5.9093 | 0.3498 | 16.89 | 1.17e-25 |
| cultivarC2 | 0.5707 | 0.4947 | 1.15 | 0.253 |
| cultivarC3 | -0.2206 | 0.4947 | -0.45 | 0.657 |
| nitrogen | 0.0223 | 0.0029 | 7.73 | 8.06e-11 |
| cultivarC2:nitrogen | 0.0004 | 0.0041 | 0.10 | 0.917 |
| cultivarC3:nitrogen | 0.0008 | 0.0041 | 0.19 | 0.854 |

Here the readings coincide closely because the design is balanced and
the priors are weak: estimates match posterior means to the decimals
shown, and the interaction is negligible in both frameworks (classical
p = 0.98; Bayesian slope-difference pd near 0.55). The equivalence is
numerical coincidence of this well-behaved case, not a general identity:
with small samples, unbalanced designs or informative priors the two
frameworks legitimately diverge, and only the Bayesian table states
probabilities about the effects themselves.

### Example 4 - Spatiotemporal model (spatial GP + AR(1) time)

Repeated yield measurements on a plot grid over 28 days, two treatments.
This design fits through the optional brms/CmdStan backend.

```r
d <- bayes_teaching_data("spatiotemporal")
des <- bayes_spatiotemporal(d, "yield", x_coord = "x", y_coord = "y",
                            time = "day", subject = "plot_id",
                            fixed = ~ treatment)
comp <- bayes_compute(backend = "cmdstanr", n_cpus = 2, chains = 2,
                      parallel_chains = 2, iter_warmup = 500,
                      iter_sampling = 1000, seed = 42)
fit <- bayes_fit(des, engine = "brms", compute = comp)
bayes_st_parameters(fit)
bayes_st_exceedance(fit, threshold = 6)
```

![Example 4: trajectories and day-28 yield map](man/figures/ex4-spatiotemporal.svg)

Estimated space-time parameters:

| Parameter | Mean | 95% CI |
|---|---|---|
| ar[1] | 1.314 | [1.252, 1.380] |
| sdgp_gpxy | 0.376 | [0.085, 1.064] |
| lscale_gpxy | 0.444 | [0.205, 0.945] |

| Treatment | Mean P(yield > 6) at day 28 |
|---|---|
| A | 0.798 |
| B | 0.934 |

The spatial GP component is present but modest relative to the temporal
structure, and by day 28 treatment B plots have a higher posterior
probability of exceeding 6 t/ha than treatment A. Exceedance maps, not
only mean maps, are the decision product of this layer.

### Example 5 - Advanced: Gaussian-process response surface

Yield over a nitrogen x water grid, predicted with the conditional GP
engine; the hyperparameter grid weights show which length-scale the data
support.

```r
d <- bayes_teaching_data("gp")
grid <- expand.grid(nitrogen = seq(0, 180, by = 30),
                    water = c(40, 55, 70, 85, 100))
hyp <- data.frame(ell = c(30, 60, 120), amplitude = 1)
g <- bayes_gp_draws(d, grid, "yield", coords = c("nitrogen", "water"),
                    grid = hyp, draws = 4000, seed = 42)
pred <- data.frame(grid, mean = colMeans(g$draws),
                   sd = apply(g$draws, 2, sd))
head(pred[order(-pred$mean), ])
```

![Example 5: GP predicted yield surface](man/figures/ex5-gp.svg)

Length-scale support:

| Length-scale | Weight |
|---|---|
|  30 | 0.000 |
|  60 | 1.000 |
| 120 | 0.000 |

Highest predicted combinations:

| Nitrogen | Water | Predicted yield | Posterior SD |
|---|---|---|---|
| 180 | 100 | 15.09 | 1.15 |
| 150 | 100 | 15.08 | 1.15 |
| 120 | 100 | 14.63 | 1.12 |
| 180 |  85 | 14.02 | 1.14 |
| 150 |  85 | 13.99 | 1.14 |

The surface rises toward high nitrogen and high water, with the top
combinations statistically tied (posterior SD about 1.15 t/ha) - the GP
quantifies that plateau instead of naming a single spurious optimum, and
the grid weights concentrate on the intermediate length-scale.

## What 1.3.0 adds

Version 1.3.0 starts after sensor-specific preprocessing. It accepts analysis-ready tabular features and optionally interoperates with `terra::SpatRaster` and `sf` for explicit extraction. It adds common vegetation indices, lightweight sensor-reference calibration, Bayesian phenotyping models, multi-sensor fusion, known predictor-error propagation, posterior uncertainty summaries, map-ready outputs, and posterior change between acquisition times. `terra`, `sf`, `brms`, and CmdStan remain optional capabilities and are never installed silently.

### Remote-sensing data and indices

```r
d <- bayes_teaching_data("uav")
rs <- bayes_rs_data(d, "x", "y", id = "plot_id", source = "uav")
z <- bayes_rs_indices(d, nir = "nir", red = "red", blue = "blue", red_edge = "red_edge")
```

### Design-aware phenotyping

```r
des_rs <- bayes_rs_phenotype(
  d, trait = "biomass",
  features = c("ndvi", "ndre", "canopy_height"),
  x_coord = "x", y_coord = "y", block = "block"
)
bayes_plan(des_rs)
```

### Known sensor uncertainty

```r
des_me <- bayes_rs_model(
  d, "biomass", "ndvi",
  predictor_sd = c(ndvi = "ndvi_se"),
  spatial = FALSE
)
```

When the optional brms route is fitted, the error-prone predictor is represented through an explicit latent `mi()` submodel.

### Multi-sensor fusion

```r
f <- bayes_teaching_data("sensor_fusion")
des_fusion <- bayes_rs_fusion(
  f, "biomass",
  sources = list(
    uav = c("uav_ndvi", "height"),
    satellite = "sat_ndvi"
  ),
  x_coord = "x", y_coord = "y"
)
```

### Posterior maps and change

```r
if (FALSE) {
  fit_rs <- bayes_fit(des_rs, engine = "brms",
                      compute = bayes_compute(backend = "cmdstanr"))
  pred <- bayes_rs_predict(fit_rs, prediction_grid)
  unc  <- bayes_rs_uncertainty(pred, threshold = 5, direction = "below")
  map  <- bayes_rs_map(pred, quantity = "posterior_sd")
  chg  <- bayes_rs_change(fit_rs, two_date_grid, 14, 28, threshold = 0.5)
}
```

## Inherited from 1.2.0: Spatiotemporal Models

The 1.2.0 layer remains available unchanged, including `bayes_spatiotemporal()`, separable space-time covariance utilities, AR(1) repeated-series structure, posterior forecasting, exceedance probabilities, matched-location change, and monitoring audits. Version 1.3.0 reuses this architecture when remote-sensing acquisitions are indexed by both location and time.

## Stable workflow

The package keeps the same public logic established in 1.0.0:

```r
library(bayesAgriFlow)

design <- bayes_rcbd(
  data = bayes_teaching_data("rcbd"),
  response = "yield",
  treatment = "cultivar",
  block = "block"
)

fit <- bayes_fit(design, engine = "native", draws = 4000, seed = 20260826)
bayes_summary(fit)
bayes_predict(fit)
```

The four inferential layers remain separate: **estimation**, **evidence**, **prediction**, and **decision**.

## New in 1.1.0: Advanced Experimental Designs

### Generate and audit response-surface designs

```r
ccd <- bayes_ccd(
  factors = c("N", "P", "K"),
  center_points = 6,
  type = "circumscribed",
  alpha = "rotatable"
)

bayes_rsm_audit(ccd)
```

The module supports central composite and Box-Behnken generation, candidate-set A/D/I/G optimal search, matrix-efficiency diagnostics, region sensitivity, multi-criterion ranking, and cost-efficiency summaries.

### Compare matrices before field work

```r
cmp <- bayes_compare_designs(list(
  CCD = bayes_ccd(c("x1", "x2")),
  BBD = bayes_box_behnken(c("x1", "x2", "x3"))
))
```

Criteria are kept explicit rather than collapsed into a single universal ranking. In particular, determinant-based and integrated-prediction criteria can favor different designs.

### Bayesian pre-experimental evaluation

```r
info <- bayes_design_information(ccd, prior_sd = 2.5, sigma = 1)
assurance <- bayes_rsm_assurance(ccd, target = "precision")
```

This extends geometry-only design selection toward prior-informed expected posterior precision and simulation-based assurance.

### Fit and interpret Bayesian response surfaces

```r
dat <- bayes_teaching_data("ccd")
des <- bayes_rsm(dat, "yield", c("coded_N", "coded_P"))
fit <- bayes_fit(des, engine = "native", draws = 4000)

can <- bayes_rsm_canonical(fit)
opt <- bayes_rsm_optimum(
  fit,
  bounds = list(coded_N = c(-1.5, 1.5), coded_P = c(-1.5, 1.5))
)
```

Posterior geometry includes stationary-point uncertainty and probabilistic maximum/minimum/saddle classification. Bounded biological/economic optimization, ridge search, steepest paths, desirability, and sequential augmentation are also exposed.

### Pseudoquadratic fertilizer-response models

```r
d <- bayes_teaching_data("pseudoquadratic")
des <- bayes_pseudoquadratic(
  d, "yield", c("N_code", "P_code"), powers = 0.5
)
```

Fractional-power terms are created through an identifiable transformed basis and are never silently substituted for the ordinary quadratic model.

## Scientific scope inherited from 1.0.0

The stable baseline continues to cover randomized designs, Latin squares, factorial and split-plot families, mixed/repeated/GLMM models, quantitative regression and optima, nonlinear models, splines, Gaussian processes, Bayesian bootstrap, optional BART, spatial field trials, genotype-by-environment models, multivariate outcomes, measurement error, missing data, censoring, ordinal models, finite mixtures, distributional regression, model averaging, projection-predictive selection, utility/regret, EVPI and EVSI.

## Optional backends

Heavy software is never silently installed. `brms`, `cmdstanr`, `rstan`, `rsm`, `AlgDesign`, `BayesFactor`, `loo`, `projpred`, `bridgesampling`, PyMC and PyMC-BART remain optional capability providers. Use `bayes_capabilities()` and `bayes_compute_info()` to inspect the environment.

## Documentation and consolidated public boundary

Version 1.3.0 contains **40 extensive English vignettes** spanning the stable 1.0.0 core and the three additive 1.x modules. The module-specific additions are:

- 1.1.0: `v30`--`v32`, Advanced Experimental Designs and Bayesian response surfaces;
- 1.2.0: `v33`--`v35`, Spatiotemporal Models;
- 1.3.0: `v36`--`v39`, Remote-Sensing Bayesian Models.

The package ships **40 frozen simulated `agri_*.csv` teaching datasets** plus the separate `briones_martinez_2002_efficiency.csv` benchmark asset.

The public `bayesAgriFlow` line is consolidated at **1.3.0** for this release cycle. Causal inference, mediation, path analysis, CFA, and SEM are intentionally outside this package boundary and are intended for a separate companion package rather than being appended to this release.

## Stability and validation

Version 1.3.0 is additive relative to 1.0.0--1.2.0. The consolidated source exposes 136 public functions and 26 registered S3 methods. Formal release validation requires local R execution, the complete historical unit/integration suite, representative optional-backend sampling, all 40 vignette renders, `R CMD build`, and `R CMD check --as-cran` on the exact R-built tarball. Static validation alone is not presented as CRAN validation. See `inst/dev/LOCAL_VALIDATION_1.3.0.md` and `inst/dev/PUBLIC_CONSOLIDATION_1.3.0.md`.
