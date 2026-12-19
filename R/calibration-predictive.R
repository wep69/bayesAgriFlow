#' Summarize predictive calibration on held-out observations
#'
#' @param draws Numeric matrix of predictive draws, rows are draws and columns
#'   are observations in the same order as observed.
#' @param observed Finite numeric vector of held-out observations.
#' @param levels Central interval probabilities strictly between zero and one.
#' @param seed Nonnegative integer seed for randomized ranks.
#' @param bins Number of equal-width bins for randomized ranks.
#' @return A list with per-observation diagnostics, interval summaries and a
#'   histogram table. Rank uniformity requires exchangeability of the observation
#'   and predictive draws, including independent draws or a suitable approximation.
#' @details Randomized ranks account for ties and finite ensemble size. Coverage
#'   uses empirical quantiles. Dependence between observations affects uncertainty.
#' @export
#' @examples
#' # Example 1: well-calibrated simulated forecasts
#' set.seed(1)
#' y <- stats::rnorm(40)
#' draws <- matrix(stats::rnorm(400 * 40), nrow = 400)
#' bayes_calibration(draws, y)$intervals
#' # Example 2: overconfident forecasts under-cover
#' narrow <- matrix(stats::rnorm(400 * 40, sd = 0.4), nrow = 400)
#' bayes_calibration(narrow, y)$intervals
#' # Example 3: randomized ranks expose the same failure as a histogram
#' bayes_calibration(narrow, y)$histogram
bayes_calibration <- function(draws, observed, levels=c(.5,.8,.95),
                              seed=42L, bins=10L) {
  .check_pred_matrix(draws)
  if (!is.numeric(observed) || length(observed)!=ncol(draws) ||
      any(!is.finite(observed))) stop("Supply one finite observation per column.")
  if (!is.numeric(levels) || !length(levels) || any(!is.finite(levels)) ||
      any(levels<=0 | levels>=1) || anyDuplicated(levels))
    stop("Levels must be distinct probabilities between zero and one.")
  if (length(seed)!=1L || !is.finite(seed) || seed<0 ||
      seed!=floor(seed) || seed>.Machine$integer.max) stop("Invalid seed.")
  if (length(bins)!=1L || !is.finite(bins) || bins<2 ||
      bins!=floor(bins) || bins>1000) stop("Use 2 to 1000 bins.")
  n <- nrow(draws)
  less <- colSums(sweep(draws,2,observed,"<"))
  equal <- colSums(sweep(draws,2,observed,"=="))
  set.seed(seed)
  rank <- (less+stats::runif(length(observed))*(equal+1))/(n+1)
  crps <- vapply(seq_along(observed),function(j) {
    x <- sort(draws[,j])
    mean(abs(x-observed[j]))-sum((2*seq_len(n)-n-1)*x)/n^2
  },numeric(1))
  details <- data.frame(observed=observed,mean=colMeans(draws),
                        randomized_rank=rank,crps=crps)
  intervals <- do.call(rbind,lapply(levels,function(p) {
    q <- apply(draws,2,stats::quantile,probs=c((1-p)/2,(1+p)/2),names=FALSE)
    q <- matrix(q,nrow=2L)
    data.frame(level=p,coverage=mean(observed>=q[1,] & observed<=q[2,]),
               width=mean(q[2,]-q[1,]))
  }))
  h <- graphics::hist(rank,breaks=seq(0,1,length.out=bins+1L),plot=FALSE,
                       include.lowest=TRUE)
  list(observations=details,intervals=intervals,
       histogram=data.frame(lower=utils::head(h$breaks,-1),upper=utils::tail(h$breaks,-1),
                            count=h$counts))
}

.check_pred_matrix <- function(draws) {
  if (!is.matrix(draws) || !is.numeric(draws) || nrow(draws)<2L ||
      ncol(draws)<1L || any(!is.finite(draws)))
    stop("Draws must be a finite numeric matrix with at least two rows.")
  invisible(TRUE)
}

