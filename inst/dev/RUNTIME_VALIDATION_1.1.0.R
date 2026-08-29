args <- commandArgs(trailingOnly = TRUE)
pkg <- if (length(args)) args[[1]] else "."
message("Validating bayesAgriFlow 1.1.0 at: ", normalizePath(pkg))
stopifnot(file.exists(file.path(pkg, "DESCRIPTION")))
if (!requireNamespace("testthat", quietly = TRUE)) stop("Install testthat first.")
testthat::test_dir(file.path(pkg, "tests", "testthat"), package = "bayesAgriFlow", stop_on_failure = TRUE)
message("Unit/integration tests completed. Continue with vignette rendering and R CMD build/check gates described in LOCAL_VALIDATION_1.1.0.md.")
