test_that("parallel batch resolves unqualified package design functions", {
  # Socket access is unavailable on some restricted hosts.
  cl <- tryCatch(parallel::makePSOCKcluster(1L), error = function(e) NULL)
  if (is.null(cl)) skip("PSOCK sockets are unavailable on this host")
  parallel::stopCluster(cl)

  d <- bayes_teaching_data("rcbd")
  d$yield2 <- 2 * d$yield
  design <- function(d, y) bayes_rcbd(d, y, "cultivar", "block")
  sequential <- bayes_batch(d, c("yield", "yield2"), design,
                            workers = 1L, draws = 200L)
  parallel <- bayes_batch(d, c("yield", "yield2"), design,
                          workers = 2L, draws = 200L)
  expect_equal(parallel$status, sequential$status)
  expect_true(all(parallel$status$status == "PASS"))
  for (y in c("yield", "yield2")) {
    expect_identical(parallel$results[[y]]$fit$backend_fit$coefficient_draws,
                     sequential$results[[y]]$fit$backend_fit$coefficient_draws)
  }
})
