test_that("mixed random-slope design stores hierarchy and routes to brms", {
  d <- bayes_teaching_data("mixed")
  x <- bayes_mixed(d, "yield", ~ nitrogen, group = "block",
                   random_slopes = list(block = "nitrogen"))
  expect_equal(x$type, "mixed")
  expect_equal(x$random_structure$random_slopes$block, "nitrogen")
  expect_equal(bayes_plan(x)$chosen_engine, "brms")
})

test_that("repeated measures have unique subject-time observations", {
  d <- bayes_teaching_data("repeated")
  x <- bayes_repeated(d, "height", "plot_id", "time", "treatment",
                      correlation = "ar1")
  a <- bayes_design_audit(x)
  expect_true(a$checks$subject_time_unique)
  expect_true(a$checks$at_least_two_times_per_subject)
  expect_equal(bayes_plan(x)$chosen_engine, "brms")
})

test_that("split-split and strip-plot teaching designs pass audits", {
  ss <- bayes_split_split_plot(
    bayes_teaching_data("split_split"), "yield", "block", "irrigation",
    "cultivar", "bioinput", "whole_plot_id", "subplot_id"
  )
  st <- bayes_strip_plot(
    bayes_teaching_data("strip_plot"), "yield", "block", "nitrogen",
    "irrigation", "row_strip_id", "column_strip_id"
  )
  expect_equal(bayes_design_audit(ss)$status, "PASS")
  expect_equal(bayes_design_audit(st)$status, "PASS")
  expect_equal(bayes_plan(ss)$chosen_engine, "brms")
  expect_equal(bayes_plan(st)$chosen_engine, "brms")
})

test_that("GLMM response families validate their support", {
  dc <- bayes_teaching_data("glmm_count")
  db <- bayes_teaching_data("glmm_binomial")
  cmod <- bayes_glmm(dc, "insects", ~ treatment, "block",
                     family = "negbinomial")
  bmod <- bayes_glmm(db, "infected", ~ treatment, "block",
                     family = "binomial", trials = "plants")
  expect_equal(cmod$family, "negbinomial")
  expect_equal(bmod$family, "binomial")
  expect_equal(bayes_plan(cmod)$chosen_engine, "brms")
  expect_equal(bayes_plan(bmod)$chosen_engine, "brms")
})

test_that("heterogeneous residual structure is explicit", {
  d <- bayes_teaching_data("heterogeneous")
  x <- bayes_mixed(d, "yield", ~ treatment, group = "block")
  x <- bayes_residual_structure(x, "treatment")
  expect_equal(x$roles$residual_group, "treatment")
  expect_true(bayes_design_audit(x)$checks$at_least_two_residual_groups)
})

test_that("response-scale prediction works for native quantitative models", {
  d <- bayes_teaching_data("dose")
  fit <- bayes_fit(bayes_polynomial(d, "yield", "nitrogen", 2),
                   engine = "native", draws = 300, seed = 20260824)
  nd <- data.frame(nitrogen = c(0, 100, 200))
  p <- bayes_predict(fit, newdata = nd, type = "mean")
  expect_equal(nrow(p$summary), 3L)
  expect_equal(ncol(p$draws), 3L)
  expect_true(all(p$summary$lower <= p$summary$median))
  expect_true(all(p$summary$median <= p$summary$upper))
})

test_that("binomial invalid successes are rejected", {
  d <- bayes_teaching_data("glmm_binomial")
  d$infected[1] <- d$plants[1] + 1
  expect_error(
    bayes_glmm(d, "infected", ~ treatment, "block",
               family = "binomial", trials = "plants"),
    "0 <= response <= trials"
  )
})

test_that("beta family rejects boundary values", {
  d <- data.frame(
    block = factor(rep(1:3, each = 2)),
    treatment = factor(rep(c("A", "B"), 3)),
    prop = c(0, 0.2, 0.3, 0.4, 0.7, 1)
  )
  expect_error(
    bayes_glmm(d, "prop", ~ treatment, "block", family = "beta"),
    "strictly between 0 and 1"
  )
})

test_that("exposure is restricted to positive count-model values", {
  d <- bayes_teaching_data("glmm_count")
  d$exposure[1] <- 0
  expect_error(
    bayes_glmm(d, "insects", ~ treatment, "block",
               family = "poisson", exposure = "exposure"),
    "Exposure values must be positive"
  )
})

test_that("mixed design rejects native engine explicitly", {
  d <- bayes_teaching_data("mixed")
  des <- bayes_mixed(d, "yield", ~ nitrogen, group = "block")
  expect_error(bayes_plan(des, engine = "native"), "not supported")
})
