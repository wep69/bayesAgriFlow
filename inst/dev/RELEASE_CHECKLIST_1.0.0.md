# bayesAgriFlow 1.0.0 Release Checklist

## Completed in the current environment

- [x] Consolidate 0.1.0--1.0.0 source functionality.
- [x] Confirm 1.0.0 as the final pre-1.0 development release.
- [x] Set DESCRIPTION and current-facing documentation to 1.0.0.
- [x] Preserve full historical NEWS.
- [x] Refresh package-level documentation and release architecture.
- [x] Preserve the verified reference ledger.
- [x] Prepare 1.0 runtime validation scripts.
- [x] Generate deterministic development tarball/ZIP and SHA-256 manifests.
- [x] Validate the frozen archive statically.

## Mandatory local runtime gates before a CRAN-ready claim

- [ ] Replace the placeholder maintainer email in DESCRIPTION with the confirmed address.
- [ ] Parse all R files with R.
- [ ] Regenerate/check roxygen documentation.
- [ ] Run testthat.
- [ ] Render all 30 vignettes.
- [ ] Run representative BayesFactor, brms/CmdStan, loo/projpred and optional PyMC gates.
- [ ] Run parameter-recovery and 1-versus-N-CPU checks.
- [ ] Run `R CMD build` from the validated source.
- [ ] Freeze the exact R-built tarball and calculate SHA-256.
- [ ] Run `R CMD check --as-cran` on that exact R-built tarball.
- [ ] Inspect the complete 00check.log and generated documentation.
