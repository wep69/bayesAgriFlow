# bayesAgriFlow 1.0.0 API Stability Policy

## Stable public surface

The exported function names in NAMESPACE, the principal S3 classes, and the design -> fit -> diagnostics/effects/evidence/prediction/decision/report workflow define the initial stable 1.x API.

## Compatibility principles

- Existing arguments should retain scientific meaning across compatible 1.x releases.
- New optional arguments should default to behavior compatible with 1.0 whenever feasible.
- Scientifically incompatible changes require explicit release notes and a deprecation path when technically possible.
- Backend changes must not silently change likelihood, prior, grouping structure, estimand, or decision utility.
- Objects retain backend provenance so upstream numerical changes can be audited.
- Optional backends may evolve with upstream packages, but absence of an optional backend must not prevent the core package from loading.

## Not guaranteed

Exact bitwise equality of MCMC draws across compiler, Stan, BLAS, CPU-threading, or upstream package versions is not guaranteed. Reproducibility claims are based on the documented seed, model, priors, software versions, computation controls, diagnostics, and Monte Carlo precision.
