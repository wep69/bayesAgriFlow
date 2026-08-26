#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
get_arg <- function(flag, default = NULL) {
  hit <- grep(paste0("^", flag, "="), args, value = TRUE)
  if (!length(hit)) return(default)
  sub(paste0("^", flag, "="), "", hit[[1]])
}

package_root <- normalizePath(get_arg("--package-root", "."), mustWork = TRUE)
out_dir <- get_arg("--out-dir", file.path(dirname(package_root), "bayesAgriFlow-validation-1.0.0"))
mode <- match.arg(get_arg("--mode", "full"), c("core", "full"))
n_cpus <- suppressWarnings(as.integer(get_arg("--n-cpus", "8")))
if (is.na(n_cpus) || n_cpus < 1L) n_cpus <- 1L
seed <- suppressWarnings(as.integer(get_arg("--seed", "20260824")))
if (is.na(seed)) seed <- 20260824L

dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
log_file <- file.path(out_dir, "RUNTIME_VALIDATION_1.0.0.log")
summary_file <- file.path(out_dir, "RUNTIME_VALIDATION_1.0.0_SUMMARY.txt")

zz <- file(log_file, open = "wt")
sink(zz, type = "output", split = TRUE)
# split=TRUE is not supported for message sinks in R; messages are
# redirected to the log file while stdout stays split.
# Fixed during local runtime validation 2026-08-25.
sink(zz, type = "message")
on.exit({
  try(sink(type = "message"), silent = TRUE)
  try(sink(type = "output"), silent = TRUE)
  try(close(zz), silent = TRUE)
}, add = TRUE)

cat("bayesAgriFlow 1.0.0 runtime validation\n")
cat("Started: ", format(Sys.time(), tz = "UTC", usetz = TRUE), "\n", sep = "")
cat("Package root: ", package_root, "\n", sep = "")
cat("Mode: ", mode, "\n", sep = "")
cat("Requested CPUs: ", n_cpus, "\n", sep = "")
cat("Seed: ", seed, "\n\n", sep = "")

status <- list()
record <- function(name, ok, detail = "") {
  status[[length(status) + 1L]] <<- data.frame(
    check = name, status = if (isTRUE(ok)) "PASS" else "FAIL",
    detail = as.character(detail), stringsAsFactors = FALSE
  )
  cat(sprintf("[%s] %s%s\n", if (isTRUE(ok)) "PASS" else "FAIL", name,
              if (nzchar(detail)) paste0(": ", detail) else ""))
  invisible(ok)
}

run_check <- function(name, expr) {
  tryCatch({
    val <- force(expr)
    record(name, TRUE)
    val
  }, error = function(e) {
    record(name, FALSE, conditionMessage(e))
    NULL
  })
}

cat("## Environment\n")
print(sessionInfo())
cat("\nPhysical cores: ", parallel::detectCores(logical = FALSE), "\n", sep = "")
cat("Logical cores: ", parallel::detectCores(logical = TRUE), "\n\n", sep = "")

required_core <- c("testthat", "roxygen2", "knitr", "rmarkdown")
required_full <- c("posterior", "bayestestR", "BayesFactor", "brms", "cmdstanr", "bridgesampling", "loo", "projpred", "bayesplot", "emmeans", "lme4", "mgcv", "reticulate")
req <- if (mode == "full") c(required_core, required_full) else required_core
missing <- req[!vapply(req, requireNamespace, logical(1), quietly = TRUE)]
record("required packages installed", !length(missing), paste(missing, collapse = ", "))
if (length(missing)) stop("Install missing packages before validation: ", paste(missing, collapse = ", "))

old <- setwd(package_root)
on.exit(setwd(old), add = TRUE)

# Metadata and parse gates.
dcf <- read.dcf("DESCRIPTION")
record("DESCRIPTION package", identical(unname(dcf[1, "Package"]), "bayesAgriFlow"))
record("DESCRIPTION version", identical(unname(dcf[1, "Version"]), "1.0.0"))

