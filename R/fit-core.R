.baf_random_terms <- function(design) {
  z <- design$roles
  rs <- design$random_structure$random_slopes %||% list()
  nested <- design$random_structure$nested %||% list()
  terms <- character()
  covered <- character()

  if (length(rs)) {
    for (g in names(rs)) {
      slope <- paste(rs[[g]], collapse = " + ")
      terms <- c(terms, paste0("(1 + ", slope, " | ", g, ")"))
      covered <- c(covered, g)
    }
  }

  groups <- unique(c(z$group, z$crossed))
  groups <- groups[!is.na(groups) & nzchar(groups)]
  for (g in setdiff(groups, covered)) terms <- c(terms, paste0("(1|", g, ")"))

  if (length(nested)) {
    for (chain in nested) terms <- c(terms, paste0("(1|", paste(chain, collapse = "/"), ")"))
  }
  unique(terms)
}

.baf_design_formula <- function(design, hierarchical = FALSE) {
  r <- design$response
  z <- design$roles

  if (design$type == "crd") return(stats::reformulate(z$treatment, response = r))
  if (design$type == "rcbd") {
    if (hierarchical) return(stats::as.formula(paste0(r, " ~ ", z$treatment, " + (1|", z$block, ")")))
    return(stats::reformulate(c(z$treatment, z$block), response = r))
  }
  if (design$type == "latin_square") {
    return(stats::reformulate(c(z$treatment, z$row, z$column), response = r))
  }
  if (design$type == "factorial") {
    interaction_term <- paste(z$factors, collapse = "*")
    rhs <- interaction_term
    if (!is.null(z$block)) {
      rhs <- if (hierarchical) paste0(interaction_term, " + (1|", z$block, ")") else
        paste(interaction_term, z$block, sep = " + ")
    }
    return(stats::as.formula(paste(r, "~", rhs)))
  }
  if (design$type == "split_plot") {
    if (!hierarchical) .baf_stop("Split-plot models require the hierarchical formula path.")
    rhs <- paste0(z$whole_plot, "*", z$subplot,
                  " + (1|", z$block, ")",
                  " + (1|", z$whole_plot_id, ")")
    return(stats::as.formula(paste(r, "~", rhs)))
  }
  if (design$type == "regression") return(stats::reformulate(z$quantitative, response = r))
  if (design$type == "polynomial") {
    x <- z$quantitative; degree <- design$model_options$degree
    terms <- x
    if (degree >= 2L) terms <- c(terms, paste0("I(", x, "^2)"))
    if (degree >= 3L) terms <- c(terms, paste0("I(", x, "^3)"))
    return(stats::as.formula(paste(r, "~", paste(terms, collapse = " + "))))
  }
  if (design$type == "ancova") {
    rhs <- if (isTRUE(design$model_options$ancova_interaction))
      paste0(z$treatment, "*", z$covariate) else paste(z$treatment, z$covariate, sep = " + ")
    if (!is.null(z$block)) rhs <- if (hierarchical) paste0(rhs, " + (1|", z$block, ")") else paste(rhs, z$block, sep = " + ")
    return(stats::as.formula(paste(r, "~", rhs)))
  }
  if (design$type == "qual_quant") {
    rhs <- paste0(z$treatment, "*", z$quantitative)
    if (!is.null(z$block)) rhs <- if (hierarchical) paste0(rhs, " + (1|", z$block, ")") else paste(rhs, z$block, sep = " + ")
    return(stats::as.formula(paste(r, "~", rhs)))
  }
  if (design$type %in% c("rsm", "rsm_pseudo")) {
    rhs <- design$model_options$fixed_rhs %||% "1"
    return(stats::as.formula(paste(r, "~", rhs)))
  }
  if (design$type == "smooth") {
    x <- z$quantitative
    k <- design$model_options$smooth_k %||% 10L
    bs <- design$model_options$smooth_basis %||% "tp"
    by <- design$model_options$smooth_by
    sm <- if (is.null(by)) {
      paste0("s(", x, ", k = ", k, ", bs = \"", bs, "\")")
    } else {
      paste0(by, " + s(", x, ", by = ", by, ", k = ", k, ", bs = \"", bs, "\")")
    }
    if (hierarchical) {
      re <- .baf_random_terms(design)
      if (length(re)) sm <- paste(c(sm, re), collapse = " + ")
    }
    return(stats::as.formula(paste(r, "~", sm)))
  }
  if (design$type == "gp") {
    px <- z$fixed
    args <- paste(px, collapse = ", ")
    cov <- design$model_options$gp_cov %||% "exp_quad"
    k <- design$model_options$gp_k
    iso <- if (isTRUE(design$model_options$gp_iso %||% TRUE)) "TRUE" else "FALSE"
    scale <- if (isTRUE(design$model_options$gp_scale %||% TRUE)) "TRUE" else "FALSE"
    by <- design$model_options$gp_by
    extra <- paste0(", cov = \"", cov, "\", iso = ", iso, ", scale = ", scale)
    if (!is.null(k) && is.finite(k)) extra <- paste0(extra, ", k = ", as.integer(k))
    if (!is.null(by)) extra <- paste0(extra, ", by = ", by)
    gpterm <- paste0("gp(", args, extra, ")")
    if (!is.null(by)) gpterm <- paste(by, gpterm, sep = " + ")
    if (hierarchical) {
      re <- .baf_random_terms(design)
      if (length(re)) gpterm <- paste(c(gpterm, re), collapse = " + ")
    }
    return(stats::as.formula(paste(r, "~", gpterm)))
  }
  if (design$type == "spatiotemporal") {
    rhs <- design$model_options$fixed_rhs %||% "1"
    z <- design$roles
    xy <- paste(c(z$x_coord, z$y_coord), collapse = ", ")
    extra <- paste0(", cov = \"", design$model_options$spatial_cov %||% "exp_quad", "\", scale = ", if (isTRUE(design$model_options$spatial_scale)) "TRUE" else "FALSE")
    if (!is.null(design$model_options$spatial_k)) extra <- paste0(extra, ", k = ", as.integer(design$model_options$spatial_k))
    rhs <- paste(rhs, paste0("gp(", xy, extra, ")"), sep = " + ")
    temporal <- design$model_options$temporal %||% "ar1"
    if (temporal == "ar1") rhs <- paste(rhs, paste0("ar(time = ", z$time_index %||% z$time, ", gr = ", z$subject, ", p = 1)"), sep = " + ")
    if (temporal == "factor") rhs <- paste(rhs, paste0("factor(", z$time, ")"), sep = " + ")
    if (temporal == "linear") rhs <- paste(rhs, z$time, sep = " + ")
    if (hierarchical) rhs <- .baf_rhs_with_random(design, rhs)
    return(stats::as.formula(paste(r, "~", rhs)))
  }
  if (design$type == "remote_sensing") {
    rhs <- design$model_options$fixed_rhs %||% "1"
    z <- design$roles
    if (isTRUE(design$model_options$spatial)) {
      xy <- paste(c(z$x_coord, z$y_coord), collapse = ", ")
      extra <- paste0(", cov = \"", design$model_options$spatial_cov %||% "exp_quad", "\", scale = ", if (isTRUE(design$model_options$spatial_scale)) "TRUE" else "FALSE")
      if (!is.null(design$model_options$spatial_k)) extra <- paste0(extra, ", k = ", as.integer(design$model_options$spatial_k))
      rhs <- paste(rhs, paste0("gp(", xy, extra, ")"), sep = " + ")
    }
    temporal <- design$model_options$temporal %||% "none"
    if (temporal == "ar1") rhs <- paste(rhs, paste0("ar(time = ", z$time_index %||% z$time, ", gr = ", z$subject, ", p = 1)"), sep = " + ")
    if (temporal == "factor") rhs <- paste(rhs, paste0("factor(", z$time, ")"), sep = " + ")
    if (temporal == "linear") rhs <- paste(rhs, z$time, sep = " + ")
    if (hierarchical) {
      re <- .baf_random_terms(design)
      if (length(re)) rhs <- paste(c(rhs, re), collapse = " + ")
    }
    return(stats::as.formula(paste(r, "~", rhs)))
  }
  if (design$type == "spatial") {
    rhs <- design$model_options$fixed_rhs %||% "1"
    xy <- paste(c(z$x_coord, z$y_coord), collapse = ", ")
    extra <- paste0(", cov = \"", design$model_options$spatial_cov %||% "exp_quad", "\", scale = ", if (isTRUE(design$model_options$spatial_scale)) "TRUE" else "FALSE")
    if (!is.null(design$model_options$spatial_k)) extra <- paste0(extra, ", k = ", as.integer(design$model_options$spatial_k))
    rhs <- paste(rhs, paste0("gp(", xy, extra, ")"), sep = " + ")
    if (hierarchical) rhs <- .baf_rhs_with_random(design, rhs)
    return(stats::as.formula(paste(r, "~", rhs)))
  }
  if (design$type == "gxe") {
    g <- z$genotype; e <- z$environment; b <- z$block
    opt <- design$model_options; fixed <- character(); random <- character()
    if (opt$genotype_effect == "fixed") fixed <- c(fixed, g) else random <- c(random, paste0("(1|", g, ")"))
    if (opt$environment_effect == "fixed") fixed <- c(fixed, e) else random <- c(random, paste0("(1|", e, ")"))
    if (opt$interaction_effect == "fixed") fixed <- c(fixed, paste0(g, ":", e)) else random <- c(random, paste0("(1|", g, ":", e, ")"))
    if (!is.null(b)) random <- c(random, paste0("(1|", e, ":", b, ")"))
    rhs <- paste(c(if (length(fixed)) fixed else "1", random), collapse = " + ")
    return(stats::as.formula(paste(r, "~", rhs)))
  }
  if (design$type %in% c("ordinal", "mixture", "distributional", "censored")) {
    rhs <- .baf_rhs_with_random(design)
    return(stats::as.formula(paste(r, "~", rhs)))
  }
  if (design$type == "bart") {
    return(stats::reformulate(z$fixed, response = r))
  }
  if (design$type == "nonlinear") {
    .baf_stop("Nonlinear brms models use the dedicated nonlinear formula compiler.")
  }
  if (design$type == "split_split") {
    if (!hierarchical) .baf_stop("Split-split-plot models require the hierarchical formula path.")
    rhs <- paste0(z$whole_plot, "*", z$subplot, "*", z$subsubplot,
                  " + (1|", z$block, ")",
                  " + (1|", z$whole_plot_id, ")",
                  " + (1|", z$subplot_id, ")")
    return(stats::as.formula(paste(r, "~", rhs)))
  }
  if (design$type == "strip_plot") {
    if (!hierarchical) .baf_stop("Strip-plot models require the hierarchical formula path.")
    rhs <- paste0(z$strip_row, "*", z$strip_column,
                  " + (1|", z$block, ")",
                  " + (1|", z$strip_row_id, ")",
                  " + (1|", z$strip_column_id, ")")
    return(stats::as.formula(paste(r, "~", rhs)))
  }
  if (design$type %in% c("mixed", "repeated", "glmm")) {
    rhs <- design$model_options$fixed_rhs %||% "1"
    if (hierarchical) {
      re <- .baf_random_terms(design)
      if (length(re)) rhs <- paste(c(rhs, re), collapse = " + ")
      if (design$type %in% c("repeated", "spatiotemporal", "remote_sensing") && identical(design$model_options$correlation %||% design$model_options$temporal, "ar1")) {
        rhs <- paste0(rhs, " + ar(time = ", z$time, ", gr = ", z$subject,
                      ", p = ", design$model_options$ar_order, ")")
      }
    }
    if (!is.null(z$exposure)) rhs <- paste0(rhs, " + offset(log(", z$exposure, "))")
    lhs <- r
    if (design$family == "binomial") lhs <- paste0(r, " | trials(", z$trials, ")")
    return(stats::as.formula(paste(lhs, "~", rhs)))
  }
  .baf_stop("Unknown design type.")
}

