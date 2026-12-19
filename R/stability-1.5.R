#' Declare a multi-environment trial (MET) design
#'
#' @param data Data frame.
#' @param genotype Genotype column name.
#' @param environment Environment column name.
#' @param response Response column name.
#' @return A `bayes_met_design`.
#' @export
#' @examples
#' # Example 1: 8 genotypes x 6 environments
#' d <- bayes_teaching_data("met")
#' bayes_design_met(d, "genotype", "environment", "yield")
#'
#' # Example 2: cell means only (one rep) still declared
#' bayes_design_met(aggregate(yield ~ genotype + environment, d, mean),
#'                  "genotype", "environment", "yield")
#'
#' # Example 3: missing cell is flagged
#' try(bayes_design_met(d[!(d$genotype == "G1" &
#'                          d$environment == "E1"), ],
#'                      "genotype", "environment", "yield"))
bayes_design_met <- function(data, genotype, environment, response) {
  cols <- c(genotype, environment, response)
  if (!all(cols %in% names(data))) .baf_stop("Design columns not found in 'data'.")
  tab <- table(data[[genotype]], data[[environment]])
  if (any(tab == 0))
    .baf_stop("Empty genotype x environment cells; AMMI indices here require a complete table.")
  out <- list(data = data, genotype = genotype,
              environment = environment, response = response)
  .baf150_new(out, "bayes_met_design", "estimation",
    paste("Complete two-way table required. Factor-analytic models",
          "with environmental covariates and prediction in untested",
          "environments are a later line, not this module."))
}

#' AMMI fit as posterior draws of cell means (base R)
#'
#' Fits the two-way model and draws cell means from their asymptotic
#' posterior (normal approximation with estimated residual variance),
#' so stability indices inherit uncertainty. This replaces the
#' ammiBayes orchestration route, whose compiled dependencies did not
#' install in the validation environment; the estimand layer below
#' also accepts draws from any external AMMI/GxE fit.
#'
#' @param design A `bayes_met_design`.
#' @param draws Posterior draws.
#' @param seed Seed.
#' @return A `bayes_ammi_fit` with cell-mean draws (draws x genotypes
#'   x environments array stored as a list of matrices).
#' @export
#' @examples
#' # Example 1: AMMI draws for the teaching MET
#' d <- bayes_teaching_data("met")
#' fit <- bayes_fit_ammi(bayes_design_met(d, "genotype", "environment",
#'                                        "yield"), draws = 1000)
#' bayes_estimand_stability(fit)
#'
#' # Example 2: selection decision, top-3 probability
#' bayes_decide_select(fit, top_q = 3)
#'
#' # Example 3: fewer axes retained
#' bayes_estimand_stability(fit, axes = 1)
bayes_fit_ammi <- function(design, draws = 2000, seed = 1) {
  if (!inherits(design, "bayes_met_design"))
    .baf_stop("'design' must be a bayes_met_design.")
  d <- design$data
  d$.g <- factor(d[[design$genotype]]); d$.e <- factor(d[[design$environment]])
  fit <- stats::lm(stats::as.formula(paste(design$response, "~ .g * .e")),
                   data = d)
  cells <- expand.grid(.g = levels(d$.g), .e = levels(d$.e))
  X <- stats::model.matrix(~ .g * .e, data = cells)
  beta <- stats::coef(fit); V <- stats::vcov(fit)
  ok <- !is.na(beta)
  set.seed(seed)
  # Residual variance uncertainty via scaled inverse chi-square approx
  dfree <- stats::df.residual(fit); s2 <- summary(fit)$sigma^2
  scale_draws <- sqrt(dfree * s2 / stats::rchisq(draws, dfree)) /
    summary(fit)$sigma
  Z <- .baf_draw_mvn(draws, rep(0, sum(ok)), V[ok, ok, drop = FALSE])
  beta_draws <- sweep(Z, 1, scale_draws, "*")
  beta_draws <- sweep(beta_draws, 2, beta[ok], "+")
  cell_draws <- beta_draws %*% t(X[, ok, drop = FALSE])
  G <- nlevels(d$.g); E <- nlevels(d$.e)
  mats <- lapply(seq_len(draws), function(i)
    matrix(cell_draws[i, ], nrow = G, ncol = E,
           dimnames = list(levels(d$.g), levels(d$.e))))
  out <- list(cell_draws = mats, design = design,
              genotypes = levels(d$.g), environments = levels(d$.e))
  .baf150_new(out, "bayes_ammi_fit", "estimation",
    paste("Normal-approximation posterior for cell means; axis",
          "rotation/sign is not identified, so indices use absolute",
          "scores (WAAS family), never signed IPCA interpretation",
          "across draws."))
}

.baf150_waas_one <- function(M, axes) {
  # M: genotype x environment cell means
  grand <- mean(M)
  g_eff <- rowMeans(M) - grand
  inter <- M - grand - outer(g_eff, colMeans(M) - grand, "+")
  sv <- svd(inter)
  k <- min(axes, length(sv$d))
  scores <- abs(sv$u[, seq_len(k), drop = FALSE] %*%
                diag(sv$d[seq_len(k)], k))
  w <- sv$d[seq_len(k)]^2 / sum(sv$d[seq_len(k)]^2)
  waas <- as.numeric(scores %*% w)
  list(waas = waas, mean_yield = rowMeans(M),
       sm = sqrt(rowSums(inter^2) / ncol(M)))
}

