test_that("central composite and Box-Behnken generators have expected geometry", {
  ccd <- bayes_ccd(c("x1", "x2"), center_points = 5)
  expect_s3_class(ccd, "bayes_rsm_design")
  expect_equal(nrow(ccd$runs), 13L)
  expect_equal(sum(ccd$runs$coded_point_type == "center"), 5L)
  expect_equal(ccd$alpha, sqrt(2), tolerance = 1e-10)
  expect_true(all(c("coded_x1", "coded_x2") %in% ccd$factors))

  fcc <- bayes_ccd(2, type = "face_centered", center_points = 3)
  expect_lte(max(abs(fcc$runs[c("coded_x1", "coded_x2")])), 1)

  bbd <- bayes_box_behnken(3, center_points = 3)
  expect_equal(nrow(bbd$runs), 15L)
  expect_true(all(vapply(bbd$runs[bbd$factors], function(x) all(x %in% c(-1, 0, 1)), logical(1))))
})

test_that("RSM design audit and information criteria are estimable", {
  ccd <- bayes_ccd(c("x1", "x2"), center_points = 5)
  a <- bayes_rsm_audit(ccd)
  expect_s3_class(a, "bayes_rsm_audit")
  expect_true(a$estimable)
  expect_equal(a$rank, 6L)
  expect_true(is.finite(a$information$trace))
  expect_true(a$information$D > 0)
  expect_true(a$information$I > 0)
  expect_true(a$information$G >= a$information$I)
  expect_true(is.finite(a$information$covariance_determinant))
})

test_that("relative efficiency is one against itself", {
  ccd <- bayes_ccd(c("x1", "x2"), center_points = 5)
  z1 <- bayes_design_efficiency(ccd, ccd, style = "standard")
  z2 <- bayes_design_efficiency(ccd, ccd, style = "briones2002")
  expect_equal(z1$relative_A, 1, tolerance = 1e-10)
  expect_equal(z1$relative_D, 1, tolerance = 1e-10)
  expect_equal(z1$relative_I, 1, tolerance = 1e-10)
  expect_equal(z2$relative_D, 1, tolerance = 1e-10)
})

test_that("optimal-design exchange search returns full-rank designs", {
  d <- bayes_optimal_design(c("x1", "x2"), 9, criterion = "D", iterations = 3, seed = 12)
  a <- bayes_rsm_audit(d)
  expect_equal(nrow(d$runs), 9L)
  expect_true(a$estimable)

  ai <- bayes_optimal_design(c("x1", "x2"), 9, criterion = "A", iterations = 2, seed = 15)
  expect_true(bayes_rsm_audit(ai)$estimable)
})

test_that("pseudoquadratic specification uses identifiable transformed columns", {
  d <- bayes_teaching_data("pseudoquadratic")
  des <- bayes_pseudoquadratic(d, "yield", c("N_code", "P_code"), powers = 0.5)
  expect_s3_class(des, "bayes_design")
  expect_identical(des$type, "rsm_pseudo")
  expect_true(all(c("rsmP_N_code", "rsmP_P_code", "rsmP2_N_code", "rsmP2_P_code", "rsmPI_N_code_P_code") %in% names(des$data)))
  mm <- model.matrix(bayesAgriFlow:::.baf_design_formula(des), des$data)
  expect_equal(qr(mm)$rank, ncol(mm))
})

test_that("native RSM posterior supports canonical analysis and bounded optimization", {
  d <- bayes_teaching_data("ccd")
  des <- bayes_rsm(d, "yield", c("coded_N", "coded_P"))
  expect_identical(bayes_plan(des, engine = "native")$chosen_engine, "native")
  f <- bayes_fit(des, engine = "native", draws = 120, seed = 41)
  can <- bayes_rsm_canonical(f, max_draws = 80)
  expect_s3_class(can, "bayes_rsm_canonical")
  expect_equal(nrow(can$summary), 2L)
  expect_equal(sum(can$classification), 1, tolerance = 1e-10)

  op <- bayes_rsm_optimum(f, list(coded_N = c(-1.5, 1.5), coded_P = c(-1.5, 1.5)), max_draws = 50)
  expect_s3_class(op, "bayes_rsm_optimum")
  expect_true(op$boundary_probability >= 0 && op$boundary_probability <= 1)
})

test_that("RSM prediction builds hidden basis columns for new data", {
  d <- bayes_teaching_data("ccd")
  f <- bayes_fit(bayes_rsm(d, "yield", c("coded_N", "coded_P")), engine = "native", draws = 80, seed = 99)
  pr <- bayes_predict(f, data.frame(coded_N = c(-1, 0, 1), coded_P = c(0, 0, 0)))
  expect_equal(nrow(pr$summary), 3L)
  expect_equal(ncol(pr$draws), 3L)
})

test_that("Bayesian design information, assurance, and augmentation return coherent objects", {
  ccd <- bayes_ccd(c("x1", "x2"))
  bi <- bayes_design_information(ccd, prior_sd = 2, sigma = 1)
  expect_true(bi$bayesian_A > 0)
  expect_true(bi$bayesian_D > 0)
  expect_true(bi$bayesian_I > 0)

  asr <- bayes_rsm_assurance(ccd, n_sim = 5, posterior_draws = 30, target = "interior_optimum", seed = 3)
  expect_true(asr$assurance >= 0 && asr$assurance <= 1)

  aug <- bayes_rsm_augment(ccd, n_add = 2, criterion = "I")
  expect_equal(nrow(aug$runs), nrow(ccd$runs) + 2L)
  expect_equal(sum(aug$runs$augmentation_status == "added"), 2L)
})

test_that("design ranking and cost-efficiency preserve multiple criteria", {
  designs <- list(CCD = bayes_ccd(c("x1", "x2")), F3 = expand.grid(x1 = c(-1, 0, 1), x2 = c(-1, 0, 1)))
  rk <- bayes_design_rank(designs)
  expect_true(all(c("rank_A", "rank_D", "rank_I", "rank_G") %in% names(rk)))
  ce <- bayes_design_cost_efficiency(designs$CCD, criterion = "I", cost_per_run = 100, fixed_cost = 500)
  expect_true(ce$total_cost > 0)
  expect_true(ce$information_per_cost > 0)
})

test_that("region sensitivity and the published benchmark assets are available", {
  ccd <- bayes_ccd(c("x1", "x2"))
  rs <- bayes_design_region_sensitivity(ccd, list(
    full = list(coded_x1 = c(-1, 1), coded_x2 = c(-1, 1)),
    inner = list(coded_x1 = c(-0.5, 0.5), coded_x2 = c(-0.5, 0.5))
  ))
  expect_equal(nrow(rs), 2L)

  p <- system.file("extdata", "briones_martinez_2002_efficiency.csv", package = "bayesAgriFlow")
  if (!nzchar(p)) p <- file.path("inst", "extdata", "briones_martinez_2002_efficiency.csv")
  b <- read.csv(p)
  expect_equal(nrow(b), 51L)
  expect_equal(max(b$relative_integrated_variance_efficiency[b$factors == 2]), 1.2968, tolerance = 1e-8)
  expect_equal(max(b$relative_integrated_variance_efficiency[b$factors == 3]), 1.17365, tolerance = 1e-8)
})

test_that("rsmFlow bridge remains optional", {
  x <- expand.grid(x1 = c(-1, 0, 1), x2 = c(-1, 0, 1))
  z <- bayes_compare_rsmflow(x)
  expect_true(is.list(z$bayesAgriFlow))
  expect_true(is.logical(z$rsmFlow_available))
})