.baf_fit_native <- function(design, prior, draws, seed) {
  unsupported <- c("split_plot", "mixed", "repeated", "split_split", "strip_plot", "glmm",
                   "nonlinear", "smooth", "gp", "bart")
  if (design$type %in% unsupported || design$family != "gaussian" || !is.null(design$roles$residual_group)) {
    .baf_stop("This design or family is not supported by the native engine; it fits Gaussian fixed-design teaching models only.")
  }
  f <- .baf_design_formula(design, hierarchical = FALSE)
  mf <- stats::model.frame(f, data = design$data, na.action = stats::na.fail)
  y <- stats::model.response(mf)
  X <- stats::model.matrix(stats::terms(mf), mf)
  n <- nrow(X); p <- ncol(X)
  sy <- .baf_make_response_sd(y)

  scales <- rep(prior$coefficient_scale, p)
  m0 <- rep(0, p)
  if ("(Intercept)" %in% colnames(X)) {
    scales[colnames(X) == "(Intercept)"] <- prior$intercept_scale
    m0[colnames(X) == "(Intercept)"] <- prior$native_center %||% mean(y)
  }
  V0i <- diag(1 / (scales^2), p)
  XtX <- crossprod(X)
  Vn <- solve(V0i + XtX)
  # Center first to avoid subtracting large, nearly equal sums of squares.
  centered <- y - drop(X %*% m0)
  delta <- drop(Vn %*% crossprod(X, centered))
  mn <- m0 + delta
  an <- prior$sigma_shape + n / 2
  bn <- prior$sigma_scale * (prior$native_reference_sd %||% sy)^2 +
    0.5 * (sum((centered - X %*% delta)^2) + sum((delta / scales)^2))

  set.seed(seed)
  sigma2 <- 1 / stats::rgamma(draws, shape = an, rate = bn)
  Z <- .baf_draw_mvn(draws, rep(0, p), Vn)
  beta <- sweep(Z, 1, sqrt(sigma2), "*")
  beta <- sweep(beta, 2, mn, "+")
  colnames(beta) <- colnames(X)

  list(
    formula = f,
    family = "gaussian",
    model_frame = mf,
    X = X,
    y = y,
    coefficient_draws = beta,
    sigma_draws = sqrt(sigma2),
    posterior = list(mn = mn, Vn = Vn, an = an, bn = bn),
    prior_calibration = list(
      note = paste(
        "The native teaching engine uses conjugate scale-aware regularizing priors.",
        "Use brms with explicit scientific priors for confirmatory hierarchical or",
        "non-Gaussian analyses."
      ),
      response_sd = sy
    ),
    contrasts = attr(X, "contrasts")
  )
}

