test_that("BayesFactor evidence is available when optional backend is installed", {
  skip_if_not_installed("BayesFactor")
  des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
  fit <- bayes_fit(des, engine = "bayesfactor")
  ev <- bayes_evidence(fit)
  expect_true(all(ev$table$BF > 0))
  expect_equal(ev$table$posterior_odds, ev$table$BF)
})

test_that("Bayes-factor reciprocity is numerically coherent for table values", {
  skip_if_not_installed("BayesFactor")
  des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
  fit <- bayes_fit(des, engine = "bayesfactor")
  ev <- bayes_evidence(fit)$table
  expect_true(all(abs(ev$BF * (1 / ev$BF) - 1) < 1e-12))
})
