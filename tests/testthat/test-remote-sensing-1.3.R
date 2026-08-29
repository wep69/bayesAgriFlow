test_that("remote-sensing data wrapper preserves provenance", {
  d <- bayes_teaching_data("uav")
  x <- bayes_rs_data(d,"x","y",id="plot_id",source="uav")
  expect_s3_class(x,"bayes_rs_data")
  expect_equal(nrow(x$data),120)
  expect_equal(x$source,"uav")
})

test_that("vegetation indices are finite on teaching reflectances", {
  d <- bayes_teaching_data("uav")
  z <- bayes_rs_indices(d,"nir","red",blue="blue",red_edge="red_edge")
  expect_true(all(c("rs_ndvi","rs_evi","rs_savi","rs_ndre") %in% names(z)))
  expect_true(all(is.finite(z$rs_ndvi)))
  expect_true(all(z$rs_ndvi > -1 & z$rs_ndvi < 1))
})

test_that("calibration produces coefficient draws and predictions", {
  d <- bayes_teaching_data("rs_calibration")
  z <- bayes_rs_calibrate(d,"ground_biomass","uav_biomass",draws=100,seed=3)
  expect_s3_class(z,"bayes_rs_calibration")
  expect_equal(nrow(z$coefficient_draws[[1]]),100)
  pr <- predict(z,d[1:4,])
  expect_equal(nrow(pr),4)
})

test_that("remote-sensing model routes to brms and records spatial structure", {
  d <- bayes_teaching_data("uav")
  des <- bayes_rs_model(d,"biomass",c("ndvi","canopy_height"),x_coord="x",y_coord="y",block="block")
  expect_equal(des$type,"remote_sensing")
  expect_true(des$model_options$spatial)
  expect_equal(bayes_plan(des)$chosen_engine,"brms")
})

test_that("known sensor uncertainty is explicit", {
  d <- bayes_teaching_data("uav")
  des <- bayes_rs_model(d,"biomass","ndvi",predictor_sd=c(ndvi="ndvi_se"),spatial=FALSE)
  expect_equal(unname(des$roles$measurement_sd),"ndvi_se")
  a <- bayes_design_audit(des)
  expect_true(a$checks$remote_sensing_measurement_sd_positive)
})

test_that("fusion records source mapping", {
  d <- bayes_teaching_data("sensor_fusion")
  des <- bayes_rs_fusion(d,"biomass",list(uav=c("uav_ndvi","height"),satellite="sat_ndvi"),x_coord="x",y_coord="y")
  expect_equal(names(des$model_options$fusion_sources),c("uav","satellite"))
  expect_true(all(c("uav_ndvi","height","sat_ndvi") %in% des$roles$predictors))
})

test_that("satellite temporal model creates time index", {
  d <- bayes_teaching_data("satellite")
  des <- bayes_rs_model(d,"biomass",c("ndvi","thermal_c"),x_coord="x",y_coord="y",time="day",subject="plot_id",temporal="ar1")
  expect_true(".baf_rs_time_index" %in% names(des$data))
  expect_equal(length(unique(des$data$.baf_rs_time_index)),6)
})

test_that("capability registry includes remote sensing", {
  z <- bayes_capabilities("remote_sensing")
  expect_equal(nrow(z),4)
  expect_true(any(z$engine=="brms" & grepl("supported",z$status)))
})
