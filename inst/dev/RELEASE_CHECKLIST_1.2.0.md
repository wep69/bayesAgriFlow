# Release checklist 1.2.0

- [ ] Confirm frozen source hash.
- [ ] Run all testthat tests.
- [ ] Fit the spatiotemporal teaching model with brms/CmdStan.
- [ ] Inspect R-hat, ESS, divergences, treedepth, GP and AR parameters.
- [ ] Verify posterior prediction, forecast, exceedance and change outputs.
- [ ] Render all 36 vignettes.
- [ ] Run `R CMD build`.
- [ ] Run `R CMD check --as-cran` on the exact R-built tarball.
