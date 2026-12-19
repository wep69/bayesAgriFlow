# Effective native prior parameters, matching .baf_fit_native().
# The inverse-gamma scale is sigma_scale times the squared reference SD.
.baf_native_prior_values <- function(fit) {
  p <- fit$prior
  b <- fit$backend_fit
  list(
    center = p$native_center %||% mean(b$y),
    reference_sd = p$native_reference_sd %||% b$prior_calibration$response_sd,
    sigma_shape = p$sigma_shape,
    sigma_scale = p$sigma_scale * (p$native_reference_sd %||% b$prior_calibration$response_sd)^2,
    has_intercept = "(Intercept)" %in% colnames(b$X),
    fixed_center = !is.null(p$native_center),
    fixed_reference = !is.null(p$native_reference_sd)
  )
}

.baf_lights <- function(d, k, k_limit, tolerance, tr) {
  s <- d$summary
  row <- function(name, x, limit, action, low = FALSE, severe = FALSE) {
    if (is.null(x)) return(NULL)
    ok <- is.finite(x)
    value <- if (any(ok)) (if (low) min(x[ok]) else max(x[ok])) else NA_real_
    fail <- is.finite(value) && is.finite(limit) &&
      (if (low) value < limit else value > limit)
    status <- if (fail) {
      if (severe) tr("vermelho", "red") else tr("amarelo", "amber")
    } else if (!all(ok) || !is.finite(limit) || !is.finite(value) || !length(x)) {
      tr("cinza", "grey")
    } else tr("verde", "green")
    data.frame(metric = name, value = value, limit = limit, status = status,
               review = action)
  }
  do.call(rbind, list(
    row("R-hat", s[["rhat"]] %||% s[["max_rhat"]], 1.01,
        tr("Compare a mistura das cadeias e revise o modelo.", "Compare chain mixing and revise the model."), severe = TRUE),
    row("ESS bulk", s[["ess_bulk"]] %||% s[["min_ess_bulk"]], 400,
        tr("Amostra efetiva central pequena. Amplie a amostragem.", "Low central effective size. Increase sampling."), TRUE),
    row("ESS tail", s[["ess_tail"]] %||% s[["min_ess_tail"]], 400,
        tr("Revise a precis\u00e3o dos quantis extremos.", "Review tail quantile precision."), TRUE),
    row("Divergences", d$divergences, 0,
        tr("Reparametrize e examine a geometria posterior.", "Reparameterize and inspect posterior geometry."), severe = TRUE),
    row("Tree depth", d$treedepth_hits, 0, tr("Examine as trajet\u00f3rias.", "Inspect trajectories.")),
    row("E-BFMI", d$min_E_BFMI, 0.3, tr("Revise escalas e priors.", "Inspect scales and priors."), TRUE),
    row("MCSE", s[["mcse_mean"]] %||% s[["mcse_independent"]], tolerance,
        tr("Compare o erro de Monte Carlo com a precis\u00e3o exigida por par\u00e2metro.", "Compare Monte Carlo error with required precision per parameter.")),
    row("Pareto k", k, k_limit, tr("Inspecione casos influentes e refa\u00e7a a valida\u00e7\u00e3o.", "Inspect influential cases and repeat validation."))
  ))
}

