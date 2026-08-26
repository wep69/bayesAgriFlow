test_that("quantitative design wrappers create expected types", {
  d <- bayes_teaching_data("dose")
  expect_equal(bayes_regression(d, "yield", "nitrogen")$type, "regression")
  expect_equal(bayes_polynomial(d, "yield", "nitrogen", 2)$type, "polynomial")
})

test_that("ANCOVA stores covariate role", {
  d <- bayes_teaching_data("ancova")
  x <- bayes_ancova(d, "yield", "treatment", "initial_p")
  expect_equal(x$roles$covariate, "initial_p")
})

test_that("optimum stays inside requested domain", {
  d <- bayes_teaching_data("dose")
  f <- bayes_fit(bayes_polynomial(d, "yield", "nitrogen", 2), draws = 300)
  o <- bayes_optimum(f, c(0, 200), grid = 101)
  expect_true(all(o$optimum_draws >= 0 & o$optimum_draws <= 200))
})