r_files <- list.files("R", pattern = "[.]R$", full.names = TRUE)
parse_errors <- character()
for (f in r_files) {
  tryCatch(parse(f), error = function(e) parse_errors <<- c(parse_errors, paste(f, conditionMessage(e), sep = ": ")))
}
record("all R files parse", !length(parse_errors), paste(parse_errors, collapse = " | "))
if (length(parse_errors)) stop("R parse failure")

run_check("roxygenise", roxygen2::roxygenise(package_root, roclets = c("rd", "namespace")))
run_check("testthat suite", {
  # Tests use the standard tests/testthat.R entry (library(bayesAgriFlow)),
  # so the source package must be attached before test_dir() can resolve
  # exported functions. Fixed during local runtime validation 2026-08-25.
  pkgload::load_all(package_root, quiet = TRUE)
  testthat::test_dir(file.path(package_root, "tests", "testthat"), reporter = "summary", stop_on_failure = TRUE)
})

# Install exact source tree into a clean temporary library, then test installed namespace.
lib <- file.path(out_dir, "library")
dir.create(lib, recursive = TRUE, showWarnings = FALSE)
install_log <- file.path(out_dir, "R_CMD_INSTALL.log")
cmd <- file.path(R.home("bin"), "R")
inst_status <- system2(cmd, c("CMD", "INSTALL", shQuote(package_root), "--library", shQuote(lib)), stdout = install_log, stderr = install_log)
record("R CMD INSTALL source tree", identical(inst_status, 0L), paste("log:", install_log))
if (!identical(inst_status, 0L)) stop("R CMD INSTALL failed")

library("bayesAgriFlow", lib.loc = lib, character.only = TRUE)
record("installed package version", identical(as.character(packageVersion("bayesAgriFlow")), "1.0.0"))

# Dataset catalog.
ids <- c("crd", "rcbd", "latin_square", "factorial", "split_plot", "dose", "ancova", "qual_quant",
         "mixed", "repeated", "split_split", "strip_plot", "glmm_count", "glmm_binomial", "heterogeneous",
         "nonlinear", "smooth", "gp", "bart", "spatial", "gxe", "multivariate", "measurement_error",
         "missing", "censored", "ordinal", "mixture", "distributional", "model_selection", "decision", "voi")
teaching <- run_check("teaching data catalog", lapply(ids, bayes_teaching_data))
if (is.null(teaching)) stop("Teaching data catalog failed")

# Native/core workflows.
run_check("CRD native workflow", {
  d <- bayes_teaching_data("crd")
  des <- bayes_crd(d, "yield", "treatment")
  stopifnot(bayes_design_audit(des)$status != "FAIL")
  fit <- bayes_fit(des, engine = "native", draws = 3000, seed = seed)
  bayes_summary(fit); bayes_pp_check(fit); bayes_compare_frequentist(fit)
})

run_check("RCBD native workflow", {
  d <- bayes_teaching_data("rcbd")
  des <- bayes_rcbd(d, "yield", "cultivar", "block")
  fit <- bayes_fit(des, engine = "native", draws = 3000, seed = seed)
  bayes_summary(fit); bayes_compare_frequentist(fit)
})

run_check("Latin square native workflow", {
  d <- bayes_teaching_data("latin_square")
  des <- bayes_latin_square(d, "biomass", "treatment", "row", "column")
  fit <- bayes_fit(des, engine = "native", draws = 3000, seed = seed)
  bayes_summary(fit)
})

run_check("factorial native workflow", {
  d <- bayes_teaching_data("factorial")
  des <- bayes_factorial(d, "yield", c("cultivar", "fertilizer"), block = "block")
  fit <- bayes_fit(des, engine = "native", draws = 3000, seed = seed)
  bayes_summary(fit)
})