#' Interpret posterior tables and prepare manuscript text
#'
#' @param fit A bayes_fit for one response.
#' @param type Table type. Evidence requires a BayesFactor fit.
#' @param factor Factor for contrasts.
#' @param rope Optional increasing finite limits enclosing zero for one effect or contrasts.
#' @param parameter Coefficient name for an effect-specific ROPE.
#' @param level Central credible mass between zero and one.
#' @param lang Portuguese or English.
#' @param notes Include explanatory notes.
#' @param pareto_k Optional Pareto diagnostics from the same model.
#' @param k_limit Upper Pareto threshold from the LOO analysis.
#' @param mcse_limit Absolute upper tolerance only for commensurate parameters.
#' @return List containing table, methods, results, notes and type.
#' @details Diagnostic extrema omit missing values but incomplete metrics cannot receive green. Limits are screening aids. The largest MCSE may mix units. Review the original parameter table. No backend is fitted by this function.
#' @export
#' @examples
#' # Example 1: plain-language summary of a native CRD fit
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                engine = "native", draws = 500, seed = 1)
#' bayes_interpret(f)$results
#' # Example 2: contrasts against a stated ROPE
#' bayes_interpret(f, "contrasts", "treatment", c(-0.2, 0.2))$results
#' # Example 3: diagnostics wording in English
#' bayes_interpret(f, "diagnostics", lang = "en")$table
bayes_interpret <- function(fit, type = c("summary", "effects", "contrasts",
                                         "diagnostics", "evidence", "variance"),
                            factor = NULL, rope = NULL, parameter = NULL,
                            level = 0.95, lang = c("pt", "en"), notes = TRUE,
                            pareto_k = NULL, k_limit = NA_real_, mcse_limit = NA_real_) {
  type <- match.arg(type)
  lang <- match.arg(lang)
  tr <- function(pt, en) if (lang == "pt") pt else en
  num <- function(x) format(signif(x, 4), trim = TRUE, decimal.mark = tr(",", "."))
  pct <- function(x) paste0(num(100 * x), "%")
  if (!inherits(fit, "bayes_fit") || length(fit$design$response) != 1L)
    stop(tr("Use um ajuste com uma resposta.", "Supply a single-response fit."))
  if (length(level) != 1L || !is.finite(level) || level <= 0 || level >= 1)
    stop(tr("Use 0 < level < 1.", "Use 0 < level < 1."))
  if (!is.null(rope) && (!type %in% c("effects", "contrasts") || !is.numeric(rope) ||
      length(rope) != 2L || !all(is.finite(rope)) || rope[1] >= 0 || rope[2] <= 0))
    stop(tr("Use uma ROPE com limites abaixo e acima de zero para efeitos ou contrastes.",
            "Supply a ROPE spanning zero for effects or contrasts."))
  e <- fit$engine
  if (e == "bayesfactor") {
    if (type == "summary") type <- "evidence"
    if (!type %in% c("diagnostics", "evidence")) stop("Use type = 'evidence'.")
  } else if (type == "evidence") stop("Use bayes_fit(..., engine = 'bayesfactor').")
  d <- bayes_diagnose(fit)
  b <- fit$backend_fit
  p <- fit$prior
  cc <- fit$compute
  native <- if (e == "native") .baf_native_prior_values(fit) else NULL
  spec <- switch(e,
    native = paste(
      sprintf(tr("Prior conjugado, multiplicadores de escala dos coeficientes e intercepto %s e %s, forma e escala da gama inversa %s e %s. Foram geradas %s amostras independentes.",
                 "Conjugate prior, coefficient and intercept scale multipliers %s and %s, inverse gamma shape and scale %s and %s. We generated %s independent draws."),
              num(p$coefficient_scale), num(p$intercept_scale), num(native$sigma_shape),
              num(native$sigma_scale), nrow(b$coefficient_draws)),
      sprintf(tr("Desvio de refer\u00eancia %s (%s).", "Reference SD %s (%s)."),
              num(native$reference_sd),
              if (native$fixed_reference) tr("fixado", "fixed") else tr("calculado da resposta", "response-based")),
      if (native$has_intercept)
        sprintf(tr("Centro do intercepto %s (%s).", "Intercept center %s (%s)."),
                num(native$center),
                if (native$fixed_center) tr("fixado", "fixed") else tr("m\u00e9dia da resposta", "response mean"))),
    bayesfactor = tr("Priors de BayesFactor::anovaBF. Semente efetiva n\u00e3o registrada.",
                     "BayesFactor::anovaBF priors. Actual seed unrecorded."),
    brms = paste("brms", cc$backend, paste(utils::capture.output(print(b$brms_prior)), collapse = " ")),
    pymc = paste("BART alpha", fit$design$model_options$bart_alpha, "beta", fit$design$model_options$bart_beta))
  methods <- paste(tr("Ajustou-se o modelo", "We fitted the model"), .baf_formula_text(b$formula),
                   paste0("(", fit$design$family, ", ", fit$design$type, ")"),
                   tr("com", "with"), "bayesAgriFlow", fit$package_version, paste0(e, "."), spec,
                   if (length(fit$backend_versions)) paste(names(fit$backend_versions),fit$backend_versions,collapse=", "),
                   if (e != "bayesfactor") paste(tr("Semente", "Seed"), fit$seed),
                   if (e %in% c("pymc", "brms")) sprintf(tr("%d cadeias, %d itera\u00e7\u00f5es de aquecimento e %d de amostragem por cadeia.",
                     "%d chains, %d warmup and %d sampling iterations per chain."), cc$chains, cc$iter_warmup, cc$iter_sampling),
                   tr("Diagn\u00f3stico computacional", "Computational diagnostic"), d$status)
  foot <- tr("Revise os diagn\u00f3sticos e a sensibilidade aos priors antes de interpretar. A causalidade depende do delineamento.",
             "Review diagnostics and prior sensitivity before interpretation. Causality depends on design.")
  if (type == "diagnostics" && e != "bayesfactor") {
    for (v in list(mcse_limit, k_limit))
      if (length(v) != 1L || (!is.na(v) && (!is.finite(v) || v <= 0))) stop("Invalid diagnostic limit.")
    tab <- .baf_lights(d, pareto_k, k_limit, mcse_limit, tr)
    results <- paste0(tab$metric, " = ", num(tab$value), " (", tab$status, ").")
    foot <- c(foot, tr("Extremos observados. Verde indica valor dentro da refer\u00eancia, amarelo pede revisao, vermelho exige investigar o ajuste e cinza indica dados ou limite incompletos. Use review se houver alerta.",
                        "Observed extremes. Green is within reference, amber warrants review, red requires investigation and grey means incomplete data or limit. Use review when alerted."),
              if (e == "native") tr("Amostras independentes dispensam R-hat e ESS.", "Independent draws need no R-hat or ESS.") else
                tr("R-hat acima de 1,01 sugere desacordo entre cadeias. ESS abaixo de 400 alerta para pouca informa\u00e7\u00e3o independente no centro ou nas caudas.",
                   "R-hat above 1.01 suggests chain disagreement. ESS below 400 warns of limited independent information in the bulk or tails."),
              tr("Compare o MCSE de cada m\u00e9dia na unidade correspondente. Pareto k avalia a estabilidade dos pesos preditivos.",
                 "Review each mean MCSE in its units. Pareto k assesses predictive weight stability."))
  } else if (e == "bayesfactor") {
    tab <- d$summary
    bf <- tab$BF
    tab$direction <- ifelse(!is.finite(bf) | bf <= 0, NA_character_,
      ifelse(bf > 1, tr("modelo", "model"), ifelse(bf < 1, tr("refer\u00eancia", "reference"), tr("empate", "tie"))))
    results <- paste(tab$model, "BF =", num(bf), tab$direction, ".")
    foot <- c(foot, tr("BF igual a 1 indica o mesmo apoio. BF de 3 ou 1/3 indica apoio relativo de tr\u00eas para um ao modelo ou a refer\u00eancia. Examine o erro num\u00e9rico e repita com outros priors. BF n\u00e3o mede o tamanho do efeito.",
                       "BF of 1 means equal support. BF of 3 or 1/3 means threefold support for model or reference. Inspect numerical error and repeat under other priors. BF does not measure effect size."))
  } else {
    contrast <- type == "contrasts"
    if (contrast && (is.null(factor) || fit$design$type == "ordinal"))
      stop(tr("Indique um fator e use resposta escalar.", "Specify a factor and use a scalar outcome."))
    if (contrast) {
      z <- bayes_contrasts(fit, factor, level = level, keep_draws = TRUE)
      dr <- do.call(cbind, attr(z, "draws"))
      tab <- z[c("contrast", "median", "lower", "upper", "pd")]
      tab$p_positive <- z$p_a_gt_b
      foot <- c(foot, tr("Diferen\u00e7as de respostas esperadas na distribuicao observada, sem efeitos de grupo.",
                          "Expected response differences over observed covariates, excluding group effects."))
    } else {
      tab <- if (type == "variance") bayes_variance_components(fit, level) else bayes_summary(fit, level)
      if (!any(is.finite(tab$median))) stop("Use bayes_predict() for function-level results.")
      if (type == "effects") {
        dr <- .baf_parameter_draws(fit)
        keep <- if (e == "native") colnames(b$coefficient_draws) else grep("^b_", names(as.data.frame(dr, optional = TRUE)), value = TRUE)
        keep <- setdiff(keep, c("(Intercept)", "b_Intercept"))
        if (!is.null(parameter)) keep <- intersect(keep, parameter)
        if (!length(keep) || (!is.null(rope) && length(keep) != 1L))
          stop(tr("Selecione um coeficiente valido com parameter.", "Select one valid coefficient using parameter."))
        dr <- dr[, keep, drop = FALSE]
        tab <- tab[match(keep, tab$parameter), , drop = FALSE]
      }
      foot <- c(foot, if (type == "variance") tr("Escala e depend\u00eancia n\u00e3o medem diferencas de tratamentos.",
                                                  "Scale and dependence do not measure treatment differences.") else
                  tr("Coeficientes seguem a escala do preditor. Com liga\u00e7\u00e3o n\u00e3o identidade, prefira contrastes na resposta.",
                     "Coefficients use the predictor scale. With nonidentity links prefer response contrasts."))
    }
    if (contrast || type == "effects") {
      y <- fit$design$data[[fit$design$response]]
      sy <- if (is.numeric(y)) stats::sd(y) else NA_real_
      if ((contrast || e == "native") && is.finite(sy) && sy > 0 && fit$design$family %in% c("gaussian","student")) {
        tab$standardized_median <- tab$median / sy
        foot <- c(foot, tr("Mediana padronizada pelo desvio observado da resposta.", "Median scaled by observed response SD."))
      }
      if (!is.null(rope)) {
        tab$p_below <- colMeans(dr < rope[1])
        tab$p_inside <- colMeans(dr >= rope[1] & dr <= rope[2])
        tab$p_above <- colMeans(dr > rope[2])
        foot <- c(foot, paste("ROPE [", num(rope[1]), ", ", num(rope[2]), "]",
                   tr("Probabilidades abaixo, dentro (inclusive) e acima.", "Probabilities below, inside (inclusive) and above.")))
      }
    }
    results <- paste0(tab[[1]], tr(" teve mediana posterior de ", " had posterior median "),
                      num(tab$median), tr(" e intervalo de credibilidade de ", " and credible interval of "),
                      pct(level), " [", num(tab$lower), ", ", num(tab$upper), "].")
    if (!is.null(tab$p_positive)) {
      results <- paste0(results, tr(" Probabilidade de valor positivo de ", " Probability of a positive value was "), pct(tab$p_positive), ".")
      foot <- c(foot, tr("pd indica a maior probabilidade entre sinais positivo e negativo. Para escalas positivas, o sinal decorre da restricao.",
                         "pd is the larger probability of either sign. Positive scale parameters have a constrained sign."))
    }
    if (!is.null(rope)) results <- paste0(results, tr(" Probabilidade de relev\u00e2ncia pr\u00e1tica fora da ROPE de ", " Probability of practical relevance outside the ROPE was "), pct(tab$p_below + tab$p_above), ".")
    foot <- c(foot, tr("lower e upper delimitam o intervalo central. mean e sd denotam m\u00e9dia e desvio posterior quando presentes.",
                       "lower and upper bound the central interval. mean and sd denote posterior mean and SD when present."))
  }
  list(table = tab, methods = methods, results = results, notes = if (isTRUE(notes)) foot else character(), type = type)
}

