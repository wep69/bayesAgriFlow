test_that("native posterior is reproducible for a fixed seed", {
  des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
  f1 <- bayes_fit(des, engine = "native", draws = 300, seed = 42)
  f2 <- bayes_fit(des, engine = "native", draws = 300, seed = 42)
  expect_equal(f1$backend_fit$coefficient_draws,
               f2$backend_fit$coefficient_draws)
  expect_equal(f1$backend_fit$sigma_draws,
               f2$backend_fit$sigma_draws)
})

test_that("native summaries and contrasts are finite", {
  des <- bayes_rcbd(bayes_teaching_data("rcbd"), "yield", "cultivar", "block")
  fit <- bayes_fit(des, engine = "native", draws = 500, seed = 11)
  sm <- bayes_summary(fit)
  con <- bayes_contrasts(fit, "cultivar", rope = c(-0.2, 0.2),
                         meaningful = 0.3)
  expect_true(all(is.finite(sm$median)))
  expect_true(all(con$rope_pct >= 0 & con$rope_pct <= 1))
  expect_true(all(con$pd >= 0.5 & con$pd <= 1))
  expect_true(all(con$p_abs_gt_meaningful >= 0 &
                  con$p_abs_gt_meaningful <= 1))
})

test_that("native posterior predictive draws have expected dimensions", {
  des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
  fit <- bayes_fit(des, draws = 400, seed = 1)
  ppc <- bayes_pp_check(fit, ndraws = 50, seed = 2)
  expect_equal(nrow(ppc$draws), 50)
  expect_equal(ncol(ppc$draws), nrow(des$data))
})

test_that("native engine refuses split-plot fitting", {
  des <- bayes_split_plot(bayes_teaching_data("split_plot"), "yield", "block",
                          "irrigation", "cultivar", "whole_plot_id")
  expect_error(bayes_fit(des, engine = "native"), "not supported")
})
