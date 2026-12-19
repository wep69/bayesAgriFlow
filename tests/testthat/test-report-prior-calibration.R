test_that("native reports use the effective fixed prior parameters", {
  d <- bayes_teaching_data("rcbd")
  p <- bayes_prior(native_center = 7, native_reference_sd = 2, sigma_scale = 3,
                   sigma_shape = 4)
  f <- bayes_fit(bayes_rcbd(d, "yield", "cultivar", "block"),
                 engine = "native", prior = p, draws = 500)
  values <- .baf_native_prior_values(f)
  expect_equal(values$center, 7)
  expect_equal(values$reference_sd, 2)
  expect_equal(values$sigma_scale, 12)
  expect_equal(values$sigma_shape, 4)
  expect_true(values$fixed_center)
  expect_true(values$fixed_reference)
  # Verify the reported parameters against the actual conjugate posterior.
  b <- f$backend_fit
  scales <- rep(p$coefficient_scale, ncol(b$X))
  scales[colnames(b$X) == "(Intercept)"] <- p$intercept_scale
  m0 <- rep(0, ncol(b$X))
  m0[colnames(b$X) == "(Intercept)"] <- 7
  delta <- b$posterior$mn - m0
  expect_equal(b$posterior$bn,
               12 + (sum((b$y - drop(b$X %*% (m0 + delta)))^2) +
                     sum((delta / scales)^2)) / 2)
  en <- bayes_interpret(f, "effects", lang = "en")$methods
  pt <- bayes_interpret(f, "effects", lang = "pt")$methods
  expect_true(grepl("inverse gamma shape and scale 4 and 12", en, fixed = TRUE))
  expect_true(grepl("Intercept center 7 (fixed)", en, fixed = TRUE))
  expect_true(grepl("Reference SD 2 (fixed)", en, fixed = TRUE))
  expect_true(grepl("centro do intercepto 7", pt, ignore.case = TRUE))
  report <- bayes_report(f)
  expect_true(any(grepl("Residual variance inverse-gamma scale: 12", report, fixed = TRUE)))
  expect_true(any(grepl("Intercept prior center: 7 (fixed)", report, fixed = TRUE)))
})

test_that("native reports retain response-based defaults and partial overrides", {
  d <- bayes_teaching_data("crd")
  des <- bayes_crd(d, "yield", "treatment")
  f <- bayes_fit(des, engine = "native", draws = 500)
  v <- .baf_native_prior_values(f)
  expect_equal(v$center, mean(d$yield))
  expect_equal(v$reference_sd, f$backend_fit$prior_calibration$response_sd)
  expect_equal(v$sigma_scale, f$prior$sigma_scale * v$reference_sd^2)
  expect_false(v$fixed_center)
  expect_false(v$fixed_reference)
  f2 <- bayes_fit(des, engine = "native", draws = 500,
                  prior = bayes_prior(native_center = 0))
  v2 <- .baf_native_prior_values(f2)
  expect_equal(v2$center, 0)
  expect_true(v2$fixed_center)
  expect_false(v2$fixed_reference)
})
