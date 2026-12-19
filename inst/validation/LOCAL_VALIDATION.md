# bayesAgriFlow — Local validation guide

Version covered: **1.4.0** (development build, 156 exports, 26 S3 methods, 45 vignettes).
Reference validation actually executed for this version: R 4.6.2 on Linux x86_64 —
`R CMD check --as-cran --no-manual` on the built tarball finished with **Status: 1 NOTE**
(CRAN-incoming only: new submission, development version, `cmdstanr`/`rsmFlow` outside
mainstream repositories) and testthat **FAIL 0 | WARN 0 | SKIP 7 | PASS 387** with 16
Suggests absent. Anything below marked **NOT EXECUTED HERE** was not run in that
environment and must be verified on your machine.

## 1. Prerequisites

- R >= 4.2.0. The core (native conjugate engine) needs only base/recommended packages:
  `stats`, `utils`, `graphics`, `parallel`, `grDevices`.
- Optional engines are never installed silently. `bayes_capabilities()` and
  `bayes_compute_info()` report what is available.
- To build vignettes from source you need `knitr`, `rmarkdown` and a working `pandoc`.
- Windows: Rtools matching your R version is required only for optional compiled
  backends (RStan/CmdStan) and for checks that compile code. **NOT EXECUTED HERE**
  (no Windows machine in the reference environment).

## 2. Installation routes

### 2.1 From the release tarball (recommended for validation)

```r
install.packages("bayesAgriFlow_1.4.0.tar.gz", repos = NULL, type = "source")
library(bayesAgriFlow)
packageVersion("bayesAgriFlow")  # expect 1.4.0
```

Verify integrity first against `SHA256SUMS.txt` shipped with the release
(SHA-256 of the 9013 tarball: `524dd4b45e8d578516ec3ea3fc36be1645c37d0866d4e72e802b999c85c766c3`).

### 2.2 From GitHub with remotes — without built vignettes

```r
remotes::install_github("wep69/bayesAgriFlow", dependencies = TRUE,
                        build_vignettes = FALSE, upgrade = "never")
```

### 2.3 From GitHub with remotes — with built vignettes

`remotes::install_github()` exposes the `build_vignettes` switch:

```r
remotes::install_github("wep69/bayesAgriFlow", dependencies = TRUE,
                        build_vignettes = TRUE, upgrade = "never")
browseVignettes("bayesAgriFlow")  # expect start-en, start-pt, v00-v42
```

### 2.4 From GitHub with pak

`pak::pkg_install()` does **not** expose an equivalent public `build_vignettes`
switch; a direct pak install must not be assumed to have built the vignettes.

```r
pak::pkg_install("wep69/bayesAgriFlow")   # package only; vignettes not guaranteed
```

Pak-assisted route with built vignettes: let pak resolve dependencies, then build
and install the source tarball explicitly, and verify vignette availability:

```r
pak::pkg_install(c("knitr", "rmarkdown"))          # vignette toolchain
# in a shell, from a clone or unpacked source:
#   R CMD build bayesAgriFlow
#   R CMD INSTALL bayesAgriFlow_1.4.0.tar.gz
browseVignettes("bayesAgriFlow")                    # verify; do not assume
```

GitHub installation routes: **NOT EXECUTED HERE** for 9013 (validated from the local
tarball instead). Record which route you used in the results template below.

## 3. Smoke test (native engine, no optional packages)

```r
library(bayesAgriFlow)
d   <- bayes_teaching_data("rcbd")
des <- bayes_rcbd(d, "yield", "cultivar", "block")
bayes_design_audit(des)
fit <- bayes_fit(des, engine = "native", draws = 4000, seed = 42)
bayes_diagnose(fit)     # expect Status: PASS (conjugate engine; no MCMC diagnostics)
bayes_summary(fit)      # finite means/intervals for intercept, cultivar, block
bayes_contrasts(fit)
```

Expected: no error, finite posterior summaries, diagnostics PASS with the note that
R-hat/ESS/divergences do not apply to the native engine.

## 4. Test suite

From an unpacked source directory or via the check in section 6:

```r
# with the package installed and testthat available:
testthat::test_package("bayesAgriFlow")
```

Reference result (R 4.6.2, Linux, 16 Suggests absent):
`[ FAIL 0 | WARN 0 | SKIP 7 | PASS 387 ]`. Skips are expected when optional packages
(brms, loo, terra, sf, reticulate/PyMC, vdiffr, officer, openxlsx, ...) are absent;
a FAIL is not. With the full Suggests set the origin environment recorded
403 PASS / 1 SKIP on the previous build; re-record your own counts.

## 5. Optional engines (each is opt-in)

