# Auditoria eval=FALSE das vinhetas — bayesAgriFlow 1.3.0.9012

Data: 18 de dezembro de 2026 · Fonte: `working/bayesAgriFlow/vignettes/` (45 vinhetas, 647 chunks)

## Resumo

- **144 chunks** têm `eval=FALSE` explícito no cabeçalho.
- **18 vinhetas** (v18–v25 e v30–v39) desligam a execução da vinheta inteira no setup
  (`knitr::opts_chunk$set(..., eval = FALSE)`), sem nenhum `eval=TRUE` para reativar
  chunks individuais. Nelas, **282 chunks** nunca executam na construção — incluindo
  chunks puramente nativos de desenho, índices e calibração.
- Somando os dois mecanismos (sem dupla contagem): **418 de 647 chunks (65%) não
  executam**; só 229 executam. As vinhetas v40–v42 expandidas nesta fase executam
  todos os chunks (26 chunks, 0 `eval=FALSE`).

Este é o maior desvio em relação ao benchmark pedagógico da skill: conteúdo
avançado extenso (v18–v39) que nunca foi executado na forma em que está escrito,
portanto erros de API nessas vinhetas não são detectados pelo `R CMD check`.

## Classificação dos 144 chunks com eval=FALSE explícito

Classificação por marcadores no código do chunk (motor citado, instalação,
simulação longa). É uma estimativa automática: chunks "sem marcador" podem
depender de objetos criados em chunks anteriores com motor opcional.

| Motivo | Chunks |
|---|---:|
| sem marcador de motor (candidato a nativo/ilustrativo) | 75 |
| motor opcional (brms/Stan/BayesFactor/loo) | 38 |
| motor opcional (CmdStan) | 21 |
| tempo (simulação longa) | 6 |
| motor opcional (PyMC) | 4 |

Leitura: 63 chunks (44%) dependem de motor opcional de fato (brms/Stan/
BayesFactor/loo 38, CmdStan 21, PyMC 4) e devem continuar guardados ou
`eval=FALSE` com justificativa. Seis são simulações longas (tempo). Os
**75 sem marcador de motor** são candidatos a virar executáveis com o motor
nativo ou com guardas `requireNamespace()`, após revisão chunk a chunk —
muitos são continuações (resumos, gráficos, tabelas) de ajustes feitos em
chunks anteriores, e nesses casos a conversão correta é executar o ajuste
nativo equivalente ou guardar o bloco inteiro.

## O caso das 18 vinhetas com eval=FALSE global

Estimativa por marcadores nos 264 chunks de conteúdo dessas vinhetas
(excluídos setup e `library()`): **44 citam motor opcional e 220 não citam**
— ou seja, a maioria poderia executar. Prioridades de conversão, do mais
fácil ao mais trabalhoso:

1. **v36–v39 (remote sensing):** índices, calibração, desenho, fusão e
   fenotipagem executam sem terra/brms (provado pelos exemplos triplos desta
   fase); só predição/mapa raster e ajuste brms precisam de guarda.
2. **v30–v32 (desenhos avançados, CCD/RSM, pseudoquadrático):** motor nativo
   cobre os ajustes; cuidado apenas com tempo de exemplos de ótimo
   (`max_draws` pequeno, como corrigido na Fase 1).
3. **v33–v35 (espaço-tempo):** desenho, `bayes_st_monitor()` e
   `bayes_st_covariance()` executam; predição/forecast/exceedance/change
   exigem brms e devem ficar guardados com `requireNamespace("brms")`.
4. **v18–v25 (espacial, GxE, multivariado, erro de medida, censurado,
   ordinal, misturas, distribucional):** construção de desenho e planos
   executam; os ajustes são majoritariamente brms. Conversão parcial:
   executar desenho/auditoria e guardar o ajuste.

Recomendação: remover o `eval=FALSE` global, marcar explicitamente só os
chunks de motor opcional (com guarda executável quando possível) e deixar
o `R CMD check` passar a vigiar essas vinhetas. Tempo de construção deve
ser medido vinheta a vinheta; onde o custo for alto, reduzir draws/reps no
chunk em vez de desligar a vinheta.

## Tabela por vinheta

