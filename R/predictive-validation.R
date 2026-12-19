#' Create grouped or forward validation folds
#'
#' @param data Data frame.
#' @param group Column name identifying a held-out unit or region.
#' @param time Numeric time column for forward validation.
#' @param min_train Minimum number of distinct earlier times.
#' @param gap Nonnegative time gap in the same units as time.
#' @return List of folds with integer train and test row indices.
#' @details Supply exactly one of group and time. Group folds hold out one
#'   entire group. Forward folds predict each subsequent time using earlier
#'   observations only. Select groups to match the intended prediction task.
#' @export
#' @examples
#' # Example 1: leave-one-block-out folds respect the experimental unit
#' d <- data.frame(block = rep(1:4, each = 3), day = rep(1:3, 4),
#'                 y = seq_len(12))
#' bayes_cv_folds(d, group = "block")
#' # Example 2: forward-in-time folds for repeated visits
#' bayes_cv_folds(d, time = "day")
#' # Example 3: a gap between train and test guards against leakage
#' long <- data.frame(day = rep(1:6, each = 4), y = seq_len(24))
#' bayes_cv_folds(long, time = "day", gap = 1)
bayes_cv_folds <- function(data, group = NULL, time = NULL, min_train = 2L, gap = 0) {
  if (!is.data.frame(data) || !nrow(data) || xor(is.null(group),is.null(time)) == FALSE)
    stop("Supply data and exactly one of group or time.")
  col <- if (is.null(group)) time else group
  if (!is.character(col) || length(col)!=1L || !col %in% names(data))
    stop("Select an existing column.")
  z <- data[[col]]
  if (anyNA(z)) stop("Fold identifiers cannot be missing.")
  if (!is.null(group)) {
    if (length(unique(z))<2L) stop("At least two groups are required.")
    return(unname(lapply(unique(z), function(g)
      list(train=which(z!=g),test=which(z==g)))))
  }
  if (!is.numeric(z) || any(!is.finite(z)) || length(min_train)!=1L ||
      !is.finite(min_train) || min_train<1 || min_train!=floor(min_train) ||
      length(gap)!=1L || !is.finite(gap) || gap<0)
    stop("Use finite numeric times, a positive min_train and a nonnegative gap.")
  times <- sort(unique(z))
  folds <- lapply(times, function(t) {
    train <- which(z<t-gap)
    if (length(unique(z[train]))<min_train) return(NULL)
    list(train=train,test=which(z==t))
  })
  folds <- Filter(Negate(is.null),folds)
  if (!length(folds)) stop("No forward folds satisfy the training requirements.")
  folds
}

