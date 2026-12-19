.baf_guide_text <- function(x) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(trimws(x)))
    .baf_stop("Informe um termo de busca. / Supply one nonempty search term.")
  chartr("\u00e1\u00e0\u00e3\u00e2\u00e9\u00ea\u00ed\u00f3\u00f4\u00f5\u00fa\u00e7", "aaaaeeiooouc", tolower(trimws(x)))
}

#' Find a task in the learning path
#' 
#' Search common Portuguese and English agricultural questions by keyword. Multiple matches are possible.
#' 
#' @param query One phrase such as dose or compare cultivars.
#' @param lang Portuguese (pt) or English (en) for guide text.
#' @return A data frame with tasks, function names and vignette identifiers.
#' @export
#' @examples
#' # Example 1: find the count-data route in Portuguese
#' bayes_find("tenho contagens")
#' # Example 2: the same search in English
#' bayes_find("compare cultivars", "en")
#' # Example 3: spatial questions route to the spatial vignettes
#' bayes_find("mapa espacial do ensaio")
bayes_find <- function(query, lang = c("pt", "en")) {
  lang <- match.arg(lang)
  q <- .baf_guide_text(query)
  keys <- c("cultivar|cultivare|treatment|tratament|compar|crd|dic",
            "cultivar|treatment|tratament|compar|block|bloco|rcbd|dbc",
            "dose|regress|quantit", "contage|count|poisson|binom|glmm",
            "fatoria|factoria|intera", "split|subdivid", "superfic|surface",
            "espac|tempo|space|time", "sensor|remote|sateli|uav",
            "mist[oas]|mixed|hierar", "multivari|multiple response|varias respostas",
            "contraste|contrast|compar", "otimo|optim", "prior|previa")
  out <- data.frame(
    task = if (lang == "pt")
      c("DIC sem blocos", "DBC com blocos completos", "Dose quantitativa",
        "Contagens ou dados binomiais", "Fatorial", "Parcelas subdivididas",
        "Superf\u00edcie", "Espa\u00e7o e tempo", "Sensores", "Efeitos mistos",
        "Respostas conjuntas", "Contrastes ap\u00f3s ajuste", "\u00d3timo econ\u00f4mico", "Priors")
    else c("Unblocked CRD", "Complete blocks", "Quantitative dose",
           "Counts or binomial data", "Factorial", "Split plots", "Surface",
           "Space and time", "Sensors", "Mixed effects", "Joint responses",
           "Contrasts after fitting", "Economic optimum", "Priors"),
    fun = paste0("bayes_", c("crd", "rcbd", "polynomial", "glmm", "factorial",
      "split_plot", "rsm", "spatiotemporal", "rs_model", "mixed",
      "multivariate", "contrasts", "economic_optimum", "prior")),
    vignette = c("v02","v02","v08","v13","v03","v05","v31","v33","v36",
                 "v10","v20","v04","v09","v01"))
  hits <- vapply(keys, function(k) grepl(k, q), logical(1))
  if (!any(hits)) message(if (lang == "pt") "Tente dose, contagem ou cultivar."
                          else "Try dose, count or cultivar.")
  out[hits, , drop = FALSE]
}

