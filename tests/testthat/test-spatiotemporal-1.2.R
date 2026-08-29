test_that("spatiotemporal design stores explicit roles", {
  d <- bayes_teaching_data("spatiotemporal")
  z <- bayes_spatiotemporal(d,"yield","x","y","day",~ treatment,subject="plot_id")
  expect_s3_class(z,"bayes_design"); expect_equal(z$type,"spatiotemporal")
  expect_equal(z$roles$time,"day"); expect_equal(z$model_options$temporal,"ar1")
})

test_that("space-time covariance is symmetric with correct diagonal", {
  d <- bayes_teaching_data("spatiotemporal")[1:20,]
  S <- bayes_st_covariance(d,"x","y","day",spatial_range=2,temporal_rho=.6,spatial_sd=1.2,nugget=.3)
  expect_equal(S,t(S),tolerance=1e-12)
  expect_equal(unname(diag(S)),rep(1.2^2+.3^2,nrow(S)),tolerance=1e-10)
  expect_true(min(eigen(S,symmetric=TRUE,only.values=TRUE)$values)>-1e-8)
})

test_that("monitor reports balanced teaching coverage", {
  d <- bayes_teaching_data("spatiotemporal")
  z <- bayes_st_monitor(d,"x","y","day","plot_id")
  expect_equal(z$n_locations,30); expect_equal(z$n_times,5)
  expect_equal(z$complete_location_time_fraction,1)
  expect_equal(z$duplicated_location_time,0)
})

test_that("spatiotemporal route is brms", {
  d <- bayes_teaching_data("spatiotemporal")
  z <- bayes_spatiotemporal(d,"yield","x","y","day",subject="plot_id")
  p <- bayes_plan(z)
  expect_equal(p$chosen_engine,"brms")
})
