# Conventions for the 1.5.0 modules

- `bayes_design_*()` creates and validates a design object; it never fits.
- `bayes_fit_*()` fits with an explicit backend argument. Optional
  backends (brms/CmdStan) live in Suggests and are never installed or
  activated silently; absence is an informative error or a declared
  base-R fallback, never a silent substitution.
- `bayes_estimand_*()` consumes posterior draws and returns a named
  agronomic estimand with interval and, where relevant, a probability
  against a user-declared threshold in agronomic units.
- `bayes_decide_*()` applies a declared loss/utility; it never invents
  one.
- Every new object carries `layer` (estimation, evidence, prediction or
  decision) and a textual `limitations` field.
- Imports remain base R only. Three executed, labelled examples per
  exported function; one vignette per module; simulated teaching data
  with provenance.
- Contributor gate per module: simulation with known truth
  (coverage/bias of the estimand), targeted posterior predictive check
  on the estimand, and declared limitations. New Bayes factors require
  simulation calibration before being presented.
- pd/ROPE/BF are never reported as an automatic trio; ROPE bounds are
  in agronomic/economic units supplied by the user.
- Meta-analysis / network meta-analysis are out of scope for 1.5.0.