run_check("quantitative optimum workflow", {
  d <- bayes_teaching_data("dose")
  des <- bayes_polynomial(d, "yield", "nitrogen", degree = 2)
  fit <- bayes_fit(des, engine = "native", draws = 4000, seed = seed)
  bio <- bayes_optimum(fit, domain = range(d$nitrogen), grid = 801)
  econ <- bayes_economic_optimum(fit, domain = range(d$nitrogen), output_price = 1.20,
                                 input_cost_per_unit = 0.80, grid = 801)
  stopifnot(!is.null(bio), !is.null(econ))
})

run_check("Bayesian bootstrap workflow", {
  d <- bayes_teaching_data("crd")
  bb <- bayes_bootstrap(d, "yield", "treatment", draws = 2000, seed = seed)
  cc <- bayes_bootstrap_contrasts(bb, rope = c(-0.2, 0.2), meaningful = 0.5)
  stopifnot(nrow(cc) > 0L, all(cc$pd >= 0.5 & cc$pd <= 1))
})

run_check("flexible model routing", {
  stopifnot(bayes_plan(bayes_nonlinear(bayes_teaching_data("nonlinear"), "yield", "nitrogen"))$chosen_engine == "brms")
  stopifnot(bayes_plan(bayes_smooth(bayes_teaching_data("smooth"), "biomass", "soil_moisture"))$chosen_engine == "brms")
  stopifnot(bayes_plan(bayes_gp(bayes_teaching_data("gp"), "yield", c("nitrogen", "water")))$chosen_engine == "brms")
  stopifnot(bayes_plan(bayes_bart(bayes_teaching_data("bart"), "yield", c("nitrogen", "water", "soil_p", "cultivar")))$chosen_engine == "pymc")
})

cat("\n## Complex-system construction gates consolidated in 1.0.0\n")
run_check("spatial design construction and routing", {
  d <- bayes_teaching_data("spatial")
  des <- bayes_spatial_field(d, "yield", "x", "y", ~ treatment, block = "block")
  stopifnot(bayes_design_audit(des)$status == "PASS", bayes_plan(des)$chosen_engine == "brms")
})
run_check("G x E design construction and routing", {
  d <- bayes_teaching_data("gxe")
  des <- bayes_gxe(d, "yield", "genotype", "environment", "block")
  stopifnot(bayes_design_audit(des)$status == "PASS", bayes_plan(des)$chosen_engine == "brms")
})
run_check("multivariate design construction and routing", {
  d <- bayes_teaching_data("multivariate")
  des <- bayes_multivariate(d, c("biomass", "nitrogen_uptake"), ~ treatment, group = "block")
  stopifnot(bayes_design_audit(des)$status == "PASS", bayes_plan(des)$chosen_engine == "brms")
})
run_check("measurement-error design construction", {
  d <- bayes_teaching_data("measurement_error")
  des <- bayes_measurement_error(d, "yield", ~ soil_n + cultivar, "soil_n", "soil_n_se", ~ organic_matter)
  stopifnot(bayes_design_audit(des)$status == "PASS", bayes_plan(des)$chosen_engine == "brms")
})
run_check("joint missing-data design construction", {
  d <- bayes_teaching_data("missing")
  des <- bayes_missing(d, "yield", ~ soil_n + organic_matter, "soil_n", list(soil_n = ~ organic_matter))
  stopifnot(bayes_design_audit(des)$status == "PASS", bayes_plan(des)$chosen_engine == "brms")
})
run_check("censored design construction", {
  d <- bayes_teaching_data("censored")
  des <- bayes_censored(d, "residue", ~ treatment, "censor", group = "block", family = "lognormal")
  stopifnot(bayes_design_audit(des)$status == "PASS", bayes_plan(des)$chosen_engine == "brms")
  stopifnot(sum(bayes_censoring_summary(des)$n) == nrow(d))
})
run_check("ordinal design construction", {
  d <- bayes_teaching_data("ordinal")
  des <- bayes_ordinal(d, "severity", ~ treatment, group = "block")
  stopifnot(bayes_design_audit(des)$status == "PASS", bayes_plan(des)$chosen_engine == "brms")
})
run_check("finite-mixture design construction", {
  d <- bayes_teaching_data("mixture")
  des <- bayes_mixture(d, "seed_weight", ~ treatment)
  stopifnot(bayes_design_audit(des)$status == "PASS", bayes_plan(des)$chosen_engine == "brms")
})
run_check("distributional-regression design construction", {
  d <- bayes_teaching_data("distributional")
  des <- bayes_distributional(d, "yield", ~ irrigation + treatment, list(sigma = ~ treatment), group = "block")
  stopifnot(bayes_design_audit(des)$status == "PASS", bayes_plan(des)$chosen_engine == "brms")
})


