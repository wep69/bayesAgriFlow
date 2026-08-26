test_that("teaching designs pass structural audits", {
  crd <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
  rcbd <- bayes_rcbd(bayes_teaching_data("rcbd"), "yield", "cultivar", "block")
  lat <- bayes_latin_square(bayes_teaching_data("latin_square"), "biomass",
                            "treatment", "row", "column")
  fac <- bayes_factorial(bayes_teaching_data("factorial"), "yield",
                         c("cultivar", "fertilizer"), "block")
  sp <- bayes_split_plot(bayes_teaching_data("split_plot"), "yield", "block",
                         "irrigation", "cultivar", "whole_plot_id")

  expect_equal(bayes_design_audit(crd)$status, "PASS")
  expect_equal(bayes_design_audit(rcbd)$status, "PASS")
  expect_equal(bayes_design_audit(lat)$status, "PASS")
  expect_equal(bayes_design_audit(fac)$status, "PASS")
  expect_equal(bayes_design_audit(sp)$status, "PASS")
})

test_that("Latin square audit detects a duplicate treatment within row", {
  d <- bayes_teaching_data("latin_square")
  d$treatment[1] <- d$treatment[2]
  des <- bayes_latin_square(d, "biomass", "treatment", "row", "column")
  expect_equal(bayes_design_audit(des)$status, "WARNING")
})

test_that("split plot is routed to brms", {
  sp <- bayes_split_plot(bayes_teaching_data("split_plot"), "yield", "block",
                         "irrigation", "cultivar", "whole_plot_id")
  expect_equal(bayes_plan(sp)$chosen_engine, "brms")
})
