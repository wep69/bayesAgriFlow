#' Run simulation-based calibration through the native fitting engine
#'
#' @param design Gaussian fixed-design object. Its predictor values are held fixed.
#' @param prior Prior with explicit native_center and native_reference_sd.
#' @param parameters Names of model-matrix coefficients or ".sigma".
#'   NULL selects all coefficients and residual standard deviation.
#' @param reps Number of independent prior simulations.
#' @param draws Posterior draws per fit.
#' @param seed Nonnegative integer seed.
#' @return Long data frame with one row per replication and parameter.
#'   Split by parameter before passing to [bayes_sbc_check()].
#' @details The response in the supplied design is replaced by simulated data.
#'   Fixed prior location and reference scale are required to avoid using the
#'   simulated response to define its own prior. Supports the native Gaussian
#'   fixed-design types used by prior predictive simulation. This checks the
#'   native computation under its assumed model, not field-data adequacy.
#' @export
#' @examples
#' # Example 1: SBC of the native engine under a fixed prior
#' d <- data.frame(dose = seq(-1, 1, length.out = 20), yield = rep(0, 20))
#' prior <- bayes_prior(native_center = 0, native_reference_sd = 1)
#' s <- bayes_sbc_native(bayes_regression(d, "yield", "dose"), prior,
#'                       reps = 30, draws = 99, seed = 1)
#' head(s)
#' # Example 2: check the slope ranks against the uniform reference
#' bayes_sbc_check(subset(s, parameter == "dose"),
#'                 simulations = 500, seed = 1)$bins
#' # Example 3: a blocked design keeps its structure during simulation
#' rcbd <- bayes_teaching_data("rcbd")
#' s2 <- bayes_sbc_native(
#'   bayes_rcbd(rcbd, "yield", "cultivar", "block"), prior,
#'   reps = 10, draws = 99, seed = 1)
#' unique(s2$parameter)
bayes_sbc_native <- function(design, prior, parameters=NULL, reps=100L,
                             draws=500L, seed=42L) {
  supported <- c("crd","rcbd","latin_square","factorial","regression",
                 "polynomial","ancova","qual_quant","rsm","rsm_pseudo")
  if (!inherits(design,"bayes_design") || !design$type %in% supported ||
      design$family!="gaussian" || !is.null(design$roles$residual_group))
    stop("Use a supported Gaussian fixed design.")
  if (!inherits(prior,"bayes_prior") || is.null(prior$native_center) ||
      is.null(prior$native_reference_sd))
    stop("Specify fixed native_center and native_reference_sd in the prior.")
  reps <- .baf_count(reps)
  draws <- .baf_count(draws)
  if (draws<2L) stop("Use at least two posterior draws.")
  if (!is.numeric(seed) || length(seed)!=1L || !is.finite(seed) ||
      seed<0 || seed!=floor(seed) || seed>.Machine$integer.max) stop("Invalid seed.")
  f <- .baf_design_formula(design,hierarchical=FALSE)
  mf <- stats::model.frame(f,data=design$data,na.action=stats::na.fail)
  X <- stats::model.matrix(stats::terms(mf),mf)
  cn <- colnames(X)
  if (".sigma" %in% cn) stop("Coefficient name .sigma is reserved.")
  available <- c(cn,".sigma")
  if (is.null(parameters)) parameters <- available
  if (!is.character(parameters) || !length(parameters) || anyNA(parameters) ||
      anyDuplicated(parameters) || !all(parameters %in% available))
    stop("Select unique coefficient names or .sigma.")
  scales <- rep(prior$coefficient_scale,ncol(X))
  scales[cn=="(Intercept)"] <- prior$intercept_scale
  mu <- rep(0,ncol(X))
  mu[cn=="(Intercept)"] <- prior$native_center
  set.seed(seed)
  seeds <- matrix(sample.int(.Machine$integer.max,2*as.double(reps),replace=TRUE),
                  nrow=reps,ncol=2)
  out <- vector("list",reps)
  for (i in seq_len(reps)) {
    set.seed(seeds[i,1])
    sigma <- sqrt(1/stats::rgamma(1,shape=prior$sigma_shape,
                       rate=prior$sigma_scale*prior$native_reference_sd^2))
    beta <- mu+sigma*scales*stats::rnorm(ncol(X))
    names(beta) <- cn
    truth <- c(beta,".sigma"=sigma)
    d <- design
    d$data[[d$response]] <- drop(X%*%beta)+stats::rnorm(nrow(X),sd=sigma)
    fit <- bayes_fit(d,engine="native",prior=prior,draws=draws,seed=seeds[i,2])
    samples <- cbind(fit$backend_fit$coefficient_draws,
                     ".sigma"=fit$backend_fit$sigma_draws)
    out[[i]] <- do.call(rbind,lapply(parameters,function(p) {
      x <- samples[,p]; t <- unname(truth[p])
      q <- stats::quantile(x,c(.025,.975),names=FALSE)
      data.frame(replication=i,parameter=p,truth=t,estimate=mean(x),draws=draws,
        rank=sum(x<t)+sample.int(1L+sum(x==t),1L)-1L,
        covered95=t>=q[1] && t<=q[2])
    }))
  }
  do.call(rbind,out)
}
