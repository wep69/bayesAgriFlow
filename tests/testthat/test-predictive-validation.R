test_that("group and forward folds preserve separation", {
  d <- data.frame(y=1:6,block=rep(1:3,each=2),day=rep(1:3,each=2))
  f <- bayes_cv_folds(d,group="block")
  expect_length(f,3)
  for (z in f) expect_length(intersect(d$block[z$train],d$block[z$test]),0)
  t <- bayes_cv_folds(d,time="day",min_train=1)
  for (z in t) expect_lt(max(d$day[z$train]),min(d$day[z$test]))
})
test_that("predictive scores and failure handling work", {
  d <- data.frame(y=1:6,block=rep(1:3,each=2))
  f <- bayes_cv_folds(d,group="block")
  p <- function(train,test) {
    stopifnot(!"y" %in% names(test))
    if (any(test$block==1)) stop("deliberate")
    matrix(0:3,4,nrow(test))
  }
  z <- bayes_cv(d,"y",f,p)
  expect_equal(z$folds$status,c("ERROR","OK","OK"))
  expect_equal(z$pooled$n,4)
  expect_equal(z$observations$crps[1],mean(abs((0:3)-3))-mean(abs(outer(0:3,0:3,"-")))/2)
  expect_error(bayes_cv(d,"y",list(list(train=1:3,test=3:4)),p))
})
