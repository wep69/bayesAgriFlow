#' Predict with a Gaussian process over a discrete hyperparameter grid
#'
#' @param train Data frame with response and predictors.
#' @param test Data frame with predictors for prediction.
#' @param response Numeric response column in train.
#' @param coords Two numeric coordinate column names in common distance units.
#' @param fixed One-sided formula for the mean, using predictors only.
#' @param time Optional numeric time column. When supplied, use a separable
#'   exponential temporal kernel.
#' @param group Optional column for a shared random intercept.
#' @param grid Data frame with positive ell, amplitude and, for temporal models,
#'   positive time_scale. Amplitude is relative to the residual standard deviation.
#' @param group_scale Nonnegative group standard deviation relative to residual SD.
#' @param draws Number of predictive draws.
#' @param seed Random seed.
#' @return List with a draws by test rows matrix, grid weights and log marginal
#'   likelihoods conditional on the training response center.
#' @details Uses a squared exponential spatial kernel, exponential temporal kernel,
#'   Gaussian coefficient priors with SD ten times residual SD and an inverse
#'   gamma residual variance prior with shape 2 and rate 1. The response is
#'   centered by the training mean. Grid points have equal prior mass.
#'   The nugget is the residual variance. This dense implementation suits
#'   small teaching datasets. Check coordinate units and prior sensitivity.
#' @export
#' @examples
#' # Example 1: conditional GP draws at one new location
#' d <- data.frame(x = 0:4, y = c(0, 1, 0, 1, 0), z = c(1, 2, 2, 3, 2))
#' g <- data.frame(ell = c(1, 3), amplitude = 1)
#' p <- bayes_gp_draws(d[1:4, ], d[5, ], "z", c("x", "y"), grid = g,
#'                     draws = 200, seed = 1)
#' p$grid
#' # Example 2: grid weights show which length-scale the data support
#' sum(p$grid$weight)
#' # Example 3: prediction summary at the held-out point
#' c(mean = mean(p$draws), sd = stats::sd(p$draws))
bayes_gp_draws <- function(train, test, response, coords, fixed = ~ 1,
                           time = NULL, group = NULL, grid,
                           group_scale = 0, draws = 1000L, seed = 42L) {
  if (!is.data.frame(train) || !is.data.frame(test) || !nrow(train) || !nrow(test))
    stop("Supply nonempty training and test data.")
  if (length(response)!=1L || !response %in% names(train) ||
      !is.numeric(train[[response]]) || any(!is.finite(train[[response]])))
    stop("Supply a finite numeric response.")
  if (!is.character(coords) || length(coords)!=2L || anyDuplicated(coords))
    stop("Select two distinct coordinate columns.")
  if ((!is.null(time) && length(time)!=1L) || (!is.null(group) && length(group)!=1L) ||
      response %in% c(coords,time,group)) stop("Check predictor columns and response separation.")
  vars <- c(coords,time,group)
  if (!all(vars %in% names(train)) || !all(vars %in% names(test)) ||
      anyNA(train[vars]) || anyNA(test[vars])) stop("Check coordinate, time and group columns.")
  numeric_vars <- c(coords,time)
  if (!all(vapply(c(train[numeric_vars],test[numeric_vars]),function(x)
    is.numeric(x) && all(is.finite(x)),logical(1)))) stop("Coordinates and time must be finite numbers.")
  needed <- c("ell","amplitude",if (!is.null(time)) "time_scale")
  if (!is.data.frame(grid) || !nrow(grid) || !all(needed %in% names(grid)) ||
      !all(vapply(grid[needed],function(x) is.numeric(x) && all(is.finite(x)&x>0),logical(1))))
    stop("Grid scales must be finite and positive.")
  if (length(group_scale)!=1L || !is.finite(group_scale) || group_scale<0 ||
      length(draws)!=1L || !is.finite(draws) || draws<2 || draws!=floor(draws))
    stop("Check group_scale and draws.")
  if (!inherits(fixed,"formula") || length(fixed)!=2L ||
      response %in% all.vars(fixed) || "." %in% all.vars(fixed) ||
      !all(all.vars(fixed) %in% intersect(names(train),names(test)))) stop("Use a one-sided predictor formula.")
  mf <- stats::model.frame(fixed,train,na.action=stats::na.fail)
  tt <- attr(mf,"terms")
  X <- stats::model.matrix(tt,mf)
  mv <- stats::model.frame(tt,test,na.action=stats::na.fail,
                           xlev=stats::.getXlevels(tt,mf))
  Xv <- stats::model.matrix(tt,mv,contrasts.arg=attr(X,"contrasts"))
  if (!identical(colnames(X),colnames(Xv)) || any(!is.finite(c(X,Xv))))
    stop("Incompatible mean design matrices.")
  n <- nrow(train); m <- nrow(test)
  xy <- rbind(as.matrix(train[coords]),as.matrix(test[coords]))
  d2 <- matrix(0,n+m,n+m)
  for (j in seq_len(ncol(xy))) d2 <- d2 + outer(xy[,j],xy[,j],"-")^2
  dt <- if (!is.null(time)) abs(outer(c(train[[time]],test[[time]]),
                                       c(train[[time]],test[[time]]),"-")) else NULL
  g <- if (!is.null(group)) c(as.character(train[[group]]),as.character(test[[group]])) else NULL
  shared <- if (!is.null(g)) group_scale^2 * outer(g,g,"==") else matrix(0,n+m,n+m)
  XX <- rbind(X,Xv)
  mean_cov <- 100 * tcrossprod(XX)
  diag_noise <- diag(n+m)
  center <- mean(train[[response]])
  y <- train[[response]]-center
  it <- seq_len(n); iv <- n+seq_len(m)
  components <- vector("list",nrow(grid))
  logml <- numeric(nrow(grid))
  for (k in seq_len(nrow(grid))) {
    K <- grid$amplitude[k]^2 * exp(-d2/(2*grid$ell[k]^2))
    if (!is.null(dt)) K <- K * exp(-dt/grid$time_scale[k])
    K <- K+shared+mean_cov+diag_noise
    L <- chol(K[it,it,drop=FALSE])
    alpha <- backsolve(L,forwardsolve(t(L),y))
    rate <- 1+sum(y*alpha)/2
    shape <- 2+n/2
    logml[k] <- lgamma(shape)-lgamma(2)-shape*log(rate) -
      sum(log(diag(L)))-n/2*log(2*pi)
    cross <- K[it,iv,drop=FALSE]
    loc <- center+drop(t(cross)%*%alpha)
    v <- forwardsolve(t(L),cross)
    cov <- K[iv,iv,drop=FALSE]-crossprod(v)
    cov <- (cov+t(cov))/2
    components[[k]] <- list(loc=loc,chol=chol(cov),shape=shape,rate=rate)
  }
  w <- exp(logml-max(logml)); w <- w/sum(w)
  set.seed(seed)
  which_grid <- sample.int(length(w),draws,replace=TRUE,prob=w)
  out <- matrix(NA_real_,draws,m)
  for (k in seq_along(w)) {
    idx <- which(which_grid==k)
    if (!length(idx)) next
    z <- components[[k]]
    sigma <- sqrt(1/stats::rgamma(length(idx),shape=z$shape,rate=z$rate))
    sim <- matrix(stats::rnorm(length(idx)*m),length(idx),m)%*%z$chol
    out[idx,] <- sweep(sweep(sim,1,sigma,"*"),2,z$loc,"+")
  }
  list(draws=out,grid=cbind(grid,log_marginal=logml,weight=w))
}

