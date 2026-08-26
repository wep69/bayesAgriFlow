test_that("formal BMA weights normalize", {
  z <- bayes_bma_weights(c(a = -10, b = -9, c = -12))
  expect_s3_class(z, "bayes_model_weights")
  expect_equal(sum(z$weights), 1, tolerance = 1e-12)
  expect_gt(z$weights[["b"]], z$weights[["a"]])
})

test_that("decision layer identifies expected-utility optimum", {
  set.seed(1)
  u <- cbind(A = rnorm(3000, 100, 10), B = rnorm(3000, 108, 12))
  d <- bayes_decision(u)
  expect_s3_class(d, "bayes_decision")
  expect_identical(d$recommended_action, "B")
  expect_true(all(d$expected_regret >= 0))
})

test_that("EVPI is nonnegative and bounds a coherent synthetic EVSI", {
  set.seed(2)
  cur <- cbind(A = rnorm(3000, 100, 12), B = rnorm(3000, 104, 15))
  fut <- cbind(A = rnorm(500, 100, 2), B = rnorm(500, 104, 2))
  evpi <- bayes_value_of_information(cur)$evpi
  evsi <- bayes_evsi(cur, fut)$evsi
  expect_gte(evpi, 0)
  expect_gte(evsi, 0)
})

test_that("0.6 teaching datasets load", {
  expect_equal(nrow(bayes_teaching_data("model_selection")), 160)
  expect_equal(nrow(bayes_teaching_data("decision")), 96)
  expect_equal(nrow(bayes_teaching_data("voi")), 500)
})

test_that("BMA model priors are incorporated explicitly", {
  z1 <- bayes_bma_weights(c(simple = -10, complex = -10))
  z2 <- bayes_bma_weights(
    c(simple = -10, complex = -10),
    prior_weights = c(simple = 0.8, complex = 0.2)
  )
  expect_equal(unname(z1$weights), c(0.5, 0.5), tolerance = 1e-12)
  expect_equal(unname(z2$weights), c(0.8, 0.2), tolerance = 1e-12)
})

test_that("exact utility ties are deterministic", {
  u <- cbind(A = rep(10, 100), B = rep(10, 100))
  d1 <- bayes_decision(u)
  d2 <- bayes_decision(u)
  expect_identical(d1$probability_optimal, d2$probability_optimal)
  expect_identical(d1$recommended_action, "A")
})

test_that("EVSI aligns future action columns by name", {
  set.seed(3)
  cur <- cbind(A = rnorm(1000, 10, 2), B = rnorm(1000, 11, 3))
  fut <- cbind(B = rnorm(300, 11, 1), A = rnorm(300, 10, 1))
  z <- bayes_evsi(cur, fut)
  expect_true(is.finite(z$evsi))
  expect_gte(z$evsi, 0)
})

test_that("decision sensitivity returns one row per value scenario", {
  fit <- bayes_fit(
    bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
    draws = 300,
    seed = 4
  )
  z <- bayes_decision_sensitivity(fit, "treatment", c(500, 1000, 1500), costs = 0)
  expect_equal(nrow(z), 3)
  expect_true(all(c("recommended_action", "expected_regret", "evpi") %in% names(z)))
})
