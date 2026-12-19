test_that("GP predictions use the conditional Gaussian mean", {
  tr <- data.frame(x=c(0,1,2),y=c(0,1,0),g=c("a","a","b"),z=c(1,2,1))
  te <- data.frame(x=c(1,3),y=c(0,0),g=c("a","new"))
  grid <- data.frame(ell=2,amplitude=1)
  z <- bayes_gp_draws(tr,te,"z",c("x","y"),group="g",grid=grid,
                      group_scale=.5,draws=30000,seed=1)
  all <- rbind(tr[,c("x","y","g")],te)
  D <- as.matrix(stats::dist(all[,c("x","y")]))^2
  K <- exp(-D/8)+.25*outer(all$g,all$g,"==")+100+diag(5)
  mu <- mean(tr$z)+K[4:5,1:3]%*%solve(K[1:3,1:3],tr$z-mean(tr$z))
  expect_equal(dim(z$draws),c(30000L,2L))
  expect_equal(z$grid$weight,1)
  expect_lt(max(abs(colMeans(z$draws)-mu)),.03)
  expect_error(bayes_gp_draws(tr,te,"z",c("x","y"),grid=data.frame(ell=0,amplitude=1)))
})
test_that("paired hierarchical bootstrap respects matching and nesting", {
  a <- list(observations=data.frame(fold=c(1,1,2,2),row=1:4,observed=1:4,crps=1:4))
  d <- data.frame(region=c("r1","r1","r2","r2"),unit=letters[1:4])
  b <- a
  b$observations <- b$observations[4:1,]
  cmp <- bayes_cv_compare(a,b,d,"region","unit",replicates=50)
  expect_equal(cmp$difference,0)
  expect_true(all(cmp$bootstrap==0))
  d$unit[3] <- d$unit[1]
  expect_error(bayes_cv_compare(a,b,d,"region","unit"),"nested")
})
