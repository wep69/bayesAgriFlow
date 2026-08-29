# bayesAgriFlow 1.1.0 release checklist

- [ ] Verify frozen source SHA-256.
- [ ] Install package dependencies in a clean local R library.
- [ ] Run all `testthat` tests.
- [ ] Run response-surface numerical recovery tests.
- [ ] Cross-check compatible RSM examples with `rsm` when installed.
- [ ] Fit at least one brms/CmdStan RSM example and inspect R-hat, ESS, divergences, and PPC.
- [ ] Render all 33 vignettes.
- [ ] Run `R CMD build` from the validated source tree.
- [ ] Run `R CMD check --as-cran` on exactly the R-built tarball.
- [ ] Archive logs and final checksums.
