test_that("Python status inspection restores environment configuration", {
  skip_if_not_installed("reticulate")
  python <- Sys.which("python3")
  if (!nzchar(python)) skip("No local Python interpreter")
  inspect <- function() {
    keys <- c("RETICULATE_AUTOCONFIGURE", "RETICULATE_USE_MANAGED_VENV",
              "RETICULATE_PYTHON")
    old <- Sys.getenv(keys, unset = NA_character_)
    on.exit({
      missing <- is.na(old)
      if (any(missing)) Sys.unsetenv(keys[missing])
      if (any(!missing)) do.call(Sys.setenv, as.list(old[!missing]))
    })
    Sys.setenv(RETICULATE_AUTOCONFIGURE = "TRUE",
               RETICULATE_USE_MANAGED_VENV = "yes", RETICULATE_PYTHON = python)
    info <- bayes_pymc_info()
    expect_true(is.list(info))
    expect_identical(Sys.getenv("RETICULATE_AUTOCONFIGURE"), "TRUE")
    expect_identical(Sys.getenv("RETICULATE_USE_MANAGED_VENV"), "yes")
  }
  inspect()
})
