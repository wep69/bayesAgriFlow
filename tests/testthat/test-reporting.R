test_that("report generation returns English Markdown", {
  des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
  fit <- bayes_fit(des, draws = 300)
  x <- bayes_report(fit, contrast_factor = "treatment",
                    rope = c(-0.2, 0.2), meaningful = 0.4)
  expect_true(any(grepl("Posterior summary", x, fixed = TRUE)))
  expect_false(any(grepl("TODO", x, fixed = TRUE)))
})

test_that("report audit contains core items", {
  des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
  fit <- bayes_fit(des, draws = 300)
  z <- bayes_report_check(fit)
  expect_true(all(c("item", "status") %in% names(z)))
  expect_true(nrow(z) >= 8)
})