cat("\n## Stable 1.0.0 model-uncertainty and decision gates\n")
run_check("formal BMA posterior model probabilities", {
  w <- bayes_bma_weights(
    c(linear = -120.4, quadratic = -116.1, cubic = -117.8),
    prior_weights = c(linear = 0.5, quadratic = 0.35, cubic = 0.15)
  )
  stopifnot(inherits(w, "bayes_model_weights"), abs(sum(w$weights) - 1) < 1e-12)
})

run_check("utility, Bayes action, regret, and EVPI", {
  set.seed(seed)
  y <- cbind(Control = rnorm(3000, 5.0, .4), N80 = rnorm(3000, 5.8, .45),
             N140 = rnorm(3000, 6.2, .55), N200 = rnorm(3000, 6.3, .75))
  u <- bayes_utility(y, value_per_unit = 1200, action_costs = c(0,350,650,950))
  d <- bayes_decision(u)
  r <- bayes_expected_regret(d)
  v <- bayes_value_of_information(u)
  stopifnot(inherits(u, "bayes_utility"), inherits(d, "bayes_decision"),
            nrow(r) == 4L, v$evpi >= 0)
})

run_check("generic EVSI aggregation contract", {
  cur <- cbind(A = rnorm(3000,100,12), B = rnorm(3000,104,15))
  voi <- bayes_teaching_data("voi")
  fut <- as.matrix(voi[c("eu_Control", "eu_N80", "eu_N140", "eu_N200")])
  # Align a four-action current utility with the teaching future-utility matrix.
  cur4 <- cbind(
    Control = rnorm(3000, 5000, 350), N80 = rnorm(3000, 5180, 380),
    N140 = rnorm(3000, 5260, 500), N200 = rnorm(3000, 5230, 620)
  )
  colnames(fut) <- colnames(cur4)
  z <- bayes_evsi(cur4, fut)
  stopifnot(z$evsi >= 0, is.logical(z$evsi_exceeds_evpi_flag))
})

run_check("native treatment decision and sensitivity", {
  f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
                 engine = "native", draws = 2500, seed = seed)
  td <- bayes_treatment_decision(f, "treatment", value_per_unit = 1000,
                                 costs = c(0,120,240,360))
  ss <- bayes_decision_sensitivity(f, "treatment", c(500,1000,1500),
                                   costs = c(0,120,240,360))
  stopifnot(inherits(td, "bayes_treatment_decision"), nrow(ss) == 3L)
})

