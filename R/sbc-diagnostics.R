#' Diagnose discrete uniformity of simulation-based calibration ranks
#'
#' @param sbc Data frame returned by [bayes_sbc()] for one scalar quantity.
#' @param bins Requested number of adjacent rank bins, capped at the number
#'   of possible ranks.
#' @param simulations Number of multinomial null simulations.
#' @param level Simultaneous reference-band probability.
#' @param seed Integer seed for the Monte Carlo reference.
#' @return List with bin counts, expected counts, simulated simultaneous
#'   count bands and a Monte Carlo Pearson discrepancy p-value.
#' @details Assumes independent SBC replications and independent posterior
#'   draws within each replication. Bins may have unequal null probabilities.
#'   Bands are Monte Carlo approximations. A small p-value is a diagnostic
#'   signal and does not identify the source of a discrepancy.
#' @export
#' @examples
#' # Example 1: discrete-uniform check of SBC ranks
#' s <- bayes_sbc(function() { a <- stats::rnorm(1)
#'                             list(truth = a, data = stats::rnorm(1, a)) },
#'                function(y) stats::rnorm(100, y / 2, sqrt(0.5)),
#'                reps = 100, seed = 1)
#' bayes_sbc_check(s, simulations = 1000, seed = 1)$bins
#' # Example 2: the associated p-value, read with the histogram
#' bayes_sbc_check(s, simulations = 1000, seed = 1)$p_value
#' # Example 3: a wrong posterior is flagged by the same check
#' bad <- bayes_sbc(function() { a <- stats::rnorm(1)
#'                               list(truth = a, data = stats::rnorm(1, a)) },
#'                  function(y) stats::rnorm(100, y, 0.1),
#'                  reps = 100, seed = 1)
#' bayes_sbc_check(bad, simulations = 1000, seed = 1)$p_value
bayes_sbc_check <- function(sbc, bins=10L, simulations=5000L, level=.95, seed=42L) {
  if (!is.data.frame(sbc) || !nrow(sbc) || !all(c("rank","draws") %in% names(sbc)))
    stop("Supply nonempty SBC results with rank and draws.")
  m <- unique(sbc$draws)
  r <- sbc$rank
  if (!is.numeric(m) || length(m)!=1L || !is.finite(m) || m<2 ||
      m!=floor(m) || m>1e7 || !is.numeric(r) || any(!is.finite(r)) ||
      any(r!=floor(r) | r<0 | r>m)) stop("Invalid ranks or draw counts.")
  if (!is.numeric(bins) || length(bins)!=1L || !is.finite(bins) ||
      bins<2 || bins!=floor(bins) || bins>1000) stop("Use 2 to 1000 bins.")
  simulations <- .baf_count(simulations)
  if (simulations<100L) stop("Use at least 100 null simulations.")
  if (length(level)!=1L || !is.finite(level) || level<=0 || level>=1)
    stop("Level must be between zero and one.")
  if (!is.numeric(seed) || length(seed)!=1L || !is.finite(seed) ||
      seed<0 || seed!=floor(seed) || seed>.Machine$integer.max) stop("Invalid seed.")
  b <- min(bins,m+1)
  # Count integer ranks in each bin without enumerating all possible ranks.
  starts <- ceiling((0:b)*(m+1)/b)
  probs <- diff(starts)/(m+1)
  counts <- tabulate(pmin(b,floor(r*b/(m+1))+1L),nbins=b)
  expected <- nrow(sbc)*probs
  statistic <- sum((counts-expected)^2/expected)
  set.seed(seed)
  null <- stats::rmultinom(simulations,nrow(sbc),probs)
  deviations <- sweep(null,1,expected,"-")
  pearson <- colSums(sweep(deviations^2,1,expected,"/"))
  sd_count <- sqrt(nrow(sbc)*probs*(1-probs))
  max_z <- apply(abs(sweep(deviations,1,sd_count,"/")),2,max)
  critical <- unname(stats::quantile(max_z,level,type=1))
  table <- data.frame(rank_min=starts[-length(starts)],
                      rank_max=starts[-1]-1,probability=probs,
                      count=counts,expected=expected,
                      lower=pmax(0,ceiling(expected-critical*sd_count)),
                      upper=pmin(nrow(sbc),floor(expected+critical*sd_count)))
  list(bins=table,statistic=statistic,
       p_value=(1+sum(pearson>=statistic-1e-10))/(simulations+1),
       critical=critical,level=level,replications=nrow(sbc))
}