.baf_single_brms_family <- function(fam, link = NULL, threshold = NULL) {
  .baf_require("brms", "to construct the response family")
  if (fam == "gaussian") return(stats::gaussian(link = link %||% "identity"))
  if (fam == "student") return(brms::student(link = link %||% "identity"))
  if (fam == "bernoulli") return(brms::bernoulli(link = link %||% "logit"))
  if (fam == "binomial") return(stats::binomial(link = link %||% "logit"))
  if (fam == "poisson") return(stats::poisson(link = link %||% "log"))
  if (fam == "negbinomial") return(brms::negbinomial(link = link %||% "log"))
  if (fam == "gamma") return(stats::Gamma(link = link %||% "log"))
  if (fam == "lognormal") return(brms::lognormal(link = link %||% "identity"))
  if (fam == "beta") return(brms::Beta(link = link %||% "logit"))
  if (fam == "weibull") return(brms::weibull(link = link %||% "log"))
  if (fam == "skew_normal") return(brms::skew_normal(link = link %||% "identity"))
  if (fam == "cumulative") return(brms::cumulative(link = link %||% "logit", threshold = threshold %||% "flexible"))
  if (fam == "cratio") return(brms::cratio(link = link %||% "logit", threshold = threshold %||% "flexible"))
  if (fam == "sratio") return(brms::sratio(link = link %||% "logit", threshold = threshold %||% "flexible"))
  if (fam == "acat") return(brms::acat(link = link %||% "logit", threshold = threshold %||% "flexible"))
  if (fam == "zero_inflated_poisson") return(brms::zero_inflated_poisson(link = link %||% "log"))
  if (fam == "zero_inflated_negbinomial") return(brms::zero_inflated_negbinomial(link = link %||% "log"))
  if (fam == "hurdle_poisson") return(brms::hurdle_poisson(link = link %||% "log"))
  if (fam == "hurdle_negbinomial") return(brms::hurdle_negbinomial(link = link %||% "log"))
  if (fam == "hurdle_gamma") return(brms::hurdle_gamma(link = link %||% "log"))
  if (fam == "beta_binomial") return(brms::beta_binomial(link = link %||% "logit"))
  if (fam == "dirichlet_multinomial") return(brms::dirichlet_multinomial(link = link %||% "logit"))
  if (fam == "zero_one_inflated_beta") return(brms::zero_one_inflated_beta(link = link %||% "logit"))
  .baf_stop("Unsupported brms family: ", fam)
}

