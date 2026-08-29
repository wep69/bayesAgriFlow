# Local validation of bayesAgriFlow 1.1.0

## 1. Prerequisites

Install a current R release, development toolchain, and the package dependencies needed for the workflows you intend to validate. For Stan validation configure `cmdstanr` and CmdStan explicitly. Optional `rsm` and `AlgDesign` checks should be performed when those packages are available.

## 2. Install the frozen source

Verify the distributed SHA-256 first. Extract the frozen source into a clean directory. Do not validate a working tree that has been edited after hashing.

## 3. Static/package tests in R

```r
install.packages(c("testthat", "devtools"))
devtools::test("bayesAgriFlow-1.1.0")
```

Run the advanced-design tests specifically:

```r
testthat::test_file("bayesAgriFlow-1.1.0/tests/testthat/test-advanced-designs-1.1.R")
```

## 4. Numerical checks

Confirm CCD and Box-Behnken run counts, full rank for supported second-order models, trace/determinant/integrated-variance calculations, relative efficiency against self = 1, pseudoquadratic full-rank transformed basis, optimum bounds, assurance range [0,1], and augmentation run counts.

## 5. Bayesian runtime check

Fit the teaching CCD with the native engine and, separately, with brms/CmdStan. For CmdStan inspect divergences, treedepth, R-hat, bulk/tail ESS, MCSE, prior predictive behavior, PPC, and sensitivity to priors.

## 6. Vignette gate

Render all 33 vignettes from a clean installed package. Treat any code/document mismatch as a release blocker.

## 7. Official build/check gate

```sh
R CMD build bayesAgriFlow-1.1.0
R CMD check --as-cran bayesAgriFlow_1.1.0.tar.gz
```

The tarball produced by `R CMD build` is the only artifact that should be called the checked release candidate. Archive the check directory, session information, compiler/CmdStan versions, and SHA-256 of that exact tarball.
