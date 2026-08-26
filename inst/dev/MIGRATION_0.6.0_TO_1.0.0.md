# Migration from bayesAgriFlow 1.0.0 to 1.0.0

Version 1.0.0 is a consolidation release, not a redesign. No intentional breaking change was introduced in the principal exported API. Existing 1.0.0 workflows should continue to use the same design constructors, `bayes_fit()`, posterior summaries, diagnostics, prediction, model-comparison, and decision functions.

The main changes are release metadata, corrected documentation of capabilities that were already implemented, a stable 1.x compatibility policy, and a regenerated 1.0 validation/freeze workflow. Users should nevertheless re-run their analysis under 1.0 and retain the new provenance because backend and package versions are part of a reproducible Bayesian analysis.