.baf_brms_family <- function(design) {
  .baf_require("brms", "to construct the response family")
  if (design$type == "multivariate") {
    return(lapply(design$model_options$families, function(f) .baf_single_brms_family(f)))
  }
  if (design$type == "remote_sensing" && length(design$roles$measurement_predictors)) {
    return(c(list(.baf_single_brms_family(design$family, design$link)),
             replicate(length(design$roles$measurement_predictors), stats::gaussian(), simplify = FALSE)))
  }
  if (design$type == "measurement_error") {
    return(list(.baf_single_brms_family(design$family, design$link), stats::gaussian()))
  }
  if (design$type == "missing") {
    return(c(list(.baf_single_brms_family(design$family, design$link)),
             replicate(length(design$roles$impute), stats::gaussian(), simplify = FALSE)))
  }
  if (design$type == "mixture") {
    args <- as.list(design$model_options$mixture_components)
    if (!is.null(design$model_options$mixture_order)) args$order <- design$model_options$mixture_order
    return(do.call(brms::mixture, args))
  }
  .baf_single_brms_family(design$family %||% "gaussian", design$link,
                          design$model_options$threshold %||% NULL)
}

.baf_default_brms_prior <- function(design, prior) {
  .baf_require("brms", "to construct Stan priors")
  if (!is.null(prior$brms_prior)) return(prior$brms_prior)
  if (design$type == "nonlinear") return(.baf_nonlinear_brms_prior(design, prior))
  if (design$type == "multivariate") {
    # Empty brmsprior seed keeps the accumulated object in class 'brmsprior'
    # (c(NULL, prior) would silently degrade to a plain list).
    out <- brms::empty_prior()
    for (i in seq_along(design$response)) {
      resp <- design$response[i]; fam_i <- design$model_options$families[i]
      # brms strips non-alphanumeric characters from multivariate response
      # labels; priors must use the cleaned name.
      resp_clean <- gsub("[^a-zA-Z0-9]", "", as.character(resp))
      sy_i <- .baf_make_response_sd(design$data[[resp]]); ym_i <- mean(design$data[[resp]], na.rm=TRUE)
      if (fam_i %in% c("gaussian","student")) {
        out <- c(out, brms::set_prior(sprintf("normal(0, %.10g)", prior$coefficient_scale*sy_i), class="b", resp=resp_clean),
                 brms::set_prior(sprintf("normal(%.10g, %.10g)", ym_i, prior$intercept_scale*sy_i), class="Intercept", resp=resp_clean),
                 brms::set_prior(sprintf("student_t(3, 0, %.10g)", sy_i), class="sigma", resp=resp_clean))
      } else {
        out <- c(out, brms::set_prior("normal(0, 1.5)", class="b", resp=resp_clean),
                 brms::set_prior("normal(0, 2.5)", class="Intercept", resp=resp_clean))
      }
    }
    return(out)
  }
  if (design$type %in% c("measurement_error", "missing")) {
    main <- design$response; sy_m <- .baf_make_response_sd(design$data[[main]]); ym_m <- mean(design$data[[main]], na.rm=TRUE)
    out <- c(brms::set_prior(sprintf("normal(0, %.10g)", prior$coefficient_scale*sy_m), class="b", resp=main),
             brms::set_prior(sprintf("normal(%.10g, %.10g)", ym_m, prior$intercept_scale*sy_m), class="Intercept", resp=main),
             brms::set_prior(sprintf("student_t(3, 0, %.10g)", sy_m), class="sigma", resp=main))
    aux <- if (design$type == "measurement_error") design$roles$measured_predictor else design$roles$impute
    for (v in aux) {
      sy_v <- .baf_make_response_sd(design$data[[v]]); ym_v <- mean(design$data[[v]], na.rm=TRUE)
      # brms strips non-alphanumeric characters from mi() submodel response
      # labels (e.g. soil_n -> soiln); priors must use the cleaned name.
      # Fixed during local runtime validation 2026-08-25.
      v_resp <- gsub("[^a-zA-Z0-9]", "", as.character(v))
      out <- c(out, brms::set_prior(sprintf("normal(0, %.10g)", 2.5*sy_v), class="b", resp=v_resp),
               brms::set_prior(sprintf("normal(%.10g, %.10g)", ym_v, 5*sy_v), class="Intercept", resp=v_resp),
               brms::set_prior(sprintf("student_t(3, 0, %.10g)", sy_v), class="sigma", resp=v_resp))
    }
    return(out)
  }
  if (design$type == "remote_sensing" && length(design$roles$measurement_predictors)) {
    main <- design$response
    main_resp <- gsub("[^a-zA-Z0-9]", "", as.character(main))
    sy_m <- .baf_make_response_sd(design$data[[main]])
    ym_m <- mean(design$data[[main]], na.rm = TRUE)
    out <- c(
      brms::set_prior(sprintf("normal(0, %.10g)", prior$coefficient_scale * sy_m), class = "b", resp = main_resp),
      brms::set_prior(sprintf("normal(%.10g, %.10g)", ym_m, prior$intercept_scale * sy_m), class = "Intercept", resp = main_resp),
      brms::set_prior(sprintf("student_t(3, 0, %.10g)", sy_m), class = "sigma", resp = main_resp)
    )
    for (v in design$roles$measurement_predictors) {
      sy_v <- .baf_make_response_sd(design$data[[v]])
      ym_v <- mean(design$data[[v]], na.rm = TRUE)
      v_resp <- gsub("[^a-zA-Z0-9]", "", as.character(v))
      out <- c(out,
        brms::set_prior(sprintf("normal(%.10g, %.10g)", ym_v, 5 * sy_v), class = "Intercept", resp = v_resp),
        brms::set_prior(sprintf("student_t(3, 0, %.10g)", sy_v), class = "sigma", resp = v_resp)
      )
    }
    if (length(design$roles$group)) out <- c(out, brms::set_prior(sprintf("student_t(3, 0, %.10g)", sy_m), class = "sd", resp = main_resp))
    if (isTRUE(design$model_options$spatial)) out <- c(out, brms::set_prior(sprintf("student_t(3, 0, %.10g)", sy_m), class = "sdgp", resp = main_resp))
    if ((design$model_options$temporal %||% "none") == "ar1") out <- c(out, brms::set_prior("normal(0, 0.5)", class = "ar", resp = main_resp))
    return(out)
  }
  if (design$type == "ordinal") {
    return(c(brms::set_prior("normal(0, 1.5)", class="b"),
             brms::set_prior("student_t(3, 0, 2.5)", class="Intercept")))
  }
  if (design$type == "mixture") {
    y <- design$data[[design$response]]; sy0 <- .baf_make_response_sd(y); qs <- stats::quantile(y, probs=seq(0.2,0.8,length.out=length(design$model_options$mixture_components)), names=FALSE)
    # Empty brmsprior seed keeps the accumulated object in class 'brmsprior'.
    out <- brms::empty_prior()
    for (i in seq_along(qs)) {
      dp_i <- paste0("mu", i)
      out <- c(out, brms::set_prior(sprintf("normal(%.10g, %.10g)", qs[i], 2*sy0), class="Intercept", dpar=dp_i),
               # Component-specific coefficient priors: a bare class="b" prior
               # matches no parameter in mixture models.
               brms::set_prior("normal(0, 1.5)", class="b", dpar=dp_i))
    }
    return(out)
  }
  fam <- design$family %||% "gaussian"
  y <- design$data[[design$response]]
  sy <- .baf_make_response_sd(y)
  ym <- mean(y, na.rm = TRUE)
  # When sigma carries its own linear predictor (distributional models), the
  # residual-scale prior must target dpar="sigma"; class="sigma" would not
  # correspond to any model parameter.
  # Fixed during local runtime validation 2026-08-25.
  has_dist_sigma <- !is.null(design$model_options$distributional_rhs)

  # In gp/smooth designs every predictor enters through a GP or spline term,
  # so no population-level class="b" parameters exist; a b prior would not
  # correspond to any model parameter.
  # Fixed during local runtime validation 2026-08-25.
  smooth_only <- identical(design$type, "gp") || identical(design$type, "smooth")

  if (fam == "gaussian") {
    out <- c(
      brms::set_prior(sprintf("normal(%.10g, %.10g)", ym, prior$intercept_scale * sy), class = "Intercept")
    )
    if (!smooth_only) out <- c(brms::set_prior(sprintf("normal(0, %.10g)", prior$coefficient_scale * sy), class = "b"), out)
    if (is.null(design$roles$residual_group) && !has_dist_sigma) {
      out <- c(out, brms::set_prior(sprintf("student_t(3, 0, %.10g)", sy), class = "sigma"))
    } else {
      out <- c(out,
        brms::set_prior(sprintf("normal(%.10g, 1)", log(sy)), class = "Intercept", dpar = "sigma"),
        brms::set_prior("normal(0, 0.5)", class = "b", dpar = "sigma")
      )
    }
  } else if (fam == "student") {
    out <- c(
      brms::set_prior(sprintf("normal(%.10g, %.10g)", ym, prior$intercept_scale * sy), class = "Intercept")
    )
    if (!smooth_only) out <- c(brms::set_prior(sprintf("normal(0, %.10g)", prior$coefficient_scale * sy), class = "b"), out)
    if (is.null(design$roles$residual_group) && !has_dist_sigma) {
      out <- c(out, brms::set_prior(sprintf("student_t(3, 0, %.10g)", sy), class = "sigma"))
    } else {
      out <- c(out,
        brms::set_prior(sprintf("normal(%.10g, 1)", log(sy)), class = "Intercept", dpar = "sigma"),
        brms::set_prior("normal(0, 0.5)", class = "b", dpar = "sigma")
      )
    }
    out <- c(out, brms::set_prior("gamma(2, 0.1)", class = "nu"))
  } else {
    out <- c(
      brms::set_prior("normal(0, 1.5)", class = "b"),
      brms::set_prior("normal(0, 2.5)", class = "Intercept")
    )
    if (fam == "negbinomial") out <- c(out, brms::set_prior("gamma(2, 0.1)", class = "shape"))
    if (fam == "gamma") out <- c(out, brms::set_prior("gamma(2, 0.1)", class = "shape"))
    if (fam == "beta") out <- c(out, brms::set_prior("gamma(2, 0.1)", class = "phi"))
    if (fam == "lognormal") out <- c(out, brms::set_prior("student_t(3, 0, 1)", class = "sigma"))
    if (fam == "weibull") out <- c(out, brms::set_prior("gamma(2, 0.1)", class = "shape"))
  }

  has_group <- design$type %in% c("rcbd", "split_plot", "mixed", "repeated",
                                    "split_split", "strip_plot", "glmm", "spatial", "spatiotemporal", "remote_sensing", "gxe",
                                    "measurement_error", "missing", "censored", "ordinal",
                                    "mixture", "distributional") ||
    (design$type == "factorial" && !is.null(design$roles$block)) ||
    length(.baf_random_terms(design)) > 0L
  # Design-specific group terms are compiled directly in the formula.
  direct_group <- design$type %in% c("rcbd", "split_plot", "split_split", "strip_plot") ||
    (design$type == "factorial" && !is.null(design$roles$block))
  if (has_group && (direct_group || length(.baf_random_terms(design)) > 0L)) {
    sd_scale <- if (fam %in% c("gaussian", "student")) sy else 1.5
    out <- c(out, brms::set_prior(sprintf("student_t(3, 0, %.10g)", sd_scale), class = "sd"))
  }
  if (design$type %in% c("repeated", "spatiotemporal", "remote_sensing") && identical(design$model_options$correlation %||% design$model_options$temporal, "ar1")) {
    out <- c(out, brms::set_prior("normal(0, 0.5)", class = "ar"))
  }
  if (design$type == "smooth") {
    out <- c(out, brms::set_prior(sprintf("student_t(3, 0, %.10g)", if (fam %in% c("gaussian", "student")) sy else 1.5), class = "sds"))
  }
  if (identical(design$type, "gp") || (design$type %in% c("spatial", "spatiotemporal", "remote_sensing") && isTRUE(design$model_options$spatial))) {
    out <- c(out, brms::set_prior(sprintf("student_t(3, 0, %.10g)", if (fam %in% c("gaussian", "student")) sy else 1.5), class = "sdgp"))
  }
  out
}