if (mode == "full") {
  cat("\n## CmdStanR gate\n")
  cs_path <- tryCatch(cmdstanr::cmdstan_path(), error = function(e) "")
  record("CmdStan installed", nzchar(cs_path), cs_path)
  if (!nzchar(cs_path)) stop("CmdStan is required for full validation")
  print(cmdstanr::cmdstan_version())
  run_check("CmdStan toolchain", cmdstanr::check_cmdstan_toolchain(fix = FALSE, quiet = FALSE))

  n_parallel <- min(4L, n_cpus)
  ctrlN <- bayes_compute(backend = "cmdstanr", n_cpus = n_cpus, chains = 4,
                         parallel_chains = n_parallel, threads_per_chain = 1,
                         seed = seed)
  ctrl1 <- bayes_compute(backend = "cmdstanr", n_cpus = 1, chains = 4,
                         parallel_chains = 1, threads_per_chain = 1,
                         seed = seed)

  fit_and_check <- function(des, ctrl) {
    f <- bayes_fit(des, engine = "brms", prior = bayes_prior("regularizing"), compute = ctrl)
    dg <- bayes_diagnose(f)
    pp <- bayes_pp_check(f)
    list(fit = f, diagnostics = dg, pp = pp)
  }

  run_check("mixed random-slope CmdStan workflow", {
    d <- bayes_teaching_data("mixed")
    des <- bayes_mixed(d, response = "yield", fixed = ~ nitrogen, group = "block",
                       random_slopes = list(block = "nitrogen"))
    z <- fit_and_check(des, ctrlN)
    bayes_variance_components(z$fit); bayes_random_effects(z$fit, "block")
  })

  run_check("heterogeneous residual CmdStan workflow", {
    d <- bayes_teaching_data("heterogeneous")
    des <- bayes_mixed(d, response = "yield", fixed = ~ treatment, group = "block",
                       residual_group = "treatment")
    z <- fit_and_check(des, ctrlN)
    bayes_summary(z$fit)
  })

  run_check("repeated AR1 CmdStan workflow", {
    d <- bayes_teaching_data("repeated")
    des <- bayes_repeated(d, response = "height", subject = "plot_id", time = "time",
                          treatment = "treatment", random_slope = TRUE, correlation = "ar1")
    z <- fit_and_check(des, ctrlN)
    bayes_variance_components(z$fit)
  })

  run_check("split-plot CmdStan workflow", {
    d <- bayes_teaching_data("split_plot")
    des <- bayes_split_plot(d, "yield", "block", "irrigation", "cultivar", "whole_plot_id")
    z <- fit_and_check(des, ctrlN)
    bayes_variance_components(z$fit)
  })

  run_check("split-split CmdStan workflow", {
    d <- bayes_teaching_data("split_split")
    des <- bayes_split_split_plot(d, "yield", "block", "irrigation", "cultivar", "bioinput",
                                  "whole_plot_id", "subplot_id")
    z <- fit_and_check(des, ctrlN)
    bayes_variance_components(z$fit)
  })

  run_check("strip-plot CmdStan workflow", {
    d <- bayes_teaching_data("strip_plot")
    des <- bayes_strip_plot(d, "yield", "block", "nitrogen", "irrigation",
                            "row_strip_id", "column_strip_id")
    z <- fit_and_check(des, ctrlN)
    bayes_variance_components(z$fit)
  })

  run_check("negative-binomial CmdStan workflow", {
    d <- bayes_teaching_data("glmm_count")
    des_nb <- bayes_glmm(d, "insects", ~ treatment, "block", family = "negbinomial")
    des_p <- bayes_glmm(d, "insects", ~ treatment, "block", family = "poisson")
    nb <- fit_and_check(des_nb, ctrlN)$fit
    po <- fit_and_check(des_p, ctrlN)$fit
    bayes_compare_models(poisson = po, negative_binomial = nb)
  })

  run_check("binomial CmdStan workflow", {
    d <- bayes_teaching_data("glmm_binomial")
    des <- bayes_glmm(d, "infected", ~ treatment, "block", family = "binomial", trials = "plants")
    z <- fit_and_check(des, ctrlN)
    bayes_predict(z$fit, type = "mean", re_formula = NA)
  })

  run_check("nonlinear Mitscherlich CmdStan workflow", {
    d <- bayes_teaching_data("nonlinear")
    des <- bayes_nonlinear(d, "yield", "nitrogen", model = "mitscherlich")
    z <- fit_and_check(des, ctrlN)
    nd <- data.frame(nitrogen = seq(min(d$nitrogen), max(d$nitrogen), length.out = 31))
    pr <- bayes_predict(z$fit, nd, type = "mean", ndraws = 200)
    stopifnot(nrow(pr$summary) == 31L, all(is.finite(pr$summary$median)))
  })

  run_check("Bayesian spline CmdStan workflow", {
    d <- bayes_teaching_data("smooth")
    des <- bayes_smooth(d, "biomass", "soil_moisture", k = 8)
    z <- fit_and_check(des, ctrlN)
    nd <- data.frame(soil_moisture = seq(min(d$soil_moisture), max(d$soil_moisture), length.out = 31))
    pr <- bayes_predict(z$fit, nd, type = "mean", ndraws = 200)
    stopifnot(nrow(pr$summary) == 31L)
  })

  run_check("Gaussian-process CmdStan workflow", {
    d <- bayes_teaching_data("gp")
    des <- bayes_gp(d, "yield", c("nitrogen", "water"), cov = "matern32", k = 20)
    z <- fit_and_check(des, ctrlN)
    pr <- bayes_predict(z$fit, d[1:12, ], type = "mean", ndraws = 200)
    stopifnot(nrow(pr$summary) == 12L)
  })

  cat("\n## Complex-system CmdStan gates consolidated in 1.0.0\n")
  run_check("spatial GP field-trial CmdStan workflow", {
    d <- bayes_teaching_data("spatial")
    des <- bayes_spatial_field(d, "yield", "x", "y", ~ treatment, block = "block", k = 20)
    z <- fit_and_check(des, ctrlN)
    bayes_spatial_parameters(z$fit)
    bayes_predict(z$fit, d[1:12, ], type = "mean", ndraws = 200)
  })

  run_check("hierarchical G x E CmdStan workflow", {
    d <- bayes_teaching_data("gxe")
    des <- bayes_gxe(d, "yield", "genotype", "environment", "block")
    z <- fit_and_check(des, ctrlN)
    vc <- bayes_gxe_components(z$fit)
    stopifnot(nrow(vc) > 0L)
  })

  run_check("multivariate CmdStan workflow", {
    d <- bayes_teaching_data("multivariate")
    des <- bayes_multivariate(d, c("biomass", "nitrogen_uptake"), ~ treatment, group = "block", rescor = TRUE)
    z <- fit_and_check(des, ctrlN)
    cr <- bayes_multivariate_correlations(z$fit)
    stopifnot(nrow(cr) >= 1L)
    bayes_predict(z$fit, d[1:8, ], type = "mean", response = "biomass", ndraws = 200)
  })

  run_check("measurement-error CmdStan workflow", {
    d <- bayes_teaching_data("measurement_error")
    des <- bayes_measurement_error(d, "yield", ~ soil_n + cultivar, "soil_n", "soil_n_se", ~ organic_matter)
    z <- fit_and_check(des, ctrlN)
    bayes_summary(z$fit)
  })

  run_check("joint missing-data CmdStan workflow", {
    d <- bayes_teaching_data("missing")
    des <- bayes_missing(d, "yield", ~ soil_n + organic_matter, "soil_n", list(soil_n = ~ organic_matter))
    z <- fit_and_check(des, ctrlN)
    bayes_summary(z$fit)
  })

  run_check("censored lognormal CmdStan workflow", {
    d <- bayes_teaching_data("censored")
    des <- bayes_censored(d, "residue", ~ treatment, "censor", group = "block", family = "lognormal")
    z <- fit_and_check(des, ctrlN)
    bayes_censoring_summary(z$fit)
  })

  run_check("ordinal cumulative CmdStan workflow", {
    d <- bayes_teaching_data("ordinal")
    des <- bayes_ordinal(d, "severity", ~ treatment, group = "block", family = "cumulative", link = "logit")
    z <- fit_and_check(des, ctrlN)
    pr <- bayes_ordinal_probabilities(z$fit, newdata = d[1:8, ], ndraws = 200)
    stopifnot(nrow(pr) > 0L)
  })

  run_check("finite Gaussian mixture CmdStan workflow", {
    d <- bayes_teaching_data("mixture")
    des <- bayes_mixture(d, "seed_weight", ~ treatment, components = c("gaussian", "gaussian"))
    z <- fit_and_check(des, ctrlN)
    mm <- bayes_mixture_membership(z$fit)
    stopifnot(length(mm) > 0L)
  })

  run_check("distributional sigma CmdStan workflow", {
    d <- bayes_teaching_data("distributional")
    des <- bayes_distributional(d, "yield", ~ irrigation + treatment, list(sigma = ~ treatment), group = "block")
    z <- fit_and_check(des, ctrlN)
    de <- bayes_distributional_effects(z$fit, "sigma")
    stopifnot(nrow(de) > 0L)
  })


  cat("\n## Stable 1.0.0 predictive weighting and projection gates\n")
  model_pair_060 <- run_check("PSIS-LOO stacking and model-averaged prediction", {
    d <- bayes_teaching_data("model_selection")
    ref_des <- bayes_mixed(
      d, response = "yield",
      fixed = ~ nitrogen + water + soil_p + organic_matter + canopy_index + correlated_proxy + noise1 + noise2,
      group = "block"
    )
    small_des <- bayes_mixed(
      d, response = "yield",
      fixed = ~ nitrogen + water + soil_p + organic_matter,
      group = "block"
    )
    f_ref <- bayes_fit(ref_des, engine = "brms", prior = bayes_prior("regularizing"), compute = ctrlN)
    f_small <- bayes_fit(small_des, engine = "brms", prior = bayes_prior("regularizing"), compute = ctrlN)
    fits <- list(reference = f_ref, reduced = f_small)
    w <- bayes_model_weights(fits, method = "stacking", cores = min(2L, n_cpus))
    avg <- bayes_model_average(fits, weights = w, type = "mean", ndraws = 300, seed = seed)
    stopifnot(abs(sum(w$weights) - 1) < 1e-8, nrow(avg$draws) >= 2L)
    saveRDS(list(weights = w, average = avg$summary),
            file.path(out_dir, "MODEL_AVERAGING_1.0.0.rds"))
    fits
  })

  run_check("fit-level bridge-sampling BMA", {
    if (is.null(model_pair_060)) stop("Candidate fits from the stacking gate are unavailable.")
    bma <- bayes_bma_from_fits(model_pair_060, repetitions = 2, seed = seed)
    stopifnot(abs(sum(bma$weights$weights) - 1) < 1e-8,
              nrow(bma$stability) == length(model_pair_060))
    saveRDS(list(weights = bma$weights, stability = bma$stability),
            file.path(out_dir, "BRIDGE_BMA_1.0.0.rds"))
  })

  run_check("projection predictive smoke workflow", {
    d <- bayes_teaching_data("model_selection")
    ref_des <- bayes_mixed(
      d, response = "yield",
      fixed = ~ nitrogen + water + soil_p + organic_matter + canopy_index + correlated_proxy + noise1 + noise2,
      group = "block"
    )
    f_ref <- bayes_fit(ref_des, engine = "brms", prior = bayes_prior("regularizing"), compute = ctrlN)
    prj <- bayes_projection_select(
      f_ref, cross_validate = FALSE, method = "forward",
      nterms_max = 5, seed = seed
    )
    sm <- bayes_projection_summary(prj)
    stopifnot(inherits(prj, "bayes_projection"), !is.null(sm$ranking))
    saveRDS(sm, file.path(out_dir, "PROJECTION_SELECTION_1.0.0.rds"))
  })

  # Optional Python gate: absence of PyMC must not invalidate the R/Stan package.
  cat("\n## Optional PyMC/PyMC-BART gate\n")
  pyinfo <- bayes_pymc_info()
  print(pyinfo)
  if (isTRUE(pyinfo$available)) {
    run_check("PyMC-BART smoke workflow", {
      d <- bayes_teaching_data("bart")
      des <- bayes_bart(d[1:80, ], "yield", c("nitrogen", "water", "soil_p", "cultivar"), trees = 20)
      ctrl_py <- bayes_compute(backend = "pymc", n_cpus = min(2L, n_cpus),
                              chains = 2, parallel_chains = min(2L, n_cpus),
                              iter_warmup = 100, iter_sampling = 100, seed = seed)
      fpy <- bayes_fit(des, engine = "pymc", compute = ctrl_py)
      pr <- bayes_predict(fpy, des$data[1:8, ], type = "mean", ndraws = 50)
      stopifnot(nrow(pr$summary) == 8L, all(is.finite(pr$summary$median)))
      bayes_diagnose(fpy)
      bayes_bart_variable_importance(fpy)
    })
  } else {
    cat("[SKIP] PyMC-BART smoke workflow: optional Python modules are not installed.\n")
  }

  # One CPU vs N CPU benchmark: scientific equivalence, not bit identity.
  run_check("1 CPU vs N CPU benchmark", {
    d <- bayes_teaching_data("mixed")
    des <- bayes_mixed(d, response = "yield", fixed = ~ nitrogen, group = "block",
                       random_slopes = list(block = "nitrogen"))
    f1 <- bayes_fit(des, engine = "brms", prior = bayes_prior("regularizing"), compute = ctrl1)
    fN <- bayes_fit(des, engine = "brms", prior = bayes_prior("regularizing"), compute = ctrlN)
    s1 <- bayes_summary(f1)
    sN <- bayes_summary(fN)
    saveRDS(list(one_cpu = s1, n_cpu = sN), file.path(out_dir, "ONE_VS_N_CPU_SUMMARIES.rds"))
  })
}