| Engine | Needs | Entry points | Status in reference env |
|---|---|---|---|
| brms + CmdStan | brms, cmdstanr, posterior, loo, CmdStan + C++ compiler | `bayes_setup_cmdstan()`, `bayes_compute(backend="cmdstanr")` | NOT EXECUTED HERE |
| brms + RStan | brms, rstan, posterior, loo, C++ toolchain | `bayes_compute(backend="rstan")` | Executed on 9011 evidence (hierarchical fit PASS, R-hat max 1.009786); re-run for 9013 |
| PyMC / PyMC-BART | reticulate + Python with pymc, pymc-bart, arviz, numpy | `bayes_pymc_info()`, `bayes_setup_pymc()` | NOT EXECUTED HERE |
| LOO / stacking | loo (+ brms fits) | `bayes_loo()`, `bayes_model_weights()` | Alignment checks run without loo; PSIS itself NOT EXECUTED HERE |
| Spatial / remote sensing | terra, sf | `bayes_rs_extract()`, `bayes_rs_map()` | NOT EXECUTED HERE |
| DOCX/XLSX export | officer, openxlsx | `bayes_export_table()` | Skipped here (packages absent) |

The local kit validator automates the engine checks and never installs anything:

```sh
Rscript --vanilla validar.R            # native, SBC, GP; LOO if loo present
Rscript --vanilla validar.R --brms     # + brms/CmdStan, LOO, stacking, approx. GP
Rscript --vanilla validar.R --rstan    # + brms/RStan equivalents
Rscript --vanilla validar.R --pymc     # + PyMC-BART
```

Exit codes: `0` all requested checks passed, `1` a check failed, `2` a requested
check was skipped for missing dependencies. Reference run for 9013 (Linux):
PASS native/fixed prior, SBC native, conditional GP; SKIP LOO PSIS (loo absent),
exit code 2; engines not requested. The eight worked examples in the kit
(`exemplos/validar.R`) executed and verified in the reference environment.

## 6. Full package check

Linux/macOS shell (Windows: use the kit's `validar_pacote.ps1`, section 7):

```sh
R CMD build bayesAgriFlow
_R_CHECK_FORCE_SUGGESTS_=false R CMD check --as-cran --no-manual bayesAgriFlow_1.4.0.tar.gz
```

Expected for 9013: `Status: 1 NOTE` (CRAN incoming: new submission, development
version, cmdstanr/rsmFlow repositories). Drop `_R_CHECK_FORCE_SUGGESTS_=false` only
when every Suggests package is installed. `--no-manual` skips the PDF manual;
building it additionally requires a LaTeX installation (**NOT EXECUTED HERE** for
9013; the shipped manual PDF is from the 1.3.0 line).

## 7. Windows 11

Use the PowerShell kit (`validacao_windows/`) as described in the companion
`VALIDACAO-WINDOWS11-9013.md`. **NOT EXECUTED HERE** — Windows validation is manual
and pending; record exit codes and return `logs_validacao/` plus the check output.

## 8. Common failures and diagnosis

- **`Pandoc is required to build R Markdown vignettes`** — install pandoc and ensure
  it is on `PATH` (`Sys.which("pandoc")` in R), or install without building vignettes.
- **Test failure mentioning `Optional package 'loo' is required`** — expected only
  when calling LOO/stacking without `loo`; misaligned fits must fail with the LOO
  alignment error first (regression-tested since 9013). If a *test* fails this way,
  you are running an older build.
- **Vignettes missing after pak install** — expected; pak has no `build_vignettes`
  switch. Use the pak-assisted route in 2.4 and verify with `browseVignettes()`.
- **CmdStan/RStan compilation errors** — check the C++ toolchain first
  (`bayes_setup_cmdstan()`, `pkgbuild::check_build_tools()` on Windows); the kit
  records compilation failure as FAIL, it does not hide it.
- **Divergences / pareto_k > 0.7 in brms fits** — inspect `bayes_diagnose(fit)` and
  LOO diagnostics per analysis; one divergence was observed on the original RCBD
  teaching data even with `adapt_delta = 0.99`. Do not report such fits unexamined.
- **Encoding errors running the kit examples** — run with a UTF-8 locale
  (`LC_ALL=C.utf8` on Linux) so accented Portuguese strings parse.

## 9. Results recording template

```text
Package: bayesAgriFlow 1.4.0   Tarball SHA-256: <hash>
Date (UTC):                         Tester:
OS / version:                       R version:
Install route: tarball | remotes (vignettes: yes/no) | pak | pak-assisted
Suggests installed: <list or "none">
Smoke test (section 3): PASS / FAIL  notes:
testthat: FAIL __ WARN __ SKIP __ PASS __
Kit validator: command __________ exit code __  (attach logs_validacao/)
Engines executed: CmdStan __ RStan __ PyMC-BART __ LOO __ terra/sf __
R CMD check: Status: ______  (attach 00check.log)
Manual PDF built: yes / no
Deviations or failures:
```