.baf_brms_formula <- function(design) {
  .baf_require("brms", "to construct the multilevel formula")
  if (design$type == "nonlinear") return(.baf_nonlinear_brms_formula(design))
  if (design$type == "multivariate") {
    rhs <- .baf_rhs_with_random(design)
    forms <- lapply(design$response, function(resp) brms::bf(stats::as.formula(paste(resp, "~", rhs))))
    ans <- Reduce(`+`, forms)
    return(ans + brms::set_rescor(isTRUE(design$model_options$rescor)))
  }
  if (design$type == "remote_sensing" && length(design$roles$measurement_predictors)) {
    rhs <- .baf_formula_text(.baf_design_formula(design, hierarchical = TRUE))
    rhs <- trimws(sub("^[^~]+~", "", rhs))
    for (x in design$roles$measurement_predictors) rhs <- .baf_replace_variable_term(rhs, x, paste0("mi(", x, ")"))
    forms <- list(brms::bf(stats::as.formula(paste(design$response, "~", rhs))))
    for (x in design$roles$measurement_predictors) {
      sdv <- unname(design$roles$measurement_sd[x])
      aux <- design$model_options$measurement_aux_rhs[[x]] %||% "1"
      forms[[length(forms) + 1L]] <- brms::bf(stats::as.formula(paste0(x, " | mi(sdy = ", sdv, ") ~ ", aux)))
    }
    ans <- Reduce(`+`, forms)
    return(ans + brms::set_rescor(FALSE))
  }
  if (design$type == "measurement_error") {
    x <- design$roles$measured_predictor; sdv <- design$roles$measurement_sd
    rhs <- .baf_rhs_with_random(design)
    rhs <- .baf_replace_variable_term(rhs, x, paste0("mi(", x, ")"))
    f1 <- brms::bf(stats::as.formula(paste(design$response, "~", rhs)))
    f2 <- brms::bf(stats::as.formula(paste0(x, " | mi(sdy = ", sdv, ") ~ ", design$model_options$auxiliary_rhs)))
    return(f1 + f2 + brms::set_rescor(FALSE))
  }
  if (design$type == "missing") {
    rhs <- .baf_rhs_with_random(design)
    for (x in design$roles$impute) rhs <- .baf_replace_variable_term(rhs, x, paste0("mi(", x, ")"))
    lhs <- if (isTRUE(design$model_options$impute_response)) paste0(design$response, " | mi()") else design$response
    forms <- list(brms::bf(stats::as.formula(paste(lhs, "~", rhs))))
    for (x in design$roles$impute) forms[[length(forms)+1L]] <- brms::bf(stats::as.formula(paste0(x, " | mi() ~ ", design$model_options$imputation_rhs[[x]])))
    ans <- Reduce(`+`, forms)
    return(ans + brms::set_rescor(FALSE))
  }
  if (design$type == "censored") {
    z <- design$roles; rhs <- .baf_rhs_with_random(design)
    cterm <- if (is.null(z$censor_upper)) paste0("cens(", z$censor, ")") else paste0("cens(", z$censor, ", ", z$censor_upper, ")")
    return(brms::bf(stats::as.formula(paste0(design$response, " | ", cterm, " ~ ", rhs))))
  }
  if (design$type == "distributional") {
    f <- .baf_design_formula(design, hierarchical=TRUE)
    args <- list(f)
    for (dp in names(design$model_options$distributional_rhs)) args[[length(args)+1L]] <- stats::as.formula(paste(dp, "~", design$model_options$distributional_rhs[[dp]]))
    return(do.call(brms::bf, args))
  }
  f <- .baf_design_formula(design, hierarchical = TRUE)
  if (!is.null(design$roles$residual_group)) {
    sf <- stats::as.formula(paste("sigma ~", design$roles$residual_group))
    return(brms::bf(f, sf))
  }
  f
}