#' Calibrate split conformal predictive intervals
#'
#' @param draws Predictive draws on a calibration set, with observations in columns.
#' @param observed Finite numeric calibration observations in column order.
#' @param level Target marginal or group-simultaneous coverage probability.
#' @param group Optional vector of calibration group identifiers. Group scores
#'   are maxima of row scores within each group.
#' @param scale Use predictive standard deviation or a constant scale of one.
#' @param min_scale Positive lower bound on the predictive standard deviation.
#' @return A calibration object for [bayes_conformal_predict()].
#' @details The model must be trained independently of calibration and test data.
#'   Coverage requires exchangeable calibration and test units. With groups,
#'   the target is simultaneous coverage of the rows of one new exchangeable
#'   group. The finite-sample order statistic can be infinite for small samples.
#' @export
#' @examples
#' # Example 1: split-conformal threshold from held-out scores
#' set.seed(1)
#' y <- stats::rnorm(60)
#' draws <- matrix(stats::rnorm(400 * 60), nrow = 400)
#' cal <- bayes_conformal_calibrate(draws, y, level = 0.9)
#' cal$threshold
#' # Example 2: constant scale instead of posterior-SD scaling
#' bayes_conformal_calibrate(draws, y, level = 0.9,
#'                           scale = "constant")$threshold
#' # Example 3: grouped scores target simultaneous coverage within a group
#' grp <- rep(1:20, each = 3)
#' bayes_conformal_calibrate(draws, y, level = 0.9, group = grp)$threshold
bayes_conformal_calibrate <- function(draws, observed, level=.9, group=NULL,
                                       scale=c("sd","constant"), min_scale=1e-8) {
  .check_pred_matrix(draws)
  if (!is.numeric(observed) || length(observed)!=ncol(draws) ||
      any(!is.finite(observed))) stop("Supply one finite observation per column.")
  if (length(level)!=1L || !is.finite(level) || level<=0 || level>=1)
    stop("Level must be strictly between zero and one.")
  if (length(min_scale)!=1L || !is.finite(min_scale) || min_scale<=0)
    stop("min_scale must be finite and positive.")
  scale <- match.arg(scale)
  s <- .conformal_scale(draws,scale,min_scale)
  scores <- abs(observed-colMeans(draws))/s
  if (any(!is.finite(scores))) stop("Nonfinite calibration scores.")
  if (!is.null(group)) {
    if (!is.atomic(group) || length(group)!=length(observed) || anyNA(group))
      stop("Supply one nonmissing group identifier per observation.")
    scores <- vapply(split(scores,as.character(group)),max,numeric(1))
  }
  n <- length(scores)
  k <- ceiling((n+1)*level)
  q <- if (k>n) Inf else sort(scores,partial=k)[k]
  structure(list(threshold=unname(q),level=level,scale=scale,min_scale=min_scale,
                 grouped=!is.null(group),n=n,rank=k,scores=scores),
            class="bayes_conformal")
}

.conformal_scale <- function(draws,scale,min_scale) {
  if (scale=="constant") return(rep(1,ncol(draws)))
  pmax(apply(draws,2,stats::sd),min_scale)
}

#' Predict split conformal intervals
#'
#' @param object Calibration object from [bayes_conformal_calibrate()].
#' @param draws Predictive draws for new observations, in columns.
#' @return Data frame with center, scale, lower and upper bounds.
#' @details The same fitted model and preprocessing used for calibration must
#'   generate these draws. Bounds may be infinite when calibration is too small.
#' @export
#' @examples
#' # Example 1: conformal intervals for new predictive draws
#' set.seed(1)
#' y <- stats::rnorm(60)
#' draws <- matrix(stats::rnorm(400 * 60), nrow = 400)
#' cal <- bayes_conformal_calibrate(draws, y, level = 0.9)
#' head(bayes_conformal_predict(cal, draws[, 1:5]))
#' # Example 2: empirical coverage on fresh exchangeable data
#' y_new <- stats::rnorm(200)
#' new_draws <- matrix(stats::rnorm(400 * 200), nrow = 400)
#' iv <- bayes_conformal_predict(cal, new_draws)
#' mean(y_new >= iv$lower & y_new <= iv$upper)
#' # Example 3: interval width adapts to the predictive scale
#' summary(iv$upper - iv$lower)
bayes_conformal_predict <- function(object, draws) {
  if (!inherits(object,"bayes_conformal") || length(object$threshold)!=1L ||
      is.na(object$threshold) || object$threshold<0)
    stop("Supply a valid conformal calibration object.")
  .check_pred_matrix(draws)
  center <- colMeans(draws)
  s <- .conformal_scale(draws,object$scale,object$min_scale)
  data.frame(center=center,scale=s,lower=center-object$threshold*s,
             upper=center+object$threshold*s)
}
