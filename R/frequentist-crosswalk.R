#' Frequentist crosswalk for teaching
#'
#' Fits a conventional frequentist model to the same teaching structure when a
#' reasonably direct comparator is available. The frequentist result is never
#' used to select, calibrate, or validate the Bayesian conclusion.
#'
#' @param fit A `bayes_fit`.
#' @return A list containing a conventional model, a summary object when
#'   available, and an explicit statement of the crosswalk's limitations.
#' @export
#' @examples
#' # Example 1: CRD ANOVA crosswalk
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"), draws = 500)
#' bayes_compare_frequentist(f)$anova
#'
#' # Example 2: split-plot error-stratum crosswalk
#' if (FALSE) bayes_compare_frequentist(split_plot_fit)
#'
#' # Example 3: mixed-model crosswalk when lme4 is installed
#' if (FALSE) bayes_compare_frequentist(mixed_fit)
bayes_compare_frequentist <- function(fit) {
  if (!inherits(fit, "bayes_fit")) .baf_stop("'fit' must be a bayes_fit.")
  des <- fit$design
  z <- des$roles
  warning_text <- paste(
    "This frequentist analysis is a pedagogical crosswalk only.",
    "It does not determine the Bayesian model, prior, evidence, or conclusion."
  )

  if (des$type %in% c("spatial", "spatiotemporal", "remote_sensing", "gxe", "multivariate", "measurement_error", "missing", "censored", "ordinal", "mixture", "distributional")) {
    return(list(model = NULL, anova = NULL,
                role = "No single automatically matched frequentist comparator is supplied for this complex model.",
                warning = paste(warning_text, "A comparator should reproduce the same likelihood, dependency, missingness/censoring, and distributional structure before numerical results are contrasted.")))
  }

  if (des$type == "split_plot") {
    f <- stats::as.formula(paste0(des$response, " ~ ", z$whole_plot, "*", z$subplot,
                                  " + Error(", z$block, "/", z$whole_plot, ")"))
    mod <- stats::aov(f, data = des$data)
    return(list(model = mod, anova = summary(mod), role = "Classical split-plot error-stratum crosswalk.",
                warning = warning_text))
  }

  if (des$type == "split_split") {
    f <- stats::as.formula(paste0(des$response, " ~ ", z$whole_plot, "*", z$subplot, "*", z$subsubplot,
                                  " + Error(", z$block, "/", z$whole_plot, "/", z$subplot, ")"))
    mod <- stats::aov(f, data = des$data)
    return(list(model = mod, anova = summary(mod), role = "Balanced classical split-split-plot error-stratum crosswalk.",
                warning = warning_text))
  }

  if (des$type %in% c("mixed", "repeated", "strip_plot")) {
    if (!requireNamespace("lme4", quietly = TRUE)) {
      return(list(model = NULL, anova = NULL,
                  role = "Mixed-model crosswalk requires optional package lme4.",
                  warning = paste(warning_text, "Install lme4 to fit the comparator.")))
    }
    if (!is.null(z$residual_group) || (des$type == "repeated" && des$model_options$correlation != "none")) {
      extra <- paste(
        "The lme4 comparator does not reproduce the Bayesian heterogeneous-sigma or residual AR(1) structure.",
        "Use nlme or another explicitly matched frequentist model for a closer comparison."
      )
    } else extra <- NULL
    des_cross <- des
    if (des$type == "repeated") des_cross$model_options$correlation <- "none"
    f <- .baf_design_formula(des_cross, hierarchical = TRUE)
    mod <- lme4::lmer(f, data = des$data, REML = TRUE)
    return(list(model = mod, anova = stats::anova(mod), role = "Linear mixed-model crosswalk.",
                warning = paste(c(warning_text, extra), collapse = " ")))
  }

  if (des$type == "glmm") {
    if (!requireNamespace("lme4", quietly = TRUE)) {
      return(list(model = NULL, anova = NULL,
                  role = "GLMM crosswalk requires optional package lme4.",
                  warning = paste(warning_text, "Install lme4 to fit the comparator.")))
    }
    f <- .baf_design_formula(des, hierarchical = TRUE)
    fam <- des$family
    if (fam == "binomial") {
      rhs <- paste(deparse(f[[3]], width.cutoff = 500L), collapse = "")
      lhs <- paste0("cbind(", des$response, ", ", z$trials, " - ", des$response, ")")
      f <- stats::as.formula(paste(lhs, "~", rhs))
      mod <- lme4::glmer(f, data = des$data, family = stats::binomial())
    } else if (fam == "bernoulli") {
      mod <- lme4::glmer(f, data = des$data, family = stats::binomial())
    } else if (fam == "poisson") {
      mod <- lme4::glmer(f, data = des$data, family = stats::poisson())
    } else if (fam == "negbinomial") {
      mod <- lme4::glmer.nb(f, data = des$data)
    } else if (fam == "gamma") {
      mod <- lme4::glmer(f, data = des$data, family = stats::Gamma(link = des$link %||% "log"))
    } else if (fam == "lognormal") {
      rhs <- paste(deparse(f[[3]], width.cutoff = 500L), collapse = "")
      fl <- stats::as.formula(paste0("log(", des$response, ") ~ ", rhs))
      mod <- lme4::lmer(fl, data = des$data, REML = TRUE)
    } else {
      return(list(model = NULL, anova = NULL,
                  role = "No direct lme4 Beta mixed-model crosswalk is supplied.",
                  warning = warning_text))
    }
    return(list(model = mod, anova = stats::anova(mod), role = "Generalized mixed-model crosswalk.",
                warning = warning_text))
  }

  f <- .baf_design_formula(des, hierarchical = FALSE)
  if (des$family == "gaussian") {
    mod <- stats::lm(f, data = des$data)
    an <- stats::anova(mod)
  } else {
    fam <- switch(des$family,
      bernoulli = stats::binomial(), binomial = stats::binomial(),
      poisson = stats::poisson(), gamma = stats::Gamma(link = "log"),
      NULL)
    if (is.null(fam)) {
      return(list(model = NULL, anova = NULL, role = "No base-R comparator for this family.", warning = warning_text))
    }
    mod <- stats::glm(f, data = des$data, family = fam)
    an <- stats::anova(mod, test = "Chisq")
  }
  list(model = mod, anova = an, role = "Pedagogical frequentist crosswalk.", warning = warning_text)
}