#' Look up Bayesian terminology
#' 
#' Search by abbreviation or commonly used term. Unknown terms yield zero rows.
#' 
#' @param term A term or NULL for the whole glossary.
#' @param lang Portuguese (pt) or English (en) for guide text.
#' @return A data frame of terms and explanations.
#' @export
#' @examples
#' # Example 1: one term, in Portuguese by default
#' bayes_glossary("ROPE")
#' # Example 2: the same term in English
#' bayes_glossary("ROPE", "en")
#' # Example 3: the whole glossary as a data frame
#' head(bayes_glossary())
bayes_glossary <- function(term = NULL, lang = c("pt", "en")) {
  lang <- match.arg(lang)
  dictionary <- data.frame(
    term = c("prior", "posterior", "CrI", "CI", "ROPE", "pd", "BF", "R-hat",
             "ESS", "divergences", "Pareto k"),
    meaning = if (lang == "pt") c(
      "Distribui\u00e7\u00e3o inicial de valores plaus\u00edveis. Declare se usou dados para defini-la.",
      "Distribui\u00e7\u00e3o atualizada pelos dados sob o modelo escolhido.",
      "Intervalo de credibilidade com a massa posterior indicada para o par\u00e2metro.",
      "Intervalo de confian\u00e7a. A cobertura se refere \u00e0 repeti\u00e7\u00e3o do procedimento.",
      "Faixa de efeitos desprez\u00edveis definida em unidades de interesse.",
      "Probabilidade de dire\u00e7\u00e3o. Maior massa posterior de um dos lados de zero.",
      "Fator de Bayes. Raz\u00e3o de verossimilhan\u00e7as marginais sens\u00edvel aos priors.",
      "Compara varia\u00e7\u00e3o entre e dentro de cadeias. Investigue valores acima de 1,01.",
      "Tamanho efetivo da amostra. Avalie separadamente centro e caudas.",
      "Falhas na integra\u00e7\u00e3o de trajet\u00f3rias HMC. Revise escalas e parametriza\u00e7\u00e3o.",
      "Indica instabilidade dos pesos PSIS. Examine observa\u00e7\u00f5es influentes no LOO.")
    else c("Initial distribution of plausible values. Disclose data-based choices.",
      "Distribution updated by observations under the chosen model.",
      "Credible interval containing the stated posterior mass for the parameter.",
      "Confidence interval. Coverage concerns repetition of the procedure.",
      "Range of negligible effects specified in meaningful units.",
      "Probability of direction. Larger posterior mass on either side of zero.",
      "Bayes factor. Ratio of marginal likelihoods sensitive to priors.",
      "Compares variation across and within chains. Investigate values above 1.01.",
      "Effective sample size. Inspect bulk and tails separately.",
      "HMC trajectory integration failures. Review scales and parameterization.",
      "Flags unstable PSIS weights. Inspect influential observations in LOO."))
  if (is.null(term)) return(dictionary)
  q <- .baf_guide_text(term)
  aliases <- c("prior|previa", "posterior", "cri$|credib", "^ci$|confi",
               "rope", "^pd$|dire", "^bf|bayes", "r[- ]?hat", "ess|efetiv",
               "diverg", "pareto")
  dictionary[vapply(aliases, function(k) grepl(k, q), logical(1)), , drop = FALSE]
}

