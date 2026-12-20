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

Cheatsheet 1.5.0 (PDF, 11 pages, complete 186-function map): <https://github.com/wep69/bayesAgriFlow/blob/main/cheatsheet/bayesAgriFlow_cheatsheets_1.5.0.pdf> (also installed under `inst/cheatsheets/`)

Image infographics (English): a dense illustrated series of sixteen
infographics mapping the functions of each layer — purpose, when to use
each function, and a minimal usage example — collected in the
[atlas (PDF, 17 pages)](https://github.com/wep69/bayesAgriFlow/blob/main/inst/infographics/image-en/atlas-infographics-image-en.pdf)
under `inst/infographics/image-en/`, with alternative texts. Numbers in the
illustrations are schematic.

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

## Twelve worked examples

Each example below is self-contained: it uses a frozen teaching dataset
shipped with the package, fits the model, and reports executed results
(posterior summaries, contrasts, figures). Examples 1-5 cover the
classical design core; Examples 6-12 cover the 1.5.0 named-estimand
modules. The Bayesian analogues of the classical ANOVA table are the
parameter summary with credible intervals and `P(>0)`, the pairwise
contrasts with direction probabilities and ROPE, and the residual scale
`sigma`.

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

### Example 6 - Two-part counts and composition (zeros are information)

Pest counts under three treatments, where an effective treatment creates
zeros. A hurdle model separates incidence from intensity; the estimands
are `P(zero)`, the mean conditional on pests being present, and their
product, the marginal mean - never logit coefficients alone.

```r
d <- bayes_teaching_data("two_part")
fit <- bayes_fit_two_part(d, "pests", ~treatment,
                          zero_fixed = ~treatment,
                          family = "hurdle_negbinomial",
                          draws = 2000, seed = 42)   # explicit brms backend
bayes_estimand_two_part(fit, newdata = data.frame(
  treatment = c("control", "bio", "chemical")))
```

![Example 6: hurdle probability and marginal mean](man/figures/ex6-two-part.svg)

| Estimand | Mean | 95% CI |
|---|---|---|
| control: P(zero) | 0.053 | [0.007, 0.135] |
| control: positive mean | 15.394 | [9.977, 23.912] |
| control: marginal mean | 14.573 | [9.447, 22.438] |
| bio: P(zero) | 0.157 | [0.069, 0.277] |
| bio: positive mean | 9.148 | [6.051, 14.113] |
| bio: marginal mean | 7.709 | [5.004, 11.805] |
| chemical: P(zero) | 0.383 | [0.248, 0.527] |
| chemical: positive mean | 3.521 | [2.431, 5.358] |
| chemical: marginal mean | 2.171 | [1.363, 3.390] |

The chemical treatment works on both parts: `P(zero)` rises from 0.05
(control) to 0.38, and where pests remain their mean falls from 15.4 to
3.5, so the marginal mean drops from 14.6 to 2.2 pests. The biological
treatment is intermediate on both parts. Reporting only the marginal
mean would hide *how* each treatment works, which is the agronomic
question.

Composition is the fixed-total analogue: weed species counts out of 60
plants per plot. `bayes_estimand_composition()` returns posterior
composition shares with overdispersion inflation; the negative
correlation between categories is an artefact of the fixed total, not
biological antagonism.

```r
dc <- bayes_teaching_data("composition")
bayes_estimand_composition(bayes_design_composition(
  dc, c("grass", "broadleaf", "sedge"), "treatment"))
```

| Estimand | Mean | 95% CI |
|---|---|---|
| A: grass | 0.498 | [0.422, 0.573] |
| A: broadleaf | 0.335 | [0.266, 0.410] |
| A: sedge | 0.167 | [0.115, 0.226] |
| B: grass | 0.229 | [0.179, 0.283] |
| B: broadleaf | 0.481 | [0.419, 0.541] |
| B: sedge | 0.290 | [0.236, 0.347] |
| C: grass | 0.185 | [0.139, 0.235] |
| C: broadleaf | 0.203 | [0.156, 0.255] |
| C: sedge | 0.612 | [0.553, 0.671] |

Treatment A is grass-dominated (0.50), B broadleaf-dominated (0.48) and
C sedge-dominated (0.61) - a composition shift, not just a density shift.
Declared limitation: this is a per-group Dirichlet summary with Pearson
overdispersion inflation, not Dirichlet-multinomial regression; the brms
route is named in the function documentation.

**Unofficial frequentist equivalence** (reference on the same data, not
a conversion - see Example 1). A negative-binomial GLM has one mean
parameter per treatment and cannot separate incidence from intensity:

| Term | Estimate | Std. error | z | p |
|---|---|---|---|---|
| (Intercept) | 2.005 | 0.190 | 10.55 | 5.06e-26 |
| treatmentchemical | -1.263 | 0.284 | -4.44 | 8.83e-06 |
| treatmentcontrol | 0.629 | 0.266 | 2.37 | 0.018 |

### Example 7 - Yield risk as a predictive quantile estimand

Risk questions ("what yield do I exceed in 9 years out of 10?", "what is
the chance of falling below break-even?") are quantiles of the
*predictive* distribution of a validated model, not a separate
asymmetric-Laplace quantile fit, whose naive intervals can undercover.
Reusing the Example 1 RCBD fit:

```r
nd <- expand.grid(cultivar = factor(c("C1", "C3"), levels = paste0("C", 1:5)),
                  block = factor(paste0("B", 1:4), levels = paste0("B", 1:4)))
pred <- bayes_predict(fit, newdata = nd, type = "predictive", seed = 42)
bayes_estimand_yield_quantile(pred$draws[, 1:2], threshold = 6.5)
```

![Example 7: predictive yield distributions and break-even](man/figures/ex7-risk.svg)

| Cultivar | Estimand | Value |
|---|---|---|
| C1 | q0.1 | 6.792 |
| C1 | q0.25 | 7.016 |
| C1 | q0.5 | 7.249 |
| C1 | q0.75 | 7.481 |
| C1 | q0.9 | 7.692 |
| C1 | P(yield < 6.5) | 0.020 |
| C3 | q0.1 | 7.602 |
| C3 | q0.25 | 7.822 |
| C3 | q0.5 | 8.053 |
| C3 | q0.75 | 8.297 |
| C3 | q0.9 | 8.518 |
| C3 | P(yield < 6.5) | 0.000 |

C3 dominates C1 at every quantile shown, and the downside risk differs
by two orders of magnitude: `P(yield < 6.5 t/ha)` is 0.020 for C1 versus
0.0003 for C3. A mean comparison alone (7.25 vs 8.06 t/ha, Example 1)
would not state that insurance-like difference.

**Unofficial frequentist equivalence:** there is no direct classical
analogue to report here - a frequentist prediction interval is the
closest object, but it does not yield `P(yield < threshold)` for a named
cultivar without distributional assumptions equivalent to the predictive
distribution itself. Declaring the absence is more honest than forcing a
table.

### Example 8 - Prior elicitation, conflict screening and targeted PPC

Priors are part of the model, so 1.5.0 treats them as workflow:
elicit from expert quantiles, pool disagreeing experts without hiding
the disagreement, screen prior-data conflict, and check the model
against statistics tied to the estimand.

```r
a <- bayes_prior_elicit(c("0.25" = 0.2, "0.75" = 0.8), "normal")
b <- bayes_prior_elicit(c("0.25" = 0.0, "0.75" = 0.5), "normal")
bayes_prior_pool(list(a, b), seed = 42)
bayes_check_prior_conflict(prior_draws, posterior_draws)
bayes_check_ppc_targeted(y, yrep)   # zero_prop, mean, sd, q10, q90, max
```

![Example 8: elicited prior vs compatible and conflicting posteriors](man/figures/ex8-priors.svg)

Two quantiles identify the normal exactly (elicited 0.2/0.8 reproduced
to machine precision); that exactness does not validate the tail shape,
which is why prior predictive checking is part of the workflow. The
linear pool of the two experts has median 0.37 t/ha and 90% interval
[-0.32, 1.10] - wider than either expert, preserving disagreement as
width. Conflict screening separates the cases cleanly: a compatible
posterior has standardised shift -0.10, overlap 0.52 and 0% of its mass
outside the prior 95% interval; a conflicting one has shift 2.33,
overlap 0.06 and 93% outside. Targeted PPC on zero-heavy counts checked
against a plain Poisson replication flags exactly the estimand-relevant
failure: observed zero proportion 0.40 vs replicated median 0.14
(predictive p = 0.000), while the mean looks fine (p = 0.94) - the
diagnostic that motivates Example 6.

**Unofficial frequentist equivalence:** none exists, by construction -
elicitation, conflict and predictive checking are statements about
priors and posterior predictive distributions. The honest classical
neighbour is sensitivity analysis, which this workflow makes mandatory
rather than optional: report conclusions under sceptical, weak and
informative priors.

### Example 9 - Time-to-event with a cure fraction

Emergence observed daily (interval-censored) with a fraction that never
emerges. The cure fraction is an estimand, not missing data: `t50` is
the day by which half of *all* sown units have emerged, and it only
exists if the final fraction exceeds 50%.

```r
d <- bayes_teaching_data("event")
fit <- bayes_fit_time_to_event(
  bayes_design_event(d, "day_lower", "day_upper", "event", "treatment"),
  draws = 4000, seed = 42)
bayes_estimand_event_time(fit)                    # t10/t50/t90, final fraction
bayes_predict_event_by(fit, horizon = 7, threshold = 0.5)
```

![Example 9: cumulative emergence](man/figures/ex9-event.svg)

| Estimand | Mean | 95% CI |
|---|---|---|
| control: final fraction | 0.625 | [0.500, 0.779] |
| control: t10 | 4.375 | [3.565, 5.283] |
| control: t50 | 11.001 | [8.976, 14.082] |
| control: t90 | 25.683 | [22.070, 30.464] |
| primed: final fraction | 0.914 | [0.842, 0.967] |
| primed: t10 | 3.070 | [2.485, 3.669] |
| primed: t50 | 6.710 | [6.007, 7.460] |
| primed: t90 | 12.614 | [10.611, 15.951] |

Priming raises the final fraction from 0.63 to 0.91 and halves the
median emergence time (t50 11.0 to 6.7 days); `P(emerged by day 7)` is
0.54 [0.45, 0.62] primed vs 0.27 [0.19, 0.35] control, so the decision
statement "at least half emerged by day 7" has probability 0.79 under
priming and 0.00 under control. Note the honest edge: control t90
(25.7 days) exists in only 0.2% of posterior draws, because the final
fraction rarely reaches 90% - the function reports that instead of
extrapolating a number. Germination-specific workflows remain in the
companion package germinaFlow; this module is the generic
emergence/disease-onset/phenology version.

**Unofficial frequentist equivalence** (reference only). Empirical
cumulative emergence on the same data:

| Treatment | Emerged by day 7 | Final emerged |
|---|---|---|
| control | 0.250 | 0.588 |
| primed | 0.562 | 0.912 |

The empirical fractions match the model at the observed horizon, but
they carry no uncertainty, no interval-censoring handling and no cure
fraction - the plateau at 0.59 is visible, its interpretation as a
never-emerging fraction is the model's contribution.

### Example 10 - Dose-response, hormesis and posterior ED

Herbicide biomass over a dose gradient with low-dose stimulation
(hormesis). `EDp` is the dose on the descending limb producing p% of
the fitted response range; hormesis is reported as peak stimulation in
response units with its dose, not as a bare parameter sign.

```r
d <- bayes_teaching_data("dose_response")
fit <- bayes_fit_dose_response(bayes_design_dose(d, "dose", "biomass"),
                               model = "brain_cousens",
                               draws = 4000, seed = 42)
bayes_estimand_ed(fit)
bayes_estimand_hormesis(fit)
bayes_decide_dose(fit, candidates = c(1, 3, 10, 30, 60, 100),
                  target_response = 5)
```

![Example 10: dose-response with low-dose stimulation](man/figures/ex10-dose.svg)

| Estimand | Mean | 95% CI |
|---|---|---|
| ED10 | 7.60 | [5.71, 9.57] |
| ED50 | 24.85 | [14.31, 46.82] |
| ED90 | 215.35 | [48.96, 523.88] |

| Estimand | Mean | 95% CI |
|---|---|---|
| peak stimulation | 0.989 | [0.344, 1.750] |
| peak dose | 2.034 | [1.305, 2.933] |

Peak stimulation is 0.99 biomass units at dose 2.0 - real but modest.
ED50 is 24.9 [14.3, 46.8]; ED90 exists in only 65% of draws and its
interval [49, 524] extends far beyond the tested doses, which the table
declares rather than hides: the data do not bracket 90% control. The
decision layer, under the declared loss, puts `P(response <= 5)` at
0.10 for dose 30 and 1.00 for dose 60 - the recommendation is only as
defensible as that loss, and the output says so.

**Unofficial frequentist equivalence:** classical ED estimation (e.g.
the `drc` package, delta/Fieller intervals) is the reference analogue;
it is not reproduced here because `drc` is not a dependency of this
package and importing it silently would break the Suggests discipline.
The qualitative reading would agree on ED50; the Bayesian table adds
the existence probability of ED90, which a point-and-interval summary
cannot express.

### Example 11 - AMMI stability: B-WAAS, B-WAASY and selection probability

Eight genotypes in six environments. B-WAAS is posterior instability
(lower is more stable), SM a Mahalanobis stability measure, and B-WAASY
the breeder-weighted performance-stability index (weight is a decision,
reported with the result, not estimated).

```r
d <- bayes_teaching_data("met")
fit <- bayes_fit_ammi(bayes_design_met(d, "genotype", "environment", "yield"),
                      draws = 2000, seed = 42)
bayes_estimand_stability(fit)
bayes_decide_select(fit, top_q = 3)
```

![Example 11: mean performance vs instability](man/figures/ex11-stability.svg)

| Estimand | Mean | 95% CI |
|---|---|---|
| G1: B-WAAS | 1.319 | [0.958, 1.681] |
| G1: SM | 0.588 | [0.436, 0.741] |
| G1: B-WAASY | 39.091 | [29.025, 49.048] |
| G1: mean yield | 5.839 | [5.678, 5.998] |
| G2: B-WAAS | 0.827 | [0.467, 1.205] |
| G2: SM | 0.394 | [0.249, 0.551] |
| G2: B-WAASY | 89.676 | [82.448, 98.077] |
| G2: mean yield | 7.293 | [7.133, 7.448] |
| G3: B-WAAS | 0.802 | [0.427, 1.180] |
| G3: SM | 0.380 | [0.232, 0.535] |
| G3: B-WAASY | 68.272 | [59.554, 78.451] |
| G3: mean yield | 6.535 | [6.382, 6.701] |
| G4: B-WAAS | 1.332 | [0.969, 1.722] |
| G4: SM | 0.599 | [0.448, 0.757] |
| G4: B-WAASY | 51.959 | [42.731, 61.640] |
| G4: mean yield | 6.289 | [6.127, 6.441] |
| G5: B-WAAS | 1.808 | [1.448, 2.196] |
| G5: SM | 0.790 | [0.647, 0.945] |
| G5: B-WAASY | 52.790 | [43.453, 61.810] |
| G5: mean yield | 6.603 | [6.437, 6.757] |
| G6: B-WAAS | 3.120 | [2.751, 3.492] |
| G6: SM | 1.336 | [1.190, 1.484] |
| G6: B-WAASY | 0.011 | [-0.000, 0.000] |
| G6: mean yield | 5.558 | [5.395, 5.720] |
| G7: B-WAAS | 0.510 | [0.150, 0.852] |
| G7: SM | 0.307 | [0.167, 0.447] |
| G7: B-WAASY | 58.973 | [49.707, 67.691] |
| G7: mean yield | 6.042 | [5.879, 6.204] |
| G8: B-WAAS | 0.239 | [0.028, 0.569] |
| G8: SM | 0.240 | [0.118, 0.378] |
| G8: B-WAASY | 70.609 | [64.457, 76.396] |
| G8: mean yield | 6.282 | [6.123, 6.436] |

| Genotype | P(top 3) | Expected rank |
|---|---|---|
| G2 | 1.000 | 1.00 |
| G8 | 0.992 | 2.33 |
| G3 | 0.959 | 2.73 |
| G7 | 0.045 | 4.16 |
| G5 | 0.003 | 5.31 |
| G4 | 0.002 | 5.48 |
| G1 | 0.000 | 6.98 |
| G6 | 0.000 | 8.00 |

G2 is the clear selection: highest mean yield (7.29 t/ha), moderate
instability and `P(top 3)` = 1.00. G8 and G3 follow (0.99, 0.96). G6 is
the cautionary case - lowest yield and by far the most unstable
(B-WAAS 3.12), B-WAASY essentially zero. Selection probability inherits
the B-WAASY weight choice and summarises the tested environments only;
it is not a probability of superiority in a new environment.

**Unofficial frequentist equivalence** (reference only). Classical WAAS
from the SVD of the interaction matrix of cell means, same data:

| Genotype | Mean yield | Classical WAAS (2 axes) |
|---|---|---|
| G1 | 5.84 | 0.306 |
| G2 | 7.29 | 0.173 |
| G3 | 6.54 | 0.179 |
| G4 | 6.29 | 0.314 |
| G5 | 6.60 | 0.416 |
| G6 | 5.56 | 0.676 |
| G7 | 6.04 | 0.162 |
| G8 | 6.28 | 0.115 |

The ranking agrees (G8 most stable, G6 least), but the classical index
is a point value: no interval, no selection probability, and no way to
state that G7 vs G3 stability is uncertain while G6's instability is
not.

### Example 12 - Raters, latent severity and pre-registered sequential monitoring

Visual disease scores from three raters. The hurdle-ordinal model maps
scores to incidence and latent severity percent, and estimates each
rater's severity effect relative to the panel average.

```r
d <- bayes_teaching_data("scoring")
fit <- bayes_fit_rater(bayes_design_scoring(d, "score", "treatment", "rater"),
                       draws = 4000, seed = 42)
bayes_estimand_severity(fit)
bayes_estimand_rater(fit)
```

![Example 12: score distribution by rater](man/figures/ex12-raters.svg)

| Estimand | Mean | 95% CI |
|---|---|---|
| control: incidence P(score>0) | 0.948 | [0.931, 0.962] |
| control: latent severity % | 71.406 | [64.658, 77.420] |
| treated: incidence P(score>0) | 0.764 | [0.702, 0.816] |
| treated: latent severity % | 30.711 | [24.148, 37.458] |

| Estimand | Mean | 95% CI |
|---|---|---|
| R1: severity effect | 0.102 | [-0.445, 0.528] |
| R2: severity effect | 0.443 | [-0.000, 0.972] |
| R3: severity effect | -0.479 | [-0.874, -0.061] |

Treatment cuts latent severity from 71% to 31% and incidence from 0.95
to 0.76. Raters are not interchangeable: R2 scores systematically high
(+0.44) and R3 low (-0.48), so unadjusted score means confound treatment
with panel composition. Latent severity percent is a model-based mapping
of the ordinal scale, calibrated only by the declared scale maximum -
validate against image-based severity before regulatory use.

Sequential monitoring is the decision-layer companion: looks and the
declaration threshold are pre-registered, and the design is calibrated
by simulation before any data arrive.

```r
des <- bayes_design_sequential(c(20, 40, 60), threshold = 0.975)
bayes_simulate_sequential(des, truth = c(0, 0.5), reps = 4000, seed = 42)
bayes_monitor_interim(des, y)   # refuses looks that were not pre-registered
```

| Truth | P(declare) | Expected N |
|---|---|---|
| 0.0 | 0.054 | 58.7 |
| 0.5 | 0.975 | 30.2 |

Under no effect the declaration probability is 0.055 - the price of
three looks, stated before the trial - while power at effect 0.5 is
0.975 with expected sample size 30 instead of the fixed 60. This is a
conjugate-normal teaching model; real designs must simulate their own
outcome model, and adaptive field reallocation remains future work.

**Unofficial frequentist equivalence** (reference only). ANOVA on raw
scores, same data:

| Source | df | Mean Sq | F | p |
|---|---|---|---|---|
| treatment |   1 | 23.408 | 61.62 | 2.29e-12 |
| rater |   2 | 2.925 | 7.70 | 0.000725 |
| Residuals | 116 | 0.380 | - | - |

It detects treatment and rater effects but treats ordinal scores as
interval measurements and cannot state severity in percent or incidence
separately. For the sequential design, the classical analogue is a
fixed-sample test at N = 60: no early stopping, no expected-N saving,
and - if interim looks happen anyway without a rule - an inflated error
rate that the pre-registered simulation makes explicit.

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