#' Evaluate held-out predictive draws
#'
#' @param data Data frame with a numeric response.
#' @param response Response column name.
#' @param folds List of train and test integer indices.
#' @param predict Function taking training data and test predictors. Return
#'   a finite numeric matrix of predictive draws, with columns in test order.
#' @param level Central predictive interval probability.
#' @param seed Seed for each fold, incremented by fold number.
#' @return List with observation scores, fold summaries and pooled scores.
#' @details CRPS uses the empirical predictive distribution. Fit and preprocess
#'   using training data only. For new groups, draw their effects from the
#'   fitted population distribution. Overlapping test sets count repeatedly
#'   in pooled scores. Failed folds are reported and excluded from summaries.
#' @export
#' @examples
#' # Example 1: grouped CV with a trivial mean predictor
#' set.seed(1)
#' d <- data.frame(y = stats::rnorm(12), block = rep(1:4, each = 3))
#' folds <- bayes_cv_folds(d, group = "block")
#' bayes_cv(d, "y", folds, function(train, test) {
#'   matrix(stats::rnorm(200 * nrow(test), mean(train$y), stats::sd(train$y)),
#'          ncol = nrow(test))
#' })$pooled
#' # Example 2: the same protocol, forward in time
#' d$day <- rep(1:3, 4)
#' bayes_cv(d, "y", bayes_cv_folds(d, time = "day"),
#'          function(train, test) {
#'            matrix(stats::rnorm(200 * nrow(test), mean(train$y)),
#'                   ncol = nrow(test))
#'          })$pooled
#' # Example 3: per-observation scores identify the hard folds
#' out <- bayes_cv(d, "y", folds, function(train, test) {
#'   matrix(stats::rnorm(200 * nrow(test), mean(train$y)), ncol = nrow(test))
#' })
#' head(out$observations)
bayes_cv <- function(data, response, folds, predict, level = 0.95, seed = 42L) {
  if (!is.data.frame(data) || !is.character(response) || length(response)!=1L ||
      !response %in% names(data) || !is.numeric(data[[response]]) ||
      any(!is.finite(data[[response]]))) stop("Use a finite numeric response column.")
  if (!is.function(predict) || !is.list(folds) || !length(folds) ||
      length(level)!=1L || !is.finite(level) || level<=0 || level>=1 ||
      length(seed)!=1L || !is.finite(seed) || seed<0 || seed!=floor(seed) ||
      seed+length(folds)>.Machine$integer.max) stop("Invalid function, folds, level or seed.")
  valid <- function(i) is.numeric(i) && length(i)>0 && all(is.finite(i)) &&
    all(i==floor(i) & i>=1 & i<=nrow(data)) && !anyDuplicated(i)
  for (f in folds) {
    if (!is.list(f) || !valid(f$train) || !valid(f$test) ||
        length(intersect(f$train,f$test))) stop("Invalid or overlapping train and test indices.")
  }
  scores <- vector("list",length(folds))
  status <- data.frame(fold=seq_along(folds),status="OK",message="",stringsAsFactors=FALSE)
  for (nm in c("n","rmse","mae","coverage","width","crps")) status[[nm]] <- NA_real_
  for (i in seq_along(folds)) {
    f <- folds[[i]]
    ans <- tryCatch({
      set.seed(seed+i-1L)
      test <- data[f$test,,drop=FALSE]
      y <- test[[response]]
      test[[response]] <- NULL
      draws <- predict(data[f$train,,drop=FALSE],test)
      if (!is.matrix(draws) || !is.numeric(draws) || nrow(draws)<2L ||
          ncol(draws)!=length(y) || any(!is.finite(draws)))
        stop("Prediction must be a finite draws by test rows matrix.")
      a <- (1-level)/2
      q <- apply(draws,2,stats::quantile,probs=c(a,1-a),names=FALSE)
      # Sorted draws give half the mean pairwise absolute difference in O(n log n).
      n <- nrow(draws)
      crps <- vapply(seq_along(y),function(j) {
        x <- sort(draws[,j])
        mean(abs(x-y[j]))-sum((2*seq_len(n)-n-1)*x)/n^2
      },numeric(1))
      mu <- colMeans(draws)
      data.frame(fold=i,row=f$test,observed=y,mean=mu,lower=q[1,],upper=q[2,],
                 squared_error=(mu-y)^2,absolute_error=abs(mu-y),
                 covered=y>=q[1,] & y<=q[2,],width=q[2,]-q[1,],crps=crps)
    },error=function(e) e)
    if (inherits(ans,"error")) {
      status$status[i] <- "ERROR"
      status$message[i] <- conditionMessage(ans)
    } else scores[[i]] <- ans
  }
  summarize <- function(z) {
    if (!nrow(z)) return(data.frame(n=0L,rmse=NA_real_,mae=NA_real_,
                                     coverage=NA_real_,width=NA_real_,crps=NA_real_))
    data.frame(n=nrow(z),rmse=sqrt(mean(z$squared_error)),mae=mean(z$absolute_error),
               coverage=mean(z$covered),width=mean(z$width),crps=mean(z$crps))
  }
  for (i in seq_along(scores)) if (!is.null(scores[[i]]))
    status[i,names(summarize(scores[[i]]))] <- summarize(scores[[i]])
  all <- do.call(rbind,scores)
  if (is.null(all)) all <- data.frame()
  list(observations=all,folds=status,pooled=summarize(all))
}
