# Shared helpers for the 1.5.0 estimand modules. Base R only.

.baf150_summ <- function(x, prob = 0.95) {
  a <- (1 - prob) / 2
  c(mean = mean(x), median = stats::median(x),
    lower = unname(stats::quantile(x, a)),
    upper = unname(stats::quantile(x, 1 - a)))
}

.baf150_table <- function(draws_list, prob = 0.95) {
  out <- do.call(rbind, lapply(names(draws_list), function(nm) {
    s <- .baf150_summ(draws_list[[nm]], prob)
    data.frame(estimand = nm, mean = s[["mean"]], median = s[["median"]],
               lower = s[["lower"]], upper = s[["upper"]],
               row.names = NULL, stringsAsFactors = FALSE)
  }))
  out
}

.baf150_new <- function(x, class, layer, limitations) {
  x$layer <- layer
  x$limitations <- limitations
  class(x) <- c(class, "bayes_estimand150")
  x
}

#' @export
print.bayes_estimand150 <- function(x, ...) {
  cat("<", class(x)[1], "> layer: ", x$layer, "\n", sep = "")
  if (!is.null(x$table)) print(x$table, row.names = FALSE)
  if (!is.null(x$limitations)) cat("Limitations: ", x$limitations, "\n", sep = "")
  invisible(x)
}

# Random-walk Metropolis with adaptive scale during burn-in. Base R.
.baf150_metropolis <- function(logpost, init, draws = 4000, burn = 1000,
                               seed = 1, step = 0.15) {
  set.seed(seed)
  p <- length(init)
  cur <- init
  cur_lp <- logpost(cur)
  if (!is.finite(cur_lp)) .baf_stop("Initial values have non-finite log posterior.")
  out <- matrix(NA_real_, draws, p)
  scale <- rep(step, p)
  acc <- integer(p); att <- integer(p)
  total <- draws + burn
  for (i in seq_len(total)) {
    for (j in seq_len(p)) {
      prop <- cur
      prop[j] <- cur[j] + stats::rnorm(1, 0, scale[j])
      lp <- logpost(prop)
      att[j] <- att[j] + 1L
      if (is.finite(lp) && log(stats::runif(1)) < lp - cur_lp) {
        cur <- prop; cur_lp <- lp; acc[j] <- acc[j] + 1L
      }
    }
    if (i <= burn && i %% 100 == 0) {
      rate <- acc / pmax(att, 1)
      scale <- scale * ifelse(rate > 0.5, 1.3, ifelse(rate < 0.25, 0.7, 1))
      acc <- integer(p); att <- integer(p)
    }
    if (i > burn) out[i - burn, ] <- cur
  }
  colnames(out) <- names(init)
  attr(out, "acceptance") <- mean(acc / pmax(att, 1))
  out
}