.baf_fit_brms <- function(design, prior, compute, sample_prior = FALSE, ...) {
  .baf_require("brms", "for engine = 'brms'")
  if (compute$backend == "pymc") .baf_stop("A brms fit requires compute backend 'cmdstanr' or 'rstan', not 'pymc'.")
  if (compute$backend == "cmdstanr") {
    .baf_require("cmdstanr", "for backend = 'cmdstanr'")
    ok <- tryCatch({ cmdstanr::cmdstan_version(); TRUE }, error = function(e) FALSE)
    if (!ok) .baf_stop("CmdStan is not configured. Install/configure CmdStan before fitting.")
  } else {
    .baf_require("rstan", "for backend = 'rstan'")
    if (compute$threads_per_chain > 1L) {
      .baf_stop("Within-chain threading is exposed through the cmdstanr backend.")
    }
  }

  f <- .baf_brms_formula(design)
  pri <- .baf_default_brms_prior(design, prior)
  fam <- .baf_brms_family(design)

  thread_arg <- NULL
  if (compute$backend == "cmdstanr" && compute$threads_per_chain > 1L) {
    thread_arg <- brms::threading(
      threads = compute$threads_per_chain,
      static = identical(compute$reproducibility, "strict")
    )
  }

  sp <- sample_prior
  if (isTRUE(sp)) sp <- "yes"
  if (identical(sp, FALSE)) sp <- "no"
  if (!sp %in% c("no", "yes", "only")) .baf_stop("'sample_prior' must be FALSE, TRUE, 'yes', or 'only'.")

  args <- list(
    formula = f,
    data = design$data,
    family = fam,
    prior = pri,
    chains = compute$chains,
    cores = compute$parallel_chains,
    iter = compute$iter_warmup + compute$iter_sampling,
    warmup = compute$iter_warmup,
    seed = compute$seed,
    backend = compute$backend,
    control = list(adapt_delta = compute$adapt_delta, max_treedepth = compute$max_treedepth),
    save_pars = brms::save_pars(all = TRUE),
    sample_prior = sp,
    refresh = 0
  )
  if (!is.null(thread_arg)) args$threads <- thread_arg
  args <- c(args, list(...))
  fit <- do.call(brms::brm, args)
  list(formula = f, fit = fit, family = design$family, brms_prior = pri)
}

