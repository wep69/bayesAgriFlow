# Uso: Rscript --vanilla validar.R [--brms] [--rstan] [--pymc]
# Executa apenas o que foi solicitado. Não instala pacotes.
args <- commandArgs(trailingOnly = TRUE)
if (any(!args %in% c("--brms", "--rstan", "--pymc"))) stop("Opções aceitas: --brms --rstan --pymc")
Sys.setenv(RETICULATE_AUTOCONFIGURE = "FALSE", RETICULATE_USE_MANAGED_VENV = "no")
if (!requireNamespace("bayesAgriFlow", quietly = TRUE)) {
  stop("Instale previamente o candidato bayesAgriFlow na biblioteca R ativa.")
}
library(bayesAgriFlow)
dir.create("logs_validacao", showWarnings = FALSE)
logfile <- file.path("logs_validacao", "validacao.txt")
writeLines(character(), logfile)
logline <- function(...) {
  txt <- paste0(...)
  cat(txt, "\n")
  cat(txt, "\n", file = logfile, append = TRUE)
}
states <- character()
requested_skips <- character()
check <- function(name, code, enabled = TRUE, packages = character()) {
  if (!enabled) {
    states[name] <<- "SKIP"
    logline("SKIP ", name, " | não solicitado")
    return(invisible(NULL))
  }
  missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
  if (length(missing)) {
    states[name] <<- "SKIP"
    requested_skips <<- c(requested_skips, name)
    logline("SKIP ", name, " | dependências ausentes: ", paste(missing, collapse = ", "))
    return(invisible(NULL))
  }
  tryCatch({
    force(code)
    states[name] <<- "PASS"
    logline("PASS ", name)
  }, error = function(e) {
    states[name] <<- "FAIL"
    logline("FAIL ", name, " | ", conditionMessage(e))
  })
}
logline("Data UTC ", format(Sys.time(), tz = "UTC", usetz = TRUE))
logline("R ", getRversion(), " | bayesAgriFlow ", packageVersion("bayesAgriFlow"),
        " | ", R.version$platform)
