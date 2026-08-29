test_that("0.5 complex-system designs route to brms", {
  sp <- bayes_spatial_field(bayes_teaching_data("spatial"), "yield", "x", "y", ~ treatment, block="block")
  gx <- bayes_gxe(bayes_teaching_data("gxe"), "yield", "genotype", "environment", "block")
  mv <- bayes_multivariate(bayes_teaching_data("multivariate"), c("biomass","nitrogen_uptake"), ~ treatment)
  expect_equal(bayes_plan(sp)$chosen_engine, "brms")
  expect_equal(bayes_plan(gx)$chosen_engine, "brms")
  expect_equal(bayes_plan(mv)$chosen_engine, "brms")
})

test_that("spatial and G x E teaching datasets pass structural audits", {
  sp <- bayes_spatial_field(bayes_teaching_data("spatial"), "yield", "x", "y", ~ treatment)
  gx <- bayes_gxe(bayes_teaching_data("gxe"), "yield", "genotype", "environment", "block")
  expect_equal(bayes_design_audit(sp)$status, "PASS")
  expect_equal(bayes_design_audit(gx)$status, "PASS")
})

test_that("measurement error requires positive known uncertainty", {
  d <- bayes_teaching_data("measurement_error")
  x <- bayes_measurement_error(d,"yield",~soil_n+cultivar,"soil_n","soil_n_se")
  expect_equal(bayes_plan(x)$chosen_engine,"brms")
  d$soil_n_se[1] <- 0
  expect_error(bayes_measurement_error(d,"yield",~soil_n,"soil_n","soil_n_se"),"positive")
})

test_that("joint missing-data design preserves explicit imputation roles", {
  d <- bayes_teaching_data("missing")
  x <- bayes_missing(d,"yield",~soil_n+organic_matter,"soil_n",list(soil_n=~organic_matter))
  expect_equal(x$roles$impute,"soil_n")
  expect_true(anyNA(x$data$soil_n))
  expect_true(bayes_design_audit(x)$checks$imputation_variables_have_observed_values)
})

test_that("censoring and ordinal data are validated", {
  dc <- bayes_teaching_data("censored")
  cmod <- bayes_censored(dc,"residue",~treatment,"censor",family="lognormal")
  expect_true(all(bayes_censoring_summary(cmod)$censoring %in% c("left","none","right","interval")))
  do <- bayes_teaching_data("ordinal")
  omod <- bayes_ordinal(do,"severity",~treatment,group="block")
  expect_true(is.ordered(omod$data$severity))
  expect_equal(bayes_plan(omod)$chosen_engine,"brms")
})

test_that("mixture and distributional models store auditable specifications", {
  dm <- bayes_teaching_data("mixture")
  mm <- bayes_mixture(dm,"seed_weight",~treatment)
  expect_equal(length(mm$model_options$mixture_components),2L)
  dd <- bayes_teaching_data("distributional")
  dr <- bayes_distributional(dd,"yield",~irrigation+treatment,list(sigma=~treatment))
  expect_equal(names(dr$model_options$distributional_rhs),"sigma")
  expect_equal(bayes_plan(dr)$chosen_engine,"brms")
})

test_that("multivariate residual correlation is constrained to compatible families", {
  d <- bayes_teaching_data("multivariate")
  x <- bayes_multivariate(d,c("biomass","nitrogen_uptake"),~treatment,families=c("gaussian","gaussian"),rescor=TRUE)
  expect_true(x$model_options$rescor)
  expect_error(bayes_multivariate(d,c("biomass","nitrogen_uptake"),~treatment,families=c("gaussian","poisson"),rescor=TRUE),"Residual correlation")
})

test_that("spatial compiler uses coordinates rather than treatment columns as GP inputs", {
  d <- bayes_teaching_data("spatial")
  sp <- bayes_spatial_field(d, "yield", "x", "y", ~ treatment, block = "block")
  f <- bayesAgriFlow:::.baf_design_formula(sp, hierarchical = TRUE)
  txt <- paste(deparse(f, width.cutoff = 500L), collapse = "")
  expect_match(txt, "gp\\(x, y")
  expect_match(txt, "treatment")
  expect_match(txt, "\\(1 \\| block\\)")
})

test_that("native prior predictive simulation refuses complex 0.5 designs", {
  d <- bayes_teaching_data("spatial")
  sp <- bayes_spatial_field(d, "yield", "x", "y", ~ treatment)
  expect_error(bayes_prior_predictive(sp), "exact brms prior-predictive path")
})

test_that("teaching-data catalog exposes all 0.5 datasets", {
  ids <- c("spatial", "gxe", "multivariate", "measurement_error", "missing",
           "censored", "ordinal", "mixture", "distributional")
  out <- lapply(ids, bayes_teaching_data)
  expect_equal(length(out), 9L)
  expect_true(all(vapply(out, is.data.frame, logical(1))))
})