.baf_fit_bayesfactor <- function(design) {
  .baf_require("BayesFactor", "for engine = 'bayesfactor'")
  allowed <- c("crd", "rcbd", "latin_square", "factorial")
  if (!design$type %in% allowed || design$family != "gaussian") {
    .baf_stop("The BayesFactor adapter is limited to compatible Gaussian ANOVA-like designs in version 1.3.0.")
  }
  f <- .baf_design_formula(design, hierarchical = FALSE)
  random <- character()
  if (design$type == "rcbd") random <- design$roles$block
  if (design$type == "latin_square") random <- c(design$roles$row, design$roles$column)
  if (design$type == "factorial" && !is.null(design$roles$block)) random <- design$roles$block
  bf <- if (length(random)) BayesFactor::anovaBF(f, data = design$data, whichRandom = random) else
    BayesFactor::anovaBF(f, data = design$data)
  list(formula = f, fit = bf, random_terms = random, family = "gaussian")
}

#' Fit a Bayesian experimental model
#'
#' @param design A `bayes_design`.
#' @param engine `"auto"`, `"native"`, `"bayesfactor"`, `"brms"`, or `"pymc"`.
#' @param prior A `bayes_prior`.
#' @param compute A `bayes_compute` object for Stan-based fits.
#' @param draws Posterior draws for the native engine.
#' @param seed Random seed for the native engine.
#' @param sample_prior Prior-sampling mode passed to the brms path.
#' @param ... Additional arguments passed to `brms::brm()` when applicable.
#' @return A `bayes_fit`.
#' @export
#' @examples
#' # Example 1: CRD with the native teaching engine
#' des <- bayes_crd(bayes_teaching_data("crd"), "yield", "treatment")
#' fit <- bayes_fit(des, engine = "native", draws = 500)
#' bayes_summary(fit)
#'
#' # Example 2: mixed model is routed to brms
#' des2 <- bayes_mixed(bayes_teaching_data("mixed"), "yield", ~ nitrogen,
#'                     group = "block", random_slopes = list(block = "nitrogen"))
#' bayes_plan(des2)
#'
#' # Example 3: negative-binomial GLMM plan
#' des3 <- bayes_glmm(bayes_teaching_data("glmm_count"), "insects",
#'                    ~ treatment, "block", family = "negbinomial")
#' bayes_plan(des3)
bayes_fit <- function(design, engine = c("auto", "native", "bayesfactor", "brms", "pymc"),
                      prior = bayes_prior(), compute = NULL,
                      draws = 4000, seed = 20260824, sample_prior = FALSE, ...) {
  if (!inherits(design, "bayes_design")) .baf_stop("'design' must be a bayes_design.")
  if (!inherits(prior, "bayes_prior")) .baf_stop("'prior' must be a bayes_prior.")
  engine <- match.arg(engine)
  plan <- bayes_plan(design, engine = engine)
  engine <- plan$chosen_engine
  if (is.null(compute)) compute <- bayes_compute(backend = if (engine == "pymc") "pymc" else "cmdstanr")
  if (!inherits(compute, "bayes_compute")) .baf_stop("'compute' must be NULL or a bayes_compute.")
  if (engine == "pymc" && compute$backend != "pymc") .baf_stop("Use bayes_compute(backend = 'pymc') for a PyMC fit.")

  if (plan$audit$checks$missing_response > 0L && !(design$type == "missing" && isTRUE(design$model_options$impute_response))) {
    .baf_stop("Missing response values require bayes_missing(..., impute_response = TRUE) or another explicit missing-data workflow.")
  }
  strict_designs <- c("split_plot", "repeated", "split_split", "strip_plot",
                      "nonlinear", "smooth", "gp", "bart", "spatial", "spatiotemporal", "remote_sensing", "gxe",
                      "multivariate", "measurement_error", "missing", "censored",
                      "ordinal", "mixture", "distributional", "rsm", "rsm_pseudo")
  if (design$type %in% strict_designs && length(plan$audit$failures)) {
    .baf_stop("Design audit flagged structural problems: ", paste(plan$audit$failures, collapse = ", "))
  }

  started <- Sys.time()
  back <- switch(engine,
    native = .baf_fit_native(design, prior, as.integer(draws), seed),
    bayesfactor = .baf_fit_bayesfactor(design),
    brms = .baf_fit_brms(design, prior, compute, sample_prior = sample_prior, ...),
    pymc = .baf_fit_pymc(design, prior, compute, ...)
  )
  out <- list(
    design = design,
    plan = plan,
    prior = prior,
    compute = compute,
    engine = engine,
    backend_fit = back,
    seed = if (engine == "native") seed else compute$seed,
    started = started,
    finished = Sys.time(),
    package_version = as.character(utils::packageVersion("bayesAgriFlow")),
    backend_versions = vapply(switch(engine, native = character(),
      brms = c("brms", compute$backend), pymc = "reticulate", bayesfactor = "BayesFactor"),
      function(pkg) as.character(utils::packageVersion(pkg)), character(1))
  )
  class(out) <- "bayes_fit"
  out
}

