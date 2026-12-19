#' Summarize a prior specification
#'
#' @param prior A `bayes_prior`.
#' @return A one-row data frame.
#' @export
#' @examples
#' # Example 1
#' bayes_prior_summary(bayes_prior())
#' # Example 2
#' bayes_prior_summary(bayes_prior("skeptical"))
#' # Example 3
#' bayes_prior_summary(bayes_prior("custom", coefficient_scale = 1.5))
bayes_prior_summary <- function(prior = bayes_prior()) {
  if (!inherits(prior, "bayes_prior")) .baf_stop("'prior' must be a bayes_prior.")
  data.frame(
    strategy = prior$strategy,
    coefficient_scale = prior$coefficient_scale,
    intercept_scale = prior$intercept_scale,
    sigma_shape = prior$sigma_shape,
    sigma_scale = prior$sigma_scale,
    explicit_brms_prior = !is.null(prior$brms_prior),
    stringsAsFactors = FALSE
  )
}

#' Examine sensitivity to scientifically plausible ROPE definitions
#'
#' @param fit A `bayes_fit`.
#' @param ranges A list of numeric length-two ROPE vectors.
#' @param factor Optional treatment factor.
#' @param parameter Optional posterior parameter.
#' @return A combined data frame.
#' @export
#' @examples
#' # Example 1: three ROPE widths for treatment contrasts
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                draws = 600)
#' bayes_rope_sensitivity(
#'   f,
#'   list(c(-0.10, 0.10), c(-0.20, 0.20), c(-0.30, 0.30)),
#'   factor = "treatment"
#' )
#'
#' # Example 2: two ROPE definitions
#' bayes_rope_sensitivity(
#'   f,
#'   list(narrow = c(-0.10, 0.10), wide = c(-0.25, 0.25)),
#'   factor = "treatment"
#' )
#'
#' # Example 3: coefficient-level sensitivity
#' p <- setdiff(bayes_summary(f)$parameter, c("(Intercept)", "sigma"))[1]
#' bayes_rope_sensitivity(f, list(c(-0.1, 0.1), c(-0.2, 0.2)), parameter = p)
bayes_rope_sensitivity <- function(fit, ranges, factor = NULL, parameter = NULL) {
  if (!is.list(ranges) || !length(ranges)) .baf_stop("'ranges' must be a non-empty list of ROPE vectors.")
  labs <- names(ranges)
  if (is.null(labs)) labs <- paste0("rope_", seq_along(ranges))
  if (any(!nzchar(labs))) labs[!nzchar(labs)] <- paste0("rope_", which(!nzchar(labs)))
  ans <- lapply(seq_along(ranges), function(i) {
    z <- bayes_rope(fit, ranges[[i]], factor = factor, parameter = parameter)
    z$rope_label <- labs[i]
    z$rope_lower <- ranges[[i]][1]
    z$rope_upper <- ranges[[i]][2]
    z
  })
  do.call(rbind, ans)
}

#' Check or explicitly install CmdStan
#'
#' This function never installs CmdStan unless `install = TRUE` is explicitly
#' supplied. Installation is a local environment action, not a package-loading
#' side effect.
#'
#' @param install Logical. If `TRUE`, call `cmdstanr::install_cmdstan()`.
#' @param cores Positive number of compilation cores.
#' @param ... Additional explicit arguments passed to
#'   `cmdstanr::install_cmdstan()`.
#' @return CmdStan version information invisibly, or the install result.
#' @export
#' @examples
#' # Example 1: inspect status without installation
#' if (requireNamespace("cmdstanr", quietly = TRUE)) {
#'   bayes_setup_cmdstan()
#' }
#'
#' # Example 2: request installation explicitly
#' if (FALSE) bayes_setup_cmdstan(install = TRUE, cores = 4)
#'
#' # Example 3: pass an explicit version or installation option
#' if (FALSE) bayes_setup_cmdstan(install = TRUE, cores = 8, overwrite = FALSE)
bayes_setup_cmdstan <- function(install = FALSE, cores = 2, ...) {
  if (!requireNamespace("cmdstanr", quietly = TRUE))
    .baf_stop("Instale cmdstanr para verificar o CmdStan. / Install cmdstanr to check CmdStan. https://mc-stan.org/cmdstanr/")
  if (!is.numeric(cores) || length(cores) != 1L || !is.finite(cores) ||
      cores < 1 || cores > .Machine$integer.max || cores != floor(cores))
    .baf_stop("Use cores inteiro positivo. / Specify a positive integer for cores.")
  cores <- as.integer(cores)
  if (!is.finite(cores) || cores < 1) .baf_stop("'cores' must be a positive integer.")
  current <- tryCatch(
    list(version = as.character(cmdstanr::cmdstan_version()),
         path = cmdstanr::cmdstan_path()),
    error = function(e) list(version = NA_character_, path = NA_character_)
  )
  if (!isTRUE(install)) {
    if (!length(current$version) || anyNA(current$version)) {
      message("Configure CmdStan ou use install = TRUE para instalar. / CmdStan is not currently configured. Re-run with install = TRUE for an explicit local installation.")
    }
    return(invisible(current))
  }
  cmdstanr::install_cmdstan(cores = cores, ...)
}