| Vinheta | Linhas | Chunks | eval=FALSE explícito | eval=FALSE global |
|---|---:|---:|---:|---|
| start-en.Rmd | 35 | 2 | 0 | não |
| start-pt.Rmd | 35 | 2 | 0 | não |
| v00-foundations-to-advanced-tutorial.Rmd | 879 | 31 | 3 | não |
| v01-priors-and-bayesian-evidence.Rmd | 422 | 11 | 6 | não |
| v02-crd-rcbd-latin-square.Rmd | 416 | 16 | 3 | não |
| v03-factorial-experiments.Rmd | 347 | 12 | 2 | não |
| v04-rope-effect-indices-comparisons.Rmd | 766 | 18 | 4 | não |
| v05-split-plot-experiments.Rmd | 613 | 17 | 10 | não |
| v06-cmdstanr-parallel-diagnostics.Rmd | 569 | 12 | 4 | não |
| v07-reporting-frequentist-crosswalk.Rmd | 544 | 10 | 2 | não |
| v08-quantitative-regression-and-ancova.Rmd | 556 | 21 | 4 | não |
| v09-bayesian-biological-and-economic-optima.Rmd | 583 | 15 | 4 | não |
| v10-mixed-models-random-slopes-and-hierarchies.Rmd | 614 | 22 | 13 | não |
| v11-repeated-measures-and-residual-structures.Rmd | 704 | 23 | 13 | não |
| v12-split-split-and-strip-plot-experiments.Rmd | 595 | 21 | 12 | não |
| v13-nongaussian-glmm.Rmd | 686 | 24 | 15 | não |
| v14-nonlinear-agronomic-response-models.Rmd | 374 | 17 | 8 | não |
| v15-bayesian-splines-and-gaussian-processes.Rmd | 323 | 20 | 10 | não |
| v16-bayesian-bootstrap-and-flexible-nonparametric-inference.Rmd | 373 | 13 | 0 | não |
| v17-pymc-and-pymc-bart.Rmd | 332 | 16 | 9 | não |
| v18-spatial-field-trials.Rmd | 336 | 13 | 1 | sim |
| v19-genotype-by-environment.Rmd | 333 | 13 | 1 | sim |
| v20-multivariate-responses.Rmd | 326 | 13 | 1 | sim |
| v21-measurement-error-and-missing-data.Rmd | 338 | 13 | 1 | sim |
| v22-censored-responses.Rmd | 325 | 13 | 1 | sim |
| v23-ordinal-outcomes.Rmd | 324 | 13 | 1 | sim |
| v24-finite-mixture-models.Rmd | 324 | 13 | 1 | sim |
| v25-distributional-regression.Rmd | 336 | 13 | 1 | sim |
| v26-model-uncertainty-and-predictive-averaging.Rmd | 365 | 9 | 4 | não |
| v27-projection-predictive-selection.Rmd | 376 | 10 | 8 | não |
| v28-bayesian-decision-analysis-utility-and-regret.Rmd | 368 | 10 | 1 | não |
| v29-value-of-information-and-research-decisions.Rmd | 372 | 6 | 1 | não |
| v30-advanced-experimental-designs.Rmd | 505 | 20 | 0 | sim |
| v31-bayesian-ccd-response-surfaces.Rmd | 586 | 25 | 0 | sim |
| v32-design-efficiency-pseudoquadratic-augmentation.Rmd | 699 | 30 | 0 | sim |
| v33-spatiotemporal-foundations.Rmd | 392 | 17 | 0 | sim |
| v34-gaussian-fields-and-temporal-dependence.Rmd | 392 | 17 | 0 | sim |
| v35-spatiotemporal-prediction-monitoring.Rmd | 392 | 17 | 0 | sim |
| v36-remote-sensing-data-and-indices.Rmd | 313 | 15 | 0 | sim |
| v37-uav-satellite-phenotyping.Rmd | 305 | 13 | 0 | sim |
| v38-sensor-fusion-and-uncertainty.Rmd | 303 | 12 | 0 | sim |
| v39-posterior-maps-and-change.Rmd | 303 | 12 | 0 | sim |
| v40-predictive-calibration.Rmd | 60 | 3 | 0 | não |
| v41-sbc-and-sequential-calibration.Rmd | 51 | 2 | 0 | não |
| v42-native-sbc-and-strata.Rmd | 49 | 2 | 0 | não |