#' @export
print.bayes_fit <- function(x, ...) {
  cat("<bayes_fit>\n")
  cat("  Design: ", x$design$design_label, "\n", sep = "")
  cat("  Family: ", .baf_family_label(x$design$family %||% "gaussian"), "\n", sep = "")
  cat("  Engine: ", x$engine, "\n", sep = "")
  cat("  Formula: ", .baf_formula_text(x$backend_fit$formula), "\n", sep = "")
  if (x$engine == "native") cat("  Posterior draws: ", nrow(x$backend_fit$coefficient_draws), "\n", sep = "")
  if (x$engine == "brms") {
    cat("  Backend: ", x$compute$backend, "\n", sep = "")
    cat("  Chains: ", x$compute$chains, "\n", sep = "")
  }
  if (x$engine == "pymc") {
    cat("  Backend: pymc", "\n", sep = "")
    cat("  Chains: ", x$compute$chains, "\n", sep = "")
  }
  invisible(x)
}

#' Run the integrated Bayesian workflow
#'
#' @param design A `bayes_design`.
#' @param engine Engine passed to `bayes_fit`.
#' @param prior Prior specification.
#' @param compute Computation specification.
#' @param contrast_factor Optional factor for immediate posterior contrasts.
#' @param rope Optional ROPE in scientific contrast units.
#' @param meaningful Optional meaningful-effect threshold.
#' @param ... Passed to `bayes_fit`.
#' @return A `bayes_analysis`.
#' @export
#' @examples
#' # Example 1: CRD end-to-end
#' a1 <- bayes_analyze(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                     contrast_factor = "treatment", rope = c(-0.2, 0.2), draws = 500)
#' a1
#'
#' # Example 2: quantitative model
#' a2 <- bayes_analyze(bayes_polynomial(bayes_teaching_data("dose"), "yield", "nitrogen", 2),
#'                     draws = 500)
#' a2$summary
#'
#' # Example 3: mixed-model workflow after local brms fitting
#' if (FALSE) {
#'   des3 <- bayes_mixed(bayes_teaching_data("mixed"), "yield", ~ nitrogen,
#'                       group = "block", random_slopes = list(block = "nitrogen"))
#'   a3 <- bayes_analyze(des3, engine = "brms")
#' }
bayes_analyze <- function(design, engine = "auto", prior = bayes_prior(),
                          compute = NULL, contrast_factor = NULL,
                          rope = NULL, meaningful = NULL, ...) {
  fit <- bayes_fit(design, engine = engine, prior = prior, compute = compute, ...)
  con <- NULL
  if (!is.null(contrast_factor) && fit$engine != "bayesfactor") {
    con <- bayes_contrasts(fit, factor = contrast_factor, rope = rope, meaningful = meaningful)
  }
  out <- list(
    design = design,
    audit = bayes_design_audit(design),
    fit = fit,
    summary = bayes_summary(fit),
    contrasts = con,
    diagnostics = bayes_diagnose(fit)
  )
  class(out) <- "bayes_analysis"
  out
}

#' @export
print.bayes_analysis <- function(x, ...) {
  cat("<bayes_analysis>\n")
  cat("  Design: ", x$design$design_label, "\n", sep = "")
  cat("  Family: ", .baf_family_label(x$design$family %||% "gaussian"), "\n", sep = "")
  cat("  Engine: ", x$fit$engine, "\n", sep = "")
  cat("  Design audit: ", x$audit$status, "\n", sep = "")
  cat("  Diagnostic status: ", x$diagnostics$status, "\n", sep = "")
  if (!is.null(x$contrasts)) cat("  Pairwise contrasts: ", nrow(x$contrasts), "\n", sep = "")
  invisible(x)
}
