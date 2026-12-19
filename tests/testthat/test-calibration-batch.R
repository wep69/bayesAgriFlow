test_that("SBC randomizes ties and rejects missing draws", {
  sim <- function() list(truth=1,data=1)
  a <- bayes_sbc(sim,function(y) rep(y,10),100)
  expect_true(all(a$rank %in% 0:10) && length(unique(a$rank))>1)
  expect_error(bayes_sbc(sim,function(y) c(1,NA)))
})
test_that("a failed response does not drop another fit",{
  d <- bayes_teaching_data("rcbd")
  z <- bayes_batch(d,c("missing","yield"),function(d,y) bayes_rcbd(d,y,"cultivar","block"))
  expect_equal(z$status$status,c("ERROR","PASS"))
})
test_that("LOO rejects reordered observations",{
  a <- list(design=list(response="y",data=data.frame(y=1:3)))
  b <- a
  b$design$data$y <- 3:1
  expect_error(bayesAgriFlow:::.baf_same_target(list(a,b)),"LOO")
})
test_that("large offsets preserve posterior residual scale", {
  d <- data.frame(y=1:12,g=rep(letters[1:3],4))
  fit <- function(x) bayes_fit(bayes_crd(x,"y","g"),engine="native",draws=200)
  a <- fit(d)
  d$y <- d$y + 1e10
  b <- fit(d)
  expect_equal(a$backend_fit$sigma_draws,b$backend_fit$sigma_draws,tolerance=1e-6)
  expect_identical(b$package_version,as.character(packageVersion("bayesAgriFlow")))
})