# Render finite numbers with the shortest decimal representation that round-trips
# to the same double. This avoids apply() coercing and rounding mixed tables.
.baf_export_text <- function(x) {
  if (is.numeric(x) && !is.object(x)) {
    return(vapply(x, function(v) {
      if (is.nan(v)) return("NaN")
      if (is.na(v)) return("NA")
      if (!is.finite(v)) return(if (v > 0) "Inf" else "-Inf")
      for (digits in seq_len(17L)) {
        s <- sprintf(paste0("%.", digits, "g"), v)
        if (identical(as.numeric(s), as.double(v))) return(s)
      }
      sprintf("%.17g", v)
    }, character(1), USE.NAMES = FALSE))
  }
  y <- as.character(x)
  y[is.na(y)] <- "NA"
  y
}

.baf_export_escape <- function(x, html) {
  # Escape each original character once, including backslashes in TeX.
  map <- if (html) c("&" = "&amp;", "<" = "&lt;", ">" = "&gt;",
                     '"' = "&quot;", "'" = "&#39;") else
    c("\\" = "\\textbackslash{}", "%" = "\\%", "$" = "\\$", "&" = "\\&",
      "#" = "\\#", "_" = "\\_", "{" = "\\{", "}" = "\\}",
      "~" = "\\textasciitilde{}", "^" = "\\textasciicircum{}")
  vapply(strsplit(enc2utf8(x), "", fixed = TRUE), function(chars) {
    take <- chars %in% names(map)
    chars[take] <- map[chars[take]]
    paste(chars, collapse = "")
  }, character(1), USE.NAMES = FALSE)
}

