# Local Validation Protocol for bayesAgriFlow 1.0.0

## Frozen snapshot rule

Validate the exact frozen development tarball by SHA-256 before extraction. Do not edit the extracted tree between runtime validation and `R CMD build`. The final release candidate is the tarball produced by R itself, and `R CMD check --as-cran` must run on that exact artifact.

## Core R gates

1. Parse every R source file.
2. Run roxygen2 and audit `NAMESPACE` and `man/` changes.
3. Run the complete testthat suite.
4. Install the clean extracted snapshot in an isolated library.
5. Load all 31 frozen teaching datasets.
6. Execute native CRD, RCBD, Latin-square, factorial, quantitative optimum, and Bayesian-bootstrap workflows.
7. Render all 30 English vignettes.

## Inherited 0.3-0.5 runtime gates

Run representative mixed, repeated-measures, split/split-split/strip-plot, GLMM, nonlinear, spline, GP, spatial, G x E, multivariate, measurement-error, missing-data, censored, ordinal, mixture, and distributional-regression models with brms/CmdStan. Retain parameter-recovery and posterior-predictive checks described in the prior release validation plans.

## Version 1.0.0 model-uncertainty gates

### Formal BMA

Use analytically controlled log marginal-likelihood examples to verify normalization, prior model-probability effects, model-name alignment, and numerical stability. For fitted-model applications, repeat bridge sampling to assess marginal-likelihood stability before computing posterior model probabilities.

### Predictive stacking and pseudo-BMA

Fit compatible candidate brms models to exactly the same observations. Compute PSIS-LOO, inspect Pareto-k diagnostics, then verify stacking and pseudo-BMA weights normalize. Repeat after a defensible change to the candidate set to document weight sensitivity. Do not interpret these weights as posterior model probabilities.

### Model-averaged prediction

Verify that all component models predict the same rows and outcome scale. Compare weighted-mean draws with full mixture draws and confirm that mixture predictions preserve between-model uncertainty. Test both expected-response and posterior-predictive modes.

### Projection predictive selection

Fit a diagnosed reference model to `model_selection`. Run a projection search, inspect the complete performance path, and test projected predictions at several submodel sizes. In the full scientific validation, use cross-validated selection with a validation unit matched to the prediction target. Treat `suggest_size()` as a heuristic and record the final scientific selection rule.

## Version 1.0.0 decision gates

### Utility and regret

Verify linear net-value utility against direct arithmetic. Verify custom nonlinear utility. Confirm that the expected-utility maximizing action also minimizes expected regret under the same draws and that exact utility ties are deterministic.

### Treatment decision

Fit a frozen CRD example and verify `bayes_treatment_decision()` against manually transformed treatment posterior draws. Repeat over a grid of output values and treatment costs.

### EVPI

Verify EVPI is non-negative up to Monte Carlo tolerance, equals expected perfect-information utility minus current maximum expected utility, and falls to zero for identical action utilities.

### EVSI

Use a nested-simulation benchmark with known conditional expected utilities. Check action-label alignment, simulation-size stability, information-cost subtraction, and the theoretical EVSI <= EVPI relation within Monte Carlo error. Any violation must be investigated; it must not be silently clipped.

## CmdStan computational gates

Run representative models with 1 CPU and with the requested parallel-chain CPU budget. Compare posterior estimates within Monte Carlo uncertainty rather than requiring bit identity. Record R, brms, cmdstanr, CmdStan, compiler, OS, seed, chain count, warmup, sampling iterations, adapt_delta, maximum tree depth, and threading.

## Optional PyMC gate

If PyMC/PyMC-BART is installed, run the existing BART smoke workflow. Absence of Python remains non-fatal and must never prevent ordinary package installation or R/Stan workflows.

## Final package gates

1. Run `R CMD build` on the validated extracted source tree.
2. Freeze the R-built `bayesAgriFlow_1.0.0.tar.gz` and calculate SHA-256.
3. Run `R CMD check --as-cran` on exactly that R-built tarball.
4. Review the complete `00check.log` and rendered vignettes visually.
5. Record all runtime versions and hashes in the final release record.
