# bayesAgriFlow 1.0.0 Static Source Validation

Checks passed: **44**  
Checks failed: **0**  
Release warnings/blockers: **1**

- PASS: DESCRIPTION identifies bayesAgriFlow 1.0.0
- PASS: 1.0 consolidated scope documented
- PASS: heavy backends remain optional
- PASS: all R source files pass delimiter/string screening ([])
- PASS: no pre-1.0 runtime version constants remain in R code ([])
- PASS: all exported functions are defined (95 exports)
- PASS: consolidated API has 95 exports (95)
- PASS: all registered S3 methods are defined (17 registered)
- PASS: consolidated API has 17 registered S3 methods (17)
- PASS: all exports have Rd aliases
- PASS: every exported function has >=3 labeled examples ([])
- PASS: package-level Rd identifies 1.0.0
- PASS: 1.0 release asset present: CONSOLIDATION_1.0.0.md
- PASS: 1.0 release asset present: API_STABILITY_1.0.0.md
- PASS: 1.0 release asset present: RELEASE_CHECKLIST_1.0.0.md
- PASS: 1.0 release asset present: MIGRATION_0.6.0_TO_1.0.0.md
- PASS: 1.0 release asset present: API_INVENTORY_1.0.0.csv
- PASS: 1.0 release asset present: STATIC_IMPLEMENTATION_1.0.0.md
- PASS: 1.0 release asset present: RUNTIME_VALIDATION_1.0.0.R
- PASS: 1.0 release asset present: LOCAL_VALIDATION.md
- PASS: package CITATION present
- PASS: 0.6 confirmed as final pre-1.0 release
- PASS: runtime validation script passes static screening
- PASS: runtime harness targets 1.0.0
- PASS: VALIDATE_FROZEN_SNAPSHOT.sh targets frozen 1.0.0 tarball
- PASS: VALIDATE_FROZEN_SNAPSHOT.ps1 targets frozen 1.0.0 tarball
- PASS: 30 vignette sources present (30)
- PASS: all vignettes >=300 source lines ([])
- PASS: vignette index entries complete and unique (30)
- PASS: vignette fences balanced ([])
- PASS: current vignettes contain no stale 0.6.0 release labels ([])
- PASS: 29 unique verified BibTeX keys (29)
- PASS: all vignette citation keys resolve ([])
- PASS: 29 references retain two-source verification (29)
- PASS: 31 teaching datasets represented in metadata (31)
- PASS: all metadata CSV files exist ([])
- PASS: RCBD teaching data preserve balanced block structure ({'B1': 5, 'B2': 5, 'B3': 5, 'B4': 5})
- PASS: spatial teaching data retain unique coordinates (80)
- PASS: GxE teaching data retain genotype/environment/block fields
- PASS: selected Portuguese marker screen is clean ([])
- PASS: no hard-coded personal absolute paths in release-relevant code ([])
- PASS: no accidental render/temp products ([])
- PASS: current Rd files contain no stale 0.6.0 release labels ([])
- PASS: API inventory covers all exports (95)

## Release warnings / unresolved runtime prerequisites

- WARNING: maintainer email confirmed: DESCRIPTION still contains the explicit maintainer-email placeholder

## Runtime status

This report is static source validation only. R parsing, roxygen2, testthat, vignette rendering, brms/CmdStan sampling, optional PyMC/projpred runtime gates, R CMD build, and R CMD check --as-cran remain mandatory runtime release gates.
