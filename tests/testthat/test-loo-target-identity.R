test_that("LOO pairs observations and permits distinct predictors", {
  a <- list(design = list(
    response = "yield",
    data = data.frame(plot = 1:4, yield = c(2, 2, 3, 3), nitrogen = 1:4)
  ))
  b <- a
  b$design$data$nitrogen <- NULL
  b$design$data$rain <- c(4, 2, 5, 3)
  expect_true(bayesAgriFlow:::.baf_same_target(list(a, b)))

  reordered <- a
  reordered$design$data <- reordered$design$data[c(2, 1, 4, 3), ]
  row.names(reordered$design$data) <- NULL
  # Responses are unchanged by this permutation, but plot IDs reveal it.
  expect_error(bayesAgriFlow:::.baf_same_target(list(a, reordered)), "LOO")
  different <- a
  different$design$data$yield[1] <- 8
  expect_error(bayesAgriFlow:::.baf_same_target(list(a, different)), "LOO")
  different <- a
  different$design$data$nitrogen[1] <- 99
  expect_error(bayesAgriFlow:::.baf_same_target(list(a, different)), "LOO")
  different <- a
  different$design$response <- "nitrogen"
  expect_error(bayesAgriFlow:::.baf_same_target(list(a, different)), "LOO")
})

test_that("LOO rejects differing trial and exposure definitions", {
  a <- list(design = list(response = "y", data = data.frame(y = 1:3),
                          roles = list(trials = "n", exposure = NULL)))
  b <- a
  b$design$roles$trials <- "other_n"
  expect_error(bayesAgriFlow:::.baf_same_target(list(a, b)), "trials")
  b <- a
  b$design$roles$exposure <- "area"
  expect_error(bayesAgriFlow:::.baf_same_target(list(a, b)), "exposure")
})

test_that("model weighting rejects misaligned data before requiring a backend", {
  a <- structure(list(engine = "brms", design = list(
    response = "y", data = data.frame(y = 1:3, plot = 1:3)
  )), class = "bayes_fit")
  b <- a
  b$design$data <- b$design$data[3:1, ]
  expect_error(bayes_model_weights(list(a, b)), "LOO")
  expect_error(bayes_compare_models(a, b), "LOO")
})

test_that("aligned fits without loo fail on the optional package, not alignment", {
  skip_if(requireNamespace("loo", quietly = TRUE), "loo is installed")
  a <- structure(list(engine = "brms", design = list(
    response = "y", data = data.frame(y = 1:3, plot = 1:3)
  )), class = "bayes_fit")
  expect_error(bayes_model_weights(list(a, a)), "Optional package 'loo'")
})