#' Plan a first Bayesian analysis
#' 
#' The guide asks about randomization. With a native design, it simulates 100 prior predictive draws using empirical response scaling. Other engines are planned only. A pilot timing multiplied by 40 includes fixed overhead and can overestimate runtime. Sub-resolution times give NA. Simulation sets the R random seed.
#' 
#' @param design A bayes_design or NULL to see entry points.
#' @param explain Include plain-language guidance.
#' @param quick Run a 100-draw native pilot for software verification only.
#' @param prior Prior specification. Review engine-specific settings before use.
#' @param seed Random seed for simulation.
#' @param lang Portuguese (pt) or English (en) for guide text.
#' @return A list of choices or an analysis plan, engine, prior, guidance and applicable simulation summaries.
#' @export
#' @examples
#' # Example 1: guided entry without a design yet
#' bayes_start()
#' # Example 2: guidance for a randomized complete block design
#' d <- bayes_rcbd(bayes_teaching_data("rcbd"), "yield", "cultivar", "block")
#' bayes_start(d, quick = TRUE)$guidance
#' # Example 3: inspect the prior the guide would use, before fitting
#' bayes_start(d, quick = TRUE)$prior_summary
bayes_start <- function(design = NULL, lang = c("pt", "en"), explain = TRUE,
                        quick = FALSE, prior = bayes_prior(), seed = 42L) {
  lang <- match.arg(lang)
  tr <- function(pt, en) if (lang == "pt") pt else en
  if (is.null(design)) return(list(
    question = tr("Como os tratamentos foram sorteados? Escolha o delineamento e informe a resposta.",
                  "How were treatments randomized? Choose a design and identify the response."),
    choices = bayes_find("cultivar factorial split dose count", lang)))
  flag <- function(x) is.logical(x) && length(x) == 1L && !is.na(x)
  if (!inherits(design, "bayes_design") || !inherits(prior, "bayes_prior") ||
      !flag(quick) || !flag(explain))
    .baf_stop(tr("Use um delineamento como bayes_rcbd(), um prior de bayes_prior() e TRUE ou FALSE nas op\u00e7\u00f5es.",
                 "Use a design such as bayes_rcbd(), a bayes_prior() object and TRUE or FALSE for switches."))
  plan <- bayes_plan(design)
  engine <- plan$chosen_engine
  native <- engine == "native"
  if (quick && !native)
    .baf_stop(tr("O piloto requer o motor nativo. Use quick = FALSE e configure o motor indicado.",
                 "The pilot requires the native engine. Set quick = FALSE and configure the indicated engine."))
  steps <- c(
    tr("Confira a unidade experimental e a aleatoriza\u00e7\u00e3o no protocolo.",
       "Check experimental units and randomization against the protocol."),
    if (native) tr("Compare as simula\u00e7\u00f5es com limites f\u00edsicos. O prior nativo usa m\u00e9dia e dispers\u00e3o da resposta.",
                   "Compare simulations to physical limits. Native priors use response location and spread.")
    else tr("Defina priors pr\u00f3prios do motor e simule respostas antes de ajustar.",
            "Set engine-specific priors and simulate responses before fitting."),
    if (quick) tr("Piloto de 100 sorteios apenas para testar o c\u00f3digo. O tempo projetado sup\u00f5e custo linear.",
                  "Pilot of 100 draws for code checks only. Projected time assumes linear cost.")
    else tr("Ap\u00f3s revisar o prior, ajuste com bayes_fit() e examine bayes_diagnose() e bayes_pp_check().",
            "After reviewing priors, fit with bayes_fit() and inspect bayes_diagnose() and bayes_pp_check()."),
    tr("Estime contrastes com incerteza. Separe evid\u00eancia, predi\u00e7\u00e3o e custos da decis\u00e3o.",
       "Estimate contrasts with uncertainty. Separate evidence, prediction and decision costs."))
  out <- list(plan = plan, engine = engine, prior = prior,
              guidance = if (explain) steps else NULL)
  if (!native) return(out)
  if (length(plan$audit$failures) || plan$audit$checks$complete_rows < nrow(design$data))
    .baf_stop(tr("Estrutura incompleta. Revise bayes_design_audit() e investigue dados ausentes antes de simular.",
                 "Incomplete design. Review bayes_design_audit() and investigate missing data before simulation."))
  if (design$type == "rcbd" &&
      any(table(design$data[[design$roles$block]], design$data[[design$roles$treatment]]) != 1L))
    .baf_stop(tr("O guia requer uma parcela por tratamento em cada bloco. Confira repeti\u00e7\u00f5es e parcelas ausentes.",
                 "The guide expects one plot per treatment per block. Check replication and missing plots."))
  out$prior_summary <- bayes_prior_predictive(design, prior, draws = 100L, seed = seed)$summary
  if (quick) {
    start <- proc.time()[["elapsed"]]
    pilot <- bayes_fit(design, engine = "native", prior = prior, draws = 100L, seed = seed)
    elapsed <- proc.time()[["elapsed"]] - start
    out$pilot <- list(draws = 100L, seconds = elapsed,
                      rough_seconds_4000 = if (elapsed > 0) elapsed * 40 else NA_real_,
                      diagnostics = bayes_diagnose(pilot))
  }
  out
}
