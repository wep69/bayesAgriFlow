test_that("spatiotemporal prediction data regains the internal time index", {
  d <- bayes_teaching_data("spatiotemporal")
  des <- bayes_spatiotemporal(d, "yield", x_coord = "x", y_coord = "y",
                              time = "day", subject = "plot_id",
                              fixed = ~ treatment)
  future <- unique(d[d$day == max(d$day), c("plot_id", "x", "y", "treatment")])
  future$day <- max(d$day) + 7
  prepared <- bayesAgriFlow:::.baf_st_prepare_newdata(des, future)
  expect_true(".baf_st_time_index" %in% names(prepared))
  expect_true(all(prepared$.baf_st_time_index ==
                    length(unique(d$day)) + 1L))
  seen <- bayesAgriFlow:::.baf_st_prepare_newdata(
    des, d[d$day == min(d$day), c("plot_id", "x", "y", "treatment", "day")])
  expect_true(all(seen$.baf_st_time_index == 1L))
})
