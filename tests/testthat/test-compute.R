test_that("CPU budget is enforced", {
  expect_error(
    bayes_compute(n_cpus = 4, chains = 4, parallel_chains = 4,
                  threads_per_chain = 2),
    "CPU budget exceeded"
  )
})

test_that("compute object stores worker arithmetic", {
  x <- bayes_compute(n_cpus = 8, chains = 4, parallel_chains = 4,
                     threads_per_chain = 2)
  expect_equal(x$requested_workers, 8)
  expect_equal(x$n_cpus, 8)
})

test_that("strict mode is stored explicitly", {
  x <- bayes_compute(n_cpus = 4, chains = 2, parallel_chains = 2,
                     threads_per_chain = 2, reproducibility = "strict")
  expect_equal(x$reproducibility, "strict")
})