#' Compare paired held-out CRPS by hierarchical resampling
#'
#' @param a,b Results from bayes_cv on identical folds and observations.
#' @param data Original data in the same row order.
#' @param region Column identifying the outer resampling unit.
#' @param unit Column identifying a unit nested within region.
#' @param replicates Number of bootstrap replicates.
#' @param seed Random seed.
#' @param level Percentile interval probability.
#' @return List with mean CRPS difference, percentile interval and replicates.
#' @details Positive differences favor b. Resampling preserves all rows of a
#'   selected unit. The interval describes variation in stored out-of-fold
#'   scores conditional on fitted models. It omits refitting uncertainty.
#'   Few regions make percentile intervals unstable.
#' @export
#' @examples
#' # Example 1: paired CRPS difference between two CV runs
#' d <- data.frame(region = c("a", "b"), unit = c("u", "v"))
#' a <- list(observations = data.frame(fold = 1:2, row = 1:2,
#'                                     observed = 1:2, crps = c(0.4, 0.5)))
#' b <- a
#' b$observations$crps <- c(0.3, 0.4)
#' bayes_cv_compare(a, b, d, "region", "unit", replicates = 200,
#'                  seed = 1)$difference
#' # Example 2: identical runs give a zero difference
#' bayes_cv_compare(a, a, d, "region", "unit", replicates = 200,
#'                  seed = 1)$difference
#' # Example 3: the sign convention favours the second model when negative
#' bayes_cv_compare(b, a, d, "region", "unit", replicates = 200,
#'                  seed = 1)$difference
bayes_cv_compare <- function(a,b,data,region,unit,replicates=1000L,seed=42L,level=.95) {
  x <- a$observations; y <- b$observations
  if (!is.data.frame(x) || !is.data.frame(y) || !nrow(x) || !nrow(y) ||
      !all(c("fold","row","observed","crps") %in% names(x)) ||
      !all(c("fold","row","observed","crps") %in% names(y))) stop("Supply nonempty CV results.")
  key <- function(z) paste(z$fold,z$row,sep=":")
  if (anyDuplicated(key(x)) || anyDuplicated(key(y)) ||
      !setequal(key(x),key(y))) stop("Models must have identical successful fold and row pairs.")
  y <- y[match(key(x),key(y)),,drop=FALSE]
  if (!identical(as.numeric(x$observed),as.numeric(y$observed)) ||
      any(!is.finite(c(x$crps,y$crps)))) stop("Observed values or scores differ or are invalid.")
  if (!is.data.frame(data) || !all(c(region,unit) %in% names(data)) ||
      any(x$row<1 | x$row>nrow(data)) || length(replicates)!=1L ||
      !is.finite(replicates) || replicates<2 || replicates!=floor(replicates) ||
      length(level)!=1L || !is.finite(level) || level<=0 || level>=1)
    stop("Check data, resampling units, replicates and level.")
  r <- as.character(data[[region]][x$row]); u <- as.character(data[[unit]][x$row])
  if (anyNA(r) || anyNA(u) || length(unique(r))<2L) stop("At least two regions are required.")
  if (any(vapply(split(r,u),function(v) length(unique(v))>1L,logical(1))))
    stop("Unit identifiers must be nested within regions.")
  delta <- x$crps-y$crps
  regs <- unique(r)
  set.seed(seed)
  boot <- replicate(replicates,{
    selected <- regs[sample.int(length(regs),length(regs),replace=TRUE)]
    idx <- unlist(lapply(selected,function(rr) {
      units <- unique(u[r==rr])
      chosen <- units[sample.int(length(units),length(units),replace=TRUE)]
      unlist(lapply(chosen,function(uu) which(r==rr & u==uu)),use.names=FALSE)
    }),use.names=FALSE)
    mean(delta[idx])
  })
  list(difference=mean(delta),
       interval=stats::quantile(boot,c((1-level)/2,(1+level)/2),names=FALSE),
       bootstrap=boot,regions=length(regs),units=length(unique(u)))
}