capture.output(sessionInfo(), file = file.path("logs_validacao", "sessionInfo.txt"))
d <- bayes_teaching_data("rcbd")
des <- bayes_rcbd(d, "yield", "cultivar", "block")
check("nativo e prior fixo", {
  f <- bayes_fit(des, engine = "native", draws = 1000, seed = 42,
                 prior = bayes_prior(native_center = 0, native_reference_sd = 2))
  stopifnot(bayes_diagnose(f)$status == "PASS",
            all(is.finite(f$backend_fit$coefficient_draws)),
            nrow(f$backend_fit$coefficient_draws) == 1000)
})
check("SBC nativo", {
  s <- bayes_sbc_native(des, bayes_prior(native_center = 0, native_reference_sd = 2),
                        reps = 30, draws = 199, seed = 42)
  stopifnot(is.list(s))
  saveRDS(s, file.path("logs_validacao", "sbc.rds"))
})
check("GP condicional", {
  tr <- data.frame(x = c(0,1,2), y = c(0,1,0), z = c(1,2,1))
  te <- data.frame(x = c(1,3), y = c(0,0))
  g <- bayes_gp_draws(tr, te, "z", c("x","y"),
                      grid = data.frame(ell = c(1,2), amplitude = c(1,1)),
                      draws = 10000, seed = 42)
  stopifnot(all(dim(g$draws) == c(10000,2)), all(is.finite(g$draws)),
            abs(sum(g$grid$weight) - 1) < 1e-10)
})
check("LOO PSIS independente", {
  set.seed(42)
  ll <- matrix(rnorm(2000, -2, .1), nrow = 200)
  l <- loo::loo(ll)
  stopifnot(all(is.finite(l$estimates)), length(loo::pareto_k_values(l)) == 10)
}, packages = "loo")
validate_brms <- function(backend, enabled) {
  label <- if (backend == "cmdstanr") "CmdStan" else "RStan"
  packages <- c("brms", backend, "posterior")
  fits <- new.env(parent = emptyenv())
  check(paste("brms", label), {
    if (backend == "cmdstanr") stopifnot(nzchar(cmdstanr::cmdstan_path()))
    # Synthetic balanced blocks with a distinct between-block signal.
    set.seed(60211)
    dh <- expand.grid(cultivar = factor(paste0("C", 1:4)),
                      block = factor(paste0("B", 1:12)))
    block_effect <- stats::rnorm(12, 0, 1.5)
    dh$yield <- 5 + c(-.5, 0, .4, .7)[as.integer(dh$cultivar)] +
      block_effect[as.integer(dh$block)] + stats::rnorm(nrow(dh), 0, .6)
    hierarchical <- bayes_rcbd(dh, "yield", "cultivar", "block")
    # A compilação efetiva verifica também a disponibilidade do compilador.
    comp <- bayes_compute(backend = backend, n_cpus = 2, chains = 4,
                          parallel_chains = 2, iter_warmup = 1000,
                          iter_sampling = 1000, seed = 42, adapt_delta = .99, max_treedepth = 15)
    fits$linear <- bayes_fit(hierarchical, engine = "brms", compute = comp)
    fits$alt <- bayes_fit(bayes_crd(dh, "yield", "cultivar"), engine = "brms", compute = comp)
    for (nm in c("linear", "alt")) {
      diag <- bayes_diagnose(fits[[nm]])
      saveRDS(diag, file.path("logs_validacao", paste0("diagnostico_", backend, "_", nm, ".rds")))
      if (diag$status != "PASS") stop("Diagnóstico ", nm, " = ", diag$status)
    }
  }, enabled = enabled, packages = packages)
  check(paste("brms LOO e stacking", label), {
    if (is.null(fits$linear) || is.null(fits$alt)) stop("Ajustes brms indisponíveis.")
    l <- bayes_loo(fits$linear)
    stopifnot(all(is.finite(l$estimates)))
    w <- bayes_model_weights(list(linear = fits$linear, alt = fits$alt))
    stopifnot(all(is.finite(w$weights)), abs(sum(w$weights) - 1) < 1e-8)
    saveRDS(w$weights, file.path("logs_validacao", paste0("stacking_", backend, ".rds")))
  }, enabled = enabled, packages = c(packages, "loo"))
  check(paste("brms GP aproximado", label), {
    set.seed(60212)
    x <- data.frame(dose = seq(0, 1, length.out = 18))
    x$yield <- sin(2 * pi * x$dose) + stats::rnorm(nrow(x), 0, .2)
    design_gp <- bayes_gp(x, "yield", "dose", k = 5)
    comp <- bayes_compute(backend = backend, n_cpus = 2, chains = 4,
                          parallel_chains = 2, iter_warmup = 1000,
                          iter_sampling = 1000, seed = 43, adapt_delta = .99, max_treedepth = 15)
    f <- bayes_fit(design_gp, engine = "brms", compute = comp)
    diag <- bayes_diagnose(f)
    saveRDS(diag, file.path("logs_validacao", paste0("diagnostico_gp_", backend, ".rds")))
    if (diag$status != "PASS") stop("Diagnóstico GP = ", diag$status)
    pred <- bayes_predict(f, newdata = x)
    stopifnot(all(is.finite(pred$draws)))
  }, enabled = enabled, packages = packages)
}
validate_brms("cmdstanr", "--brms" %in% args)
validate_brms("rstan", "--rstan" %in% args)
check("PyMC BART", {
  info <- bayes_pymc_info()
  if (!isTRUE(info$pymc) || !isTRUE(info$pymc_bart))
    stop("Ambiente Python deve conter pymc e pymc-bart.")
  x <- bayes_teaching_data("dose")
  des_b <- bayes_bart(x, "yield", "nitrogen", trees = 20)
  comp <- bayes_compute(backend = "pymc", n_cpus = 2, chains = 2,
                        parallel_chains = 2, iter_warmup = 500,
                        iter_sampling = 500, seed = 42)
  f <- bayes_fit(des_b, engine = "pymc", compute = comp)
  diag <- bayes_diagnose(f)
  saveRDS(diag, file.path("logs_validacao", "diagnostico_pymc.rds"))
  if (diag$status != "PASS") stop("Diagnóstico PyMC = ", diag$status)
  l <- bayes_loo(f)
  stopifnot(is.data.frame(l), nrow(l) > 0)
}, enabled = "--pymc" %in% args, packages = "reticulate")
logline("Resumo: ", paste(paste(names(table(states)), as.integer(table(states))), collapse = " | "))
# SKIP de uma verificação solicitada também produz código 2.
quit(status = if (any(states == "FAIL")) 1L else if (length(requested_skips)) 2L else 0L)