#' Stability estimands: B-WAAS, B-WAASY and SM
#'
#' Posterior versions of the WAAS family (Nascimento et al., 2025):
#' B-WAAS is the variance-weighted absolute AMMI score (lower = more
#' stable), SM is the root-mean-square interaction, and B-WAASY
#' combines standardised yield and stability with declared weights.
#'
#' @param fit A `bayes_ammi_fit`.
#' @param axes Number of AMMI axes retained.
#' @param weight_yield Weight of yield in B-WAASY (0-100 scale split).
#' @param prob Interval probability.
#' @return A `bayes_estimand150` object, one row per genotype/index.
#' @export
#' @examples
#' # Example 1: stability table
#' d <- bayes_teaching_data("met")
#' fit <- bayes_fit_ammi(bayes_design_met(d, "genotype", "environment",
#'                                        "yield"), draws = 1000)
#' bayes_estimand_stability(fit)
#'
#' # Example 2: yield-heavy B-WAASY
#' bayes_estimand_stability(fit, weight_yield = 80)
#'
#' # Example 3: one axis only (limitation case: underfits interaction)
#' bayes_estimand_stability(fit, axes = 1)
bayes_estimand_stability <- function(fit, axes = 2, weight_yield = 50,
                                     prob = 0.95) {
  if (!inherits(fit, "bayes_ammi_fit"))
    .baf_stop("'fit' must be a bayes_ammi_fit.")
  G <- length(fit$genotypes)
  waas <- matrix(NA_real_, length(fit$cell_draws), G)
  sm <- waas; my <- waas
  for (i in seq_along(fit$cell_draws)) {
    r <- .baf150_waas_one(fit$cell_draws[[i]], axes)
    waas[i, ] <- r$waas; sm[i, ] <- r$sm; my[i, ] <- r$mean_yield
  }
  rescale <- function(v) {
    rng <- range(v); if (diff(rng) == 0) return(rep(50, length(v)))
    100 * (v - rng[1]) / diff(rng)
  }
  waasy <- matrix(NA_real_, nrow(waas), G)
  for (i in seq_len(nrow(waas))) {
    y_s <- rescale(my[i, ])                 # higher yield = higher
    w_s <- 100 - rescale(waas[i, ])         # lower WAAS = higher
    waasy[i, ] <- (weight_yield * y_s + (100 - weight_yield) * w_s) / 100
  }
  draws_list <- list()
  for (g in seq_len(G)) {
    draws_list[[paste0(fit$genotypes[g], ": B-WAAS")]] <- waas[, g]
    draws_list[[paste0(fit$genotypes[g], ": SM")]] <- sm[, g]
    draws_list[[paste0(fit$genotypes[g], ": B-WAASY")]] <- waasy[, g]
    draws_list[[paste0(fit$genotypes[g], ": mean yield")]] <- my[, g]
  }
  out <- list(table = .baf150_table(draws_list, prob),
              waasy_draws = waasy, genotypes = fit$genotypes)
  .baf150_new(out, "bayes_stability_estimand", "estimation",
    paste("B-WAASY weights are a breeder decision, not estimated;",
          "report weight_yield. Indices summarise the tested",
          "environments only."))
}

#' Genotype selection decision: P(top-q) under B-WAASY
#'
#' @param fit A `bayes_ammi_fit`.
#' @param top_q Size of the selected set.
#' @param weight_yield B-WAASY yield weight.
#' @return A `bayes_estimand150` object with selection probabilities.
#' @export
#' @examples
#' # Example 1: probability of being in the top 3
#' d <- bayes_teaching_data("met")
#' fit <- bayes_fit_ammi(bayes_design_met(d, "genotype", "environment",
#'                                        "yield"), draws = 1000)
#' bayes_decide_select(fit, top_q = 3)
#'
#' # Example 2: single winner probability
#' bayes_decide_select(fit, top_q = 1)
#'
#' # Example 3: stability-heavy selection
#' bayes_decide_select(fit, top_q = 3, weight_yield = 20)
bayes_decide_select <- function(fit, top_q = 3, weight_yield = 50) {
  est <- bayes_estimand_stability(fit, weight_yield = weight_yield)
  W <- est$waasy_draws
  ranks <- t(apply(-W, 1, rank, ties.method = "min"))
  p_top <- colMeans(ranks <= top_q)
  tab <- data.frame(genotype = fit$genotypes, p_top_q = p_top,
                    expected_rank = colMeans(ranks),
                    stringsAsFactors = FALSE)
  tab <- tab[order(-tab$p_top_q), ]
  out <- list(table = tab, top_q = top_q)
  .baf150_new(out, "bayes_select_decision", "decision",
    paste("Selection probability inherits the B-WAASY weight choice;",
          "it is not a probability of superiority in a new",
          "environment."))
}
