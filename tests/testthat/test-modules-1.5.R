test_that("composition estimand recovers shares and dominates", {
  d <- bayes_teaching_data("composition")
  est <- bayes_estimand_composition(
    bayes_design_composition(d, c("grass", "broadleaf", "sedge"),
                             "treatment"), draws = 1000)
  expect_true(all(est$table$lower <= est$table$median &
                  est$table$median <= est$table$upper))
  expect_equal(unname(est$p_dominant$C["sedge"]) > 0.9, TRUE)
})

test_that("two-part estimand on predictive draws", {
  set.seed(1)
  y <- matrix(rnbinom(2000, 2, mu = 6), ncol = 1)
  y[sample(2000, 800)] <- 0
  est <- bayes_estimand_two_part(y)
  pz <- est$table$mean[grepl("P\\(zero\\)", est$table$estimand)]
  expect_true(abs(pz - 0.4) < 0.05)
})

test_that("yield quantile shortfall", {
  set.seed(2)
  est <- bayes_estimand_yield_quantile(rnorm(4000, 7, 1), threshold = 5)
  p <- est$table$quantile[grepl("P\\(yield", est$table$estimand)]
  expect_true(abs(p - pnorm(5, 7, 1)) < 0.02)
})

test_that("prior elicitation and pooling", {
  a <- bayes_prior_elicit(c("0.25" = 0.2, "0.75" = 0.8), "normal")
  expect_true(max(abs(a$table$elicited - a$table$fitted)) < 1e-8)
  b <- bayes_prior_elicit(c("0.25" = 0, "0.75" = 0.5), "normal")
  pooled <- bayes_prior_pool(list(a, b), draws = 5000)
  expect_true(all(diff(pooled$table$quantile) > 0))
})

test_that("prior conflict screen separates cases", {
  set.seed(3)
  expect_equal(bayes_check_prior_conflict(rnorm(2000, 0, .3),
                                          rnorm(2000, 2, .3))$verdict,
               "conflict suspected")
  expect_equal(bayes_check_prior_conflict(rnorm(2000, 0, 1),
                                          rnorm(2000, .3, .4))$verdict,
               "compatible")
})

test_that("targeted PPC flags zero misfit", {
  set.seed(4)
  y <- rpois(80, 3); y[sample(80, 30)] <- 0
  chk <- bayes_check_ppc_targeted(y, matrix(rpois(1000 * 80, 2), 1000),
                                  stats = "zero_prop")
  expect_true(chk$table$p_bayes < 0.05)
})

test_that("event cure model recovers final fraction ordering", {
  d <- bayes_teaching_data("event")
  fit <- bayes_fit_time_to_event(
    bayes_design_event(d, "day_lower", "day_upper", "event",
                       "treatment"), draws = 1500)
  tab <- bayes_estimand_event_time(fit)$table
  fin <- tab$median[grepl("final", tab$estimand)]
  expect_true(fin[2] > fin[1])  # primed > control
  pred <- bayes_predict_event_by(fit, horizon = 7, threshold = 0.7)
  expect_true(all(pred$table$mean >= 0 & pred$table$mean <= 1))
})

test_that("dose-response ED and hormesis", {
  d <- bayes_teaching_data("dose_response")
  fit <- bayes_fit_dose_response(bayes_design_dose(d, "dose", "biomass"),
                                 "brain_cousens", draws = 1500)
  ed <- bayes_estimand_ed(fit, p = 0.5)$table
  expect_true(ed$median > 5 && ed$median < 80)
  expect_true(bayes_estimand_hormesis(fit, 0.3)$p_stimulation_gt_delta > 0.8)
  dec <- bayes_decide_dose(fit, c(1, 3, 10, 30), 4, 0.05)
  expect_true(dec$recommended_dose %in% c(1, 3, 10, 30))
})

test_that("stability indices and selection", {
  d <- bayes_teaching_data("met")
  fit <- bayes_fit_ammi(bayes_design_met(d, "genotype", "environment",
                                         "yield"), draws = 300)
  tab <- bayes_estimand_stability(fit)$table
  expect_equal(nrow(tab), 32)
  sel <- bayes_decide_select(fit, top_q = 3)$table
  expect_true(abs(sum(sel$p_top_q) - 3) < 0.01)
})

test_that("rater model ordering", {
  d <- bayes_teaching_data("scoring")
  fit <- bayes_fit_rater(bayes_design_scoring(d, "score", "treatment",
                                              "rater"), draws = 1500)
  tab <- bayes_estimand_rater(fit)$table
  expect_true(tab$median[2] > tab$median[3])  # R2 harsher than R3
  sev <- bayes_estimand_severity(fit)$table
  expect_true(all(sev$median >= 0))
})

test_that("sequential simulation and monitor", {
  des <- bayes_design_sequential(c(20, 40, 60), threshold = 0.975)
  sim <- bayes_simulate_sequential(des, truth = c(0, 0.5), reps = 2000)
  expect_true(sim$table$p_declare[1] < 0.1)
  expect_true(sim$table$p_declare[2] > 0.9)
  expect_error(bayes_monitor_interim(des, rnorm(33)))
  set.seed(5)
  mon <- bayes_monitor_interim(des, rnorm(40, 0.6, 1))
  expect_true(mon$decision %in% c("declare effect", "continue"))
})
