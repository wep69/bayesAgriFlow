# bayesAgriFlow 1.0.0 Consolidation Audit

## Decision

Development version 1.0.0 is the final pre-1.0 release. No 0.7.0 development release is part of the consolidated history. Version 1.0.0 is formed from the 1.0.0 source tree after final version normalization, documentation cleanup, stale-roadmap correction, and release-harness regeneration.

## Development lineage

- 0.1.0: design-aware Bayesian foundations, CRD/RCBD/Latin/factorial/split-plot, priors, BF, ROPE, CmdStan controls.
- 0.2.0: quantitative regression, ANCOVA, qualitative-by-quantitative models, biological/economic optima.
- 0.3.0: mixed models, repeated measures, split-split/strip plots, heterogeneous residuals, GLMMs.
- 0.4.0: nonlinear models, splines, Gaussian processes, Bayesian bootstrap, optional PyMC/PyMC-BART.
- 0.5.0: spatial, G x E, multivariate, measurement error, missing data, censoring, ordinal, mixture, distributional regression.
- 1.0.0: model uncertainty, predictive weighting, formal BMA, projection predictive selection, utility/regret, EVPI/EVSI.
- 1.0.0: stable consolidation of the entire implemented sequence.

## Consolidation rules

1. No scientific feature was silently removed during the 1.0 version transition.
2. Historical release notes remain in NEWS.
3. Current-facing code messages, documentation, vignettes, and runtime scripts identify the stable release as 1.0.0.
4. Outdated statements that described already implemented 0.5/0.6 capabilities as future work were revised.
5. The 29-reference verified bibliography is retained without fabricating new citation metadata.
6. Heavy backends remain optional and are not silently installed or activated.
7. Runtime validation remains a distinct release gate from static source validation.
