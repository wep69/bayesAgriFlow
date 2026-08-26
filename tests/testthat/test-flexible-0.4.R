test_that("flexible response designs route to their intended backends", {
  dn <- bayes_nonlinear(bayes_teaching_data("nonlinear"), "yield", "nitrogen")
  ds <- bayes_smooth(bayes_teaching_data("smooth"), "biomass", "soil_moisture")
  dg <- bayes_gp(bayes_teaching_data("gp"), "yield", c("nitrogen", "water"))
  db <- bayes_bart(bayes_teaching_data("bart"), "yield", c("nitrogen", "water", "soil_p", "cultivar"))
  expect_equal(bayes_plan(dn)$chosen_engine, "brms")
  expect_equal(bayes_plan(ds)$chosen_engine, "brms")
  expect_equal(bayes_plan(dg)$chosen_engine, "brms")
  expect_equal(bayes_plan(db)$chosen_engine, "pymc")
})

test_that("Bayesian bootstrap is reproducible and probabilistically coherent", {
  d <- bayes_teaching_data("crd")
  a <- bayes_bootstrap(d, "yield", "treatment", draws = 400, seed = 17)
  b <- bayes_bootstrap(d, "yield", "treatment", draws = 400, seed = 17)
  expect_equal(a$draws, b$draws)
  cc <- bayes_bootstrap_contrasts(a, rope = c(-0.2, 0.2), meaningful = 0.5)
  expect_true(all(cc$pd >= 0.5 & cc$pd <= 1))
  expect_true(all(cc$rope_pct >= 0 & cc$rope_pct <= 1))
})

test_that("flexible teaching datasets pass structural audits", {
  expect_equal(bayes_design_audit(bayes_nonlinear(bayes_teaching_data("nonlinear"), "yield", "nitrogen"))$status, "PASS")
  expect_equal(bayes_design_audit(bayes_smooth(bayes_teaching_data("smooth"), "biomass", "soil_moisture"))$status, "PASS")
  expect_equal(bayes_design_audit(bayes_gp(bayes_teaching_data("gp"), "yield", c("nitrogen", "water")))$status, "PASS")
  expect_equal(bayes_design_audit(bayes_bart(bayes_teaching_data("bart"), "yield", c("nitrogen", "water", "soil_p", "cultivar")))$status, "PASS")
})

test_that("PyMC backend is optional and never installed silently", {
  z <- bayes_pymc_info()
  expect_true(is.list(z))
  expect_true(is.logical(z$available))
  expect_error(bayes_compute(backend = "pymc", n_cpus = 4, chains = 2,
                             parallel_chains = 2, threads_per_chain = 2),
               "threads_per_chain")
})

test_that("BART model matrix is deterministic for frozen data", {
  d <- bayes_bart(bayes_teaching_data("bart"), "yield", c("nitrogen", "water", "soil_p", "cultivar"))
  X <- bayesAgriFlow:::.baf_bart_matrix(d)
  expect_equal(nrow(X), nrow(d$data))
  expect_true(ncol(X) >= 5)
  expect_true(all(is.finite(X)))
})

test_that("optional PyMC-BART runtime path returns predictions when installed", {
  skip_if_not_installed("reticulate")
  info <- bayes_pymc_info()
  skip_if(!isTRUE(info$available), "PyMC/PyMC-BART not available")
  d <- bayes_bart(bayes_teaching_data("bart")[1:60, ], "yield", c("nitrogen", "water", "soil_p"), trees = 20)
  fit <- bayes_fit(d, engine = "pymc",
                   compute = bayes_compute(backend = "pymc", n_cpus = 2,
                                           chains = 2, parallel_chains = 2,
                                           iter_warmup = 50, iter_sampling = 50))
  p <- bayes_predict(fit, d$data[1:4, ], type = "mean", ndraws = 20)
  expect_equal(ncol(p$draws), 4)
})
