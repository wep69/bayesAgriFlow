test_that("ROPE and equivalence probabilities are bounded", {
  des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
  fit <- bayes_fit(des, draws = 600, seed = 33)
  r <- bayes_rope(fit, c(-0.2, 0.2), factor = "treatment")
  e <- bayes_equivalence(fit, c(-0.2, 0.2), probability = 0.9,
                         factor = "treatment")
  expect_true(all(r$rope_pct >= 0 & r$rope_pct <= 1))
  expect_true(all(e$equivalent_by_rule %in% c(TRUE, FALSE)))
})

test_that("ROPE sensitivity labels definitions", {
  des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
  fit <- bayes_fit(des, draws = 300, seed = 3)
  z <- bayes_rope_sensitivity(
    fit,
    list(narrow = c(-0.1, 0.1), wide = c(-0.3, 0.3)),
    factor = "treatment"
  )
  expect_true(all(c("narrow", "wide") %in% z$rope_label))
})
