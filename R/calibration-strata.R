#' Audit predictive calibration by stratum
#'
#' @param draws Finite predictive draws, with observations in columns.
#' @param observed Finite observed values in column order.
#' @param strata Stratum identifiers, one per observation.
#' @param cluster Optional independent cluster identifiers. NULL resamples rows.
#' @param levels Distinct central predictive interval probabilities.
#' @param bootstrap Number of cluster bootstrap replicates.
#' @param confidence Percentile interval probability for coverage.
#' @param seed Nonnegative integer seed.
#' @return List with stratum summaries and bootstrap coverage replicates.
#' @details Clusters are resampled globally and may span strata. Coverage is
#'   weighted by observations within each stratum. Percentile intervals are
#'   pointwise and conditional on the supplied forecasts. No models are refitted.
#'   A stratum with fewer than two clusters has no interval. Replicates with
#'   no observations in a stratum are omitted for that stratum.
#' @export
#' @examples
#' # Example 1: coverage by treatment with site-cluster bootstrap
#' set.seed(1)
#' site <- rep(1:12, each = 4)
#' treatment <- rep(c("A", "B"), length.out = length(site))
#' y <- stats::rnorm(12)[site] + stats::rnorm(length(site))
#' draws <- matrix(stats::rnorm(200 * length(site), sd = sqrt(2)), nrow = 200)
#' a <- bayes_calibration_strata(draws, y, treatment, cluster = site,
#'                               levels = c(0.8, 0.95), bootstrap = 200,
#'                               seed = 1)
#' a$summary
#' # Example 2: without clusters, rows are treated as independent
#' bayes_calibration_strata(draws, y, treatment, levels = 0.95,
#'                          bootstrap = 200, seed = 1)$summary
#' # Example 3: overconfident forecasts fail in both strata
#' narrow <- matrix(stats::rnorm(200 * length(site), sd = 0.5), nrow = 200)
#' bayes_calibration_strata(narrow, y, treatment, cluster = site,
#'                          levels = 0.95, bootstrap = 200, seed = 1)$summary
bayes_calibration_strata <- function(draws, observed, strata, cluster=NULL,
                                     levels=c(.5,.8,.95), bootstrap=1000L,
                                     confidence=.95, seed=42L) {
  .check_pred_matrix(draws)
  n <- ncol(draws)
  if (!is.numeric(observed) || length(observed)!=n || any(!is.finite(observed)) ||
      !is.atomic(strata) || length(strata)!=n || anyNA(strata))
    stop("Supply aligned observations and nonmissing strata.")
  if (is.null(cluster)) cluster <- seq_len(n)
  if (!is.atomic(cluster) || length(cluster)!=n || anyNA(cluster))
    stop("Supply one nonmissing cluster identifier per observation.")
  if (!is.numeric(levels) || !length(levels) || any(!is.finite(levels)) ||
      any(levels<=0 | levels>=1) || anyDuplicated(levels))
    stop("Levels must be distinct probabilities between zero and one.")
  bootstrap <- .baf_count(bootstrap)
  if (bootstrap<2L || length(confidence)!=1L || !is.finite(confidence) ||
      confidence<=0 || confidence>=1) stop("Invalid bootstrap or confidence.")
  if (!is.numeric(seed) || length(seed)!=1L || !is.finite(seed) ||
      seed<0 || seed!=floor(seed) || seed>.Machine$integer.max) stop("Invalid seed.")
  strata <- as.character(strata)
  cluster <- as.character(cluster)
  clusters <- unique(cluster)
  G <- length(clusters)
  if (G<2L) stop("At least two independent clusters are required.")
  gi <- match(cluster,clusters)
  groups <- unique(strata)
  S <- length(groups); L <- length(levels)
  crps <- vapply(seq_len(n),function(j) {
    x <- sort(draws[,j]); m <- length(x)
    mean(abs(x-observed[j]))-sum((2*seq_len(m)-m-1)*x)/m^2
  },numeric(1))
  covered <- widths <- matrix(NA_real_,n,L)
  for (l in seq_len(L)) {
    p <- levels[l]
    q <- matrix(apply(draws,2,stats::quantile,probs=c((1-p)/2,(1+p)/2),
                      names=FALSE),nrow=2)
    covered[,l] <- observed>=q[1,] & observed<=q[2,]
    widths[,l] <- q[2,]-q[1,]
  }
  indices <- lapply(groups,function(g) which(strata==g))
  ng <- vapply(indices,function(i) length(unique(gi[i])),integer(1))
  set.seed(seed)
  boot <- array(NA_real_,dim=c(bootstrap,S,L),
                dimnames=list(NULL,groups,as.character(levels)))
  for (b in seq_len(bootstrap)) {
    w <- tabulate(sample.int(G,G,replace=TRUE),nbins=G)[gi]
    for (s in seq_len(S)) {
      i <- indices[[s]]
      if (sum(w[i])>0) boot[b,s,] <- colSums(covered[i,,drop=FALSE]*w[i])/sum(w[i])
    }
  }
  rows <- list()
  probs <- c((1-confidence)/2,(1+confidence)/2)
  for (s in seq_len(S)) for (l in seq_len(L)) {
    i <- indices[[s]]
    z <- boot[,s,l]; z <- z[is.finite(z)]
    ci <- if (ng[s]>=2L && length(z)>=2L) stats::quantile(z,probs,names=FALSE) else c(NA_real_,NA_real_)
    rows[[length(rows)+1L]] <- data.frame(stratum=groups[s],level=levels[l],
      n=length(i),clusters=ng[s],coverage=mean(covered[i,l]),
      width=mean(widths[i,l]),crps=mean(crps[i]),lower=ci[1],upper=ci[2],
      valid_replicates=length(z),row.names=NULL)
  }
  list(summary=do.call(rbind,rows),bootstrap=boot)
}
