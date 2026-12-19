# Revisão científica dirigida do bayesAgriFlow

Consulta em 18/12/2026. Base de código examinada em 1.3.0.9010, com alterações concorrentes da fase seguinte. A finalidade é orientar implementação e validação, sem pretensão de revisão sistemática exaustiva.

## Pergunta e escopo

Quais verificações são necessárias para que resultados bayesianos de ensaios agronômicos sejam interpretáveis, reprodutíveis e adequados à unidade de generalização? Foram priorizados documentos dos autores de métodos, manuais oficiais e fichas dos próprios mantenedores. A busca incluiu diagnóstico MCMC, SBC, LOO, combinação de modelos, processos gaussianos, aproximação e validação espacial e temporal. A seleção foi dirigida por funções presentes no pacote. Não houve triagem independente, busca exaustiva em bases bibliográficas ou avaliação formal de risco de viés. As conclusões abaixo são recomendações técnicas para o pacote.

## Evidências e decisões

| Tema | Fonte e alcance | Implicação para o pacote |
|---|---|---|
| Fluxo e priors | Gelman e colaboradores, [Bayesian Workflow](https://arxiv.org/abs/2011.01808). Registro e resumo consultados. | Separar prior especificada externamente de prior calibrada com a resposta. Preservar parâmetros efetivamente usados e fazer checagem preditiva na escala agronômica. |
| Visualização | Gabry e colaboradores, [Visualization in Bayesian workflow](https://arxiv.org/abs/1709.01449). Registro e resumo consultados. | Mostrar distribuições preditivas e incerteza. Em exploradores, informar quando controles alteram apenas uma simulação, sem reajustar o modelo. |
| Convergência | Vehtari e colaboradores, [Rank-normalization, folding, and localization](https://arxiv.org/abs/1903.08008). Registro e resumo consultados. [Diagnósticos Stan](https://mc-stan.org/learn-stan/diagnostics-warnings.html) consultados. | Avaliar R-hat, ESS de centro e caudas, divergências e energia no contexto do amostrador. Uma indicação de aprovação computacional não certifica adequação do modelo. |
| SBC | Talts e colaboradores, [Simulation-Based Calibration](https://arxiv.org/abs/1804.06788). Registro, resumo e [guia Stan](https://mc-stan.org/docs/stan-users-guide/simulation-based-calibration.html) consultados. | Simular do mesmo prior empregado no ajuste, registrar falhas e avaliar postos com incerteza de simulação. Aplicar ao núcleo conjugado não valida automaticamente motores externos. |
| PSIS e validação | [Documentação loo](https://mc-stan.org/loo/reference/loo-package.html), [diagnóstico Pareto k](https://mc-stan.org/loo/reference/pareto-k-diagnostic.html) e [moment matching](https://mc-stan.org/loo/articles/loo2-moment-matching.html). Páginas consultadas. | Inspecionar k por observação. Investigar casos problemáticos e usar reajustes ou validação em grupos se a unidade de previsão exigir. Não interpretar um limiar como prova de adequação. |
| Stacking | Yao e colaboradores, [Using Stacking to Average Bayesian Predictive Distributions](https://doi.org/10.1214/17-BA1091). Identificação bibliográfica consultada. [loo_model_weights](https://mc-stan.org/loo/reference/loo_model_weights.html) consultada. | Comparar log-verossimilhanças pontuais referentes às mesmas observações e escala. Pesos são de combinação preditiva, não probabilidades posteriores de veracidade dos modelos. |
| Processos gaussianos | Riutort-Mayol e colaboradores, [Practical Hilbert space approximate Bayesian Gaussian processes](https://doi.org/10.1007/s11222-022-10167-2). Página da publicação e [documentação gp do brms](https://paulbuerkner.com/brms/reference/gp.html) consultadas. | Para bases reduzidas, comparar tamanho da base, domínio, bordas e incerteza com referência densa em subconjunto pequeno. O núcleo denso com grade não é uma implementação HSGP. |
| Aproximações | [Pathfinder](https://mc-stan.org/cmdstanr/reference/model-method-pathfinder.html) e [Laplace](https://mc-stan.org/cmdstanr/reference/model-method-laplace.html), manuais cmdstanr consultados. | Identificar método e limitações. Comparar caudas, contrastes e decisões com MCMC de referência antes de uso confirmatório. Uma chamada disponível não equivale a validação numérica. |
| Dependência | Roberts e colaboradores, [Cross-validation strategies for structured data](https://doi.org/10.1111/ecog.02881). Artigo em PDF consultado. | Retirar blocos, locais ou tempos inteiros conforme o alvo de previsão. Definir lacuna temporal quando necessária. A validação aleatória por linha pode superestimar transferência. |
| Modelos hierárquicos | [Ficha brms](https://cran.r-project.org/web/packages/brms/index.html). Descrição do mantenedor consultada. | Distinguir predição para grupos observados e novos grupos, efeitos compartilhados e incerteza da variância entre grupos. Validar o desenho antes de escolher a família. |

## Lacunas e critérios verificáveis

- **Priors e texto**. Com prior nativa fixa, o relatório deve usar o centro e a escala efetivamente fornecidos. Testar valores diferentes dos padrões e verificar o texto exportado.
- **Comparação preditiva**. Conferir resposta, ordem e identidade das observações. Permutações devem falhar antes de chamar loo. Preditores distintos são permitidos se descrevem as mesmas unidades. Identificadores estáveis devem ser fornecidos quando a ordem e os valores não distinguirem as unidades.
- **Motor opcional**. Registrar versões e backend, sementes, número de cadeias e diagnósticos. Uma execução sem brms, Stan ou PyMC não valida esses caminhos.
- **Validação de campo**. Comparar modelos por blocos ou locais para novos ambientes e por origem temporal para previsão futura. Treinar transformações apenas nos dados de treino. Relatar cobertura, erro e escores próprios com incerteza adequada à dependência.
- **Aproximações**. Comparar resultados e custo com referência de maior fidelidade em problemas pequenos. Manter o alcance restrito ao cenário testado.
- **Visualização**. Testar formatos, escalas, unidades, contraste de cores e comportamento de controles. A inspeção visual automatizada e a revisão humana são verificações diferentes.
- **Exemplos**. Distinguir análise descritiva de ajuste inferencial. Preservar unidades experimentais em parcelas subdivididas e séries repetidas.

## Versões e rastreabilidade

O arquivo `versoes_consultadas.csv` registra as versões exibidas em fichas oficiais do CRAN e do r-universe. São versões observadas na consulta, não versões instaladas nem garantia de compatibilidade. A ficha atual de projpred exibiu 3.1.0 e a de cmdstanr exibiu 1.0.0. A listagem consultada do INLA estava truncada e não permitiu confirmar a versão anterior registrada. Nenhum pacote foi atualizado automaticamente. Registre `sessionInfo()` e a versão efetiva do CmdStan nos testes locais.

## Limites e atualização

Os documentos consultados não demonstram desempenho do código do bayesAgriFlow em dados reais. Os textos de autores são evidência para o método e as fichas dos mantenedores são evidência para interfaces e versões. Não se verificaram integralmente todas as publicações, retratações ou licenças. Antes de uma nova versão, reconsultar as fichas, executar a matriz de testes e registrar as diferenças de ambiente.