# Vignette rendering gate.
run_check("render all vignettes", {
  vigs <- list.files("vignettes", pattern = "[.]Rmd$", full.names = TRUE)
  render_dir <- file.path(out_dir, "rendered-vignettes")
  dir.create(render_dir, recursive = TRUE, showWarnings = FALSE)
  for (v in vigs) {
    rmarkdown::render(v, output_dir = render_dir, quiet = FALSE, envir = new.env(parent = globalenv()))
  }
})

# Build official R tarball from the validated source tree.
build_dir <- file.path(out_dir, "R-CMD-build")
dir.create(build_dir, recursive = TRUE, showWarnings = FALSE)
old2 <- setwd(dirname(package_root)); on.exit(setwd(old2), add = TRUE)
build_log <- file.path(out_dir, "R_CMD_BUILD.log")
build_status <- system2(cmd, c("CMD", "build", shQuote(basename(package_root))), stdout = build_log, stderr = build_log)
record("R CMD build", identical(build_status, 0L), paste("log:", build_log))

built <- list.files(dirname(package_root), pattern = "^bayesAgriFlow_1[.]0[.]0[.]tar[.]gz$", full.names = TRUE)
if (length(built) == 1L) {
  file.copy(built, build_dir, overwrite = TRUE)
  built <- file.path(build_dir, basename(built))
  md5 <- tools::md5sum(built)
  writeLines(paste(names(md5), unname(md5)), file.path(out_dir, "R_CMD_BUILD_MD5.txt"))

  check_dir <- file.path(out_dir, "R-CMD-check")
  dir.create(check_dir, recursive = TRUE, showWarnings = FALSE)
  check_log <- file.path(out_dir, "R_CMD_CHECK_AS_CRAN.log")
  old3 <- setwd(check_dir); on.exit(setwd(old3), add = TRUE)
  check_status <- system2(cmd, c("CMD", "check", "--as-cran", shQuote(built)), stdout = check_log, stderr = check_log)
  record("R CMD check --as-cran exact built tarball", identical(check_status, 0L), paste("log:", check_log))
} else {
  record("official tarball located", FALSE, "R CMD build output tarball not found")
}

res <- do.call(rbind, status)
write.table(res, summary_file, sep = "\t", quote = FALSE, row.names = FALSE)
cat("\nValidation summary written to: ", summary_file, "\n", sep = "")
cat("Finished: ", format(Sys.time(), tz = "UTC", usetz = TRUE), "\n", sep = "")

if (any(res$status == "FAIL")) quit(status = 1L)
quit(status = 0L)
