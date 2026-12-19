test_that("stratified calibration preserves clusters spanning strata", {
  d <- matrix(0,4,6)
  g <- rep(1:3,each=2)
  s <- rep(c("A","B"),3)
  z <- bayes_calibration_strata(d,rep(0,6),s,g,levels=.9,bootstrap=30)
  expect_equal(z$summary$coverage,c(1,1))
  expect_equal(z$summary$clusters,c(3L,3L))
  expect_equal(z$summary$lower,c(1,1))
  expect_equal(z,bayes_calibration_strata(d,rep(0,6),s,g,levels=.9,bootstrap=30))
  expect_error(bayes_calibration_strata(d,rep(0,6),s,rep(1,6),bootstrap=30))
})
test_that("strata with one cluster have no interval", {
  z <- bayes_calibration_strata(matrix(0,4,4),1:4,c("A","A","B","B"),
                                 c(1,1,2,3),levels=.9,bootstrap=30)
  expect_true(is.na(z$summary$lower[1]))
  expect_equal(z$summary$clusters,c(1L,2L))
})
