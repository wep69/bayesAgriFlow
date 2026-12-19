#' Backtest sequential conformal intervals
#'
#' @param object Ungrouped object from [bayes_conformal_calibrate()] using
#'   observations preceding the backtest, in chronological order.
#' @param draws Predictive draws for the backtest, with times in column order.
#' @param observed Finite numeric observations in chronological order.
#' @param time Strictly increasing finite numeric times for the backtest.
#' @param window Maximum number of past scores used for calibration.
#' @param gamma Nonnegative adaptation step, at most one. Zero uses a fixed
#'   target miscoverage rate.
#' @return Data frame with time, center, bounds, coverage, score, threshold,
#'   past sample size and miscoverage state before and after each observation.
#' @details At each time the interval is constructed from past scores only.
#'   The miscoverage state is updated by gamma times target minus observed
#'   miscoverage. States at or below zero give the whole real line and states
#'   at or above one give the empty set. Finite-sample order statistics are
#'   used within the window. Predictions must themselves be available before
#'   each observation. This retrospective function cannot verify that condition.
#'   Rolling calibration under dependence or shift has no general per-time
#'   coverage guarantee. The update follows the adaptive conformal principle
#'   of Gibbs and Candes (2021).
#' @export
#' @examples
#' # Example 1: sequential intervals with a fixed calibration state
#' set.seed(1)
#' cal <- bayes_conformal_calibrate(matrix(stats::rnorm(200 * 60), nrow = 200),
#'                                  stats::rnorm(60))
#' n <- 60
#' d <- matrix(stats::rnorm(200 * n), nrow = 200)
#' y <- stats::rnorm(n)
#' out <- bayes_conformal_online(cal, d, y, seq_len(n), window = 50,
#'                               gamma = 0)
#' mean(out$covered)
#' # Example 2: adaptation after a mean shift halfway through
#' y_shift <- stats::rnorm(n, mean = ifelse(seq_len(n) > 30, 1, 0))
#' fixed <- bayes_conformal_online(cal, d, y_shift, seq_len(n),
#'                                 window = 50, gamma = 0)
#' adapt <- bayes_conformal_online(cal, d, y_shift, seq_len(n),
#'                                 window = 50, gamma = 0.02)
#' c(fixed = mean(fixed$covered), adaptive = mean(adapt$covered))
#' # Example 3: coverage over time shows where the shift bites
#' tapply(adapt$covered, rep(c("before", "after"), each = 30), mean)
bayes_conformal_online <- function(object, draws, observed, time, window=100L,
                                    gamma=.01) {
  if (!inherits(object,"bayes_conformal") || !identical(object$grouped,FALSE) ||
      !is.numeric(object$scores) || !length(object$scores) ||
      any(!is.finite(object$scores)) || any(object$scores<0) ||
      length(object$level)!=1L || !is.finite(object$level) ||
      object$level<=0 || object$level>=1 ||
      !object$scale %in% c("sd","constant") ||
      length(object$min_scale)!=1L || !is.finite(object$min_scale) || object$min_scale<=0)
    stop("Supply a valid ungrouped conformal calibration object.")
  .check_pred_matrix(draws)
  n <- ncol(draws)
  if (!is.numeric(observed) || length(observed)!=n || any(!is.finite(observed)) ||
      !is.numeric(time) || length(time)!=n || any(!is.finite(time)) ||
      any(diff(time)<=0)) stop("Supply finite observations and strictly increasing numeric times.")
  if (!is.numeric(window) || length(window)!=1L || !is.finite(window) ||
      window<1 || window!=floor(window)) stop("Window must be a positive integer.")
  if (!is.numeric(gamma) || length(gamma)!=1L || !is.finite(gamma) ||
      gamma<0 || gamma>1) stop("Gamma must be between zero and one.")
  center <- colMeans(draws)
  scale <- .conformal_scale(draws,object$scale,object$min_scale)
  scores <- abs(observed-center)/scale
  if (any(!is.finite(scores))) stop("Nonfinite scores.")
  history <- utils::tail(unname(object$scores),window)
  target <- 1-object$level
  alpha <- target
  out <- vector("list",n)
  for (i in seq_len(n)) {
    k <- ceiling((length(history)+1)*(1-alpha))
    q <- if (alpha>=1) -Inf else if (alpha<=0 || k>length(history)) Inf else
      sort(history,partial=k)[k]
    lo <- if (q== -Inf) Inf else center[i]-q*scale[i]
    hi <- if (q== -Inf) -Inf else center[i]+q*scale[i]
    covered <- observed[i]>=lo && observed[i]<=hi
    next_alpha <- alpha+gamma*(target-as.numeric(!covered))
    out[[i]] <- data.frame(time=time[i],center=center[i],scale=scale[i],
      lower=lo,upper=hi,covered=covered,score=scores[i],threshold=q,
      n_history=length(history),alpha=alpha,alpha_next=next_alpha)
    alpha <- next_alpha
    history <- utils::tail(c(history,scores[i]),window)
  }
  do.call(rbind,out)
}
