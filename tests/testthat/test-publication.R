test_that("interpretation preserves probabilities and flags missing limits", {
  f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
                 engine = "native", draws = 500)
  z <- bayes_interpret(f, "contrasts", "treatment", c(-0.2, 0.2))
  t <- z$table
  expect_equal(t$p_inside, bayes_contrasts(f, "treatment", c(-0.2, 0.2))$rope_pct)
  expect_equal(t$p_below + t$p_inside + t$p_above, rep(1, nrow(t)))
  expect_equal(bayes_interpret(f, "diagnostics", lang = "en")$table$status, "grey")
  expect_equal(bayes_interpret(f, "diagnostics", pareto_k = c(.9, .1), k_limit = .7)$table$status[2], "amarelo")
  expect_length(bayes_interpret(f, notes = FALSE)$notes, 0L)
  expect_error(bayes_interpret(f, "effects", rope = c(-1, 1)), "parameter")
  expect_equal(nrow(bayes_interpret(f, "effects", parameter = colnames(f$backend_fit$coefficient_draws)[2], rope = c(-1, 1))$table), 1L)
  for (ext in c(".html", ".tex")) {
    path <- tempfile(fileext = ext)
    bayes_export_table(z, path)
    expect_true(any(grepl("ROPE", readLines(path))))
    expect_error(bayes_export_table(z, path), "new path")
  }
})