#' Export an interpreted table with methods, results and optional notes
#'
#' @param x Output of bayes_interpret.
#' @param file New path ending in .html, .tex, .docx (officer) or .xlsx (openxlsx).
#' @return The path invisibly. The TeX fragment requires a UTF-8 engine.
#'   Missing values are shown as NA. Numeric Excel cells remain numeric.
#' @export
#' @examples
#' # Example 1: export an interpretation table as HTML
#' f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
#'                engine = "native", draws = 500, seed = 1)
#' bayes_export_table(bayes_interpret(f), tempfile(fileext = ".html"))
#' # Example 2: LaTeX for a manuscript table
#' bayes_export_table(bayes_interpret(f), tempfile(fileext = ".tex"))
#' # Example 3: unsupported extensions fail explicitly, not silently
#' tryCatch(bayes_export_table(bayes_interpret(f),
#'                             tempfile(fileext = ".csv")),
#'          error = function(e) conditionMessage(e))
bayes_export_table <- function(x, file) {
  if (!is.data.frame(x$table) || ncol(x$table) < 1L || file.exists(file))
    stop("Use bayes_interpret() and a new path.")
  tab <- x$table
  lines <- as.character(c(x$methods, x$results, x$notes))
  lines[is.na(lines)] <- "NA"
  # Only atomic columns are produced by bayes_interpret. Reject list columns
  # rather than silently dropping structured scientific information.
  if (any(!vapply(tab, is.atomic, logical(1)))) stop("Table columns must be atomic.")
  text_tab <- as.data.frame(lapply(tab, .baf_export_text), check.names = FALSE,
                            stringsAsFactors = FALSE)
  names(text_tab) <- names(tab)
  all_text <- c(names(tab), unlist(text_tab, use.names = FALSE), lines)
  if (any(grepl("[\\x01-\\x08\\x0B\\x0C\\x0E-\\x1F]", all_text, perl = TRUE)))
    stop("Text contains unsupported control characters.")
  ext <- tolower(sub("^.*\\.", "", file))
  if (ext == "docx") {
    .baf_require("officer", "for Word export")
    doc <- officer::body_add_table(officer::read_docx(), text_tab)
    for (s in lines) doc <- officer::body_add_par(doc, s)
    print(doc, target = file)
  } else if (ext == "xlsx") {
    .baf_require("openxlsx", "for Excel export")
    wb <- openxlsx::createWorkbook()
    openxlsx::addWorksheet(wb, "Results")
    # Strip formula classes so strings are always written as literal text.
    nonfinite <- list()
    for (j in seq_along(tab)) {
      if (is.character(tab[[j]]) || is.factor(tab[[j]]))
        tab[[j]] <- as.character(tab[[j]])
      if (is.numeric(tab[[j]]) && !is.object(tab[[j]])) {
        idx <- which(is.nan(tab[[j]]) | is.infinite(tab[[j]]))
        if (length(idx)) {
          nonfinite[[as.character(j)]] <- idx
          tab[[j]][idx] <- NA_real_
        }
      }
    }
    openxlsx::writeData(wb, "Results", tab, keepNA = TRUE, na.string = "NA")
    # Excel has no numeric NaN or infinity. Preserve their meaning as text.
    for (j in names(nonfinite)) for (i in nonfinite[[j]])
      openxlsx::writeData(wb, "Results", text_tab[[as.integer(j)]][i],
                          startCol = as.integer(j), startRow = i + 1L, colNames = FALSE)
    if (length(lines))
      openxlsx::writeData(wb, "Results", lines, startRow = nrow(tab) + 3L, colNames = FALSE)
    openxlsx::saveWorkbook(wb, file)
  } else if (ext %in% c("html", "tex")) {
    html <- ext == "html"
    esc <- function(v) {
      # In TeX, raw line breaks can terminate table rows.
      if (!html) v <- gsub("[\r\n\t]+", " ", v)
      .baf_export_escape(v, html)
    }
    row <- function(v, tag = "td") {
      if (html) paste0("<tr>", paste0("<", tag, ">", esc(v), "</", tag, ">", collapse = ""), "</tr>")
      else paste0(paste(esc(v), collapse = " & "), " \\\\")
    }
    rows <- vapply(seq_len(nrow(text_tab)), function(i)
      row(unlist(text_tab[i, , drop = FALSE], use.names = FALSE)), character(1))
    writeLines(enc2utf8(c(
      if (html) '<!doctype html><html><head><meta charset="utf-8"><title>bayesAgriFlow</title><style>td,th,p{white-space:pre-wrap}</style></head><body><table>' else
        paste0("\\begin{tabular}{", strrep("l", ncol(tab)), "}"),
      row(names(tab), "th"), rows,
      if (html) "</table>" else "\\end{tabular}",
      if (length(lines)) {
        if (html) paste0("<p>", esc(lines), "</p>") else paste0(esc(lines), "\\par")
      },
      if (html) "</body></html>"
    )), file, useBytes = TRUE)
  } else stop("Use .html, .tex, .xlsx or .docx.")
  invisible(file)
}
