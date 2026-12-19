# Validação manual no Windows 11 — bayesAgriFlow 1.3.0.9012

**Estado: MANUAL, NÃO executado no ambiente de referência (Linux).** Este guia
atualiza o kit local (`validacao_windows/`) para a 9012. O kit não instala pacotes,
não cria ambientes Python e não altera configurações do sistema; motores opcionais
podem consumir CPU e levar vários minutos.

## 1. Preparação

1. Instale o R (>= 4.2.0) e, somente se for testar RStan/CmdStan ou compilar código,
   o Rtools compatível com a sua versão do R.
2. Coloque numa mesma pasta: `bayesAgriFlow_1.3.0.9012.tar.gz` e a pasta do kit
   (`validacao_windows/`, `exemplos/`).
3. Confira a integridade do tarball no PowerShell e compare com o manifesto:

```powershell
Get-FileHash .\bayesAgriFlow_1.3.0.9012.tar.gz -Algorithm SHA256
# esperado: 524DD4B45E8D578516EC3EA3FC36BE1645C37D0866D4E72E802B999C85C766C3
```

4. Instale o candidato na biblioteca R que será usada no teste:

```powershell
Rscript --vanilla -e "install.packages('bayesAgriFlow_1.3.0.9012.tar.gz', repos=NULL, type='source')"
Rscript --vanilla -e "library(bayesAgriFlow); packageVersion('bayesAgriFlow')"
# esperado: 1.3.0.9012
```

Se `Rscript` não estiver no PATH, use o caminho completo, por exemplo
`"C:\Program Files\R\R-4.5.0\bin\Rscript.exe"` (ajuste a versão instalada).

## 2. Validação básica (motor nativo, SBC, GP; LOO se `loo` estiver instalado)

```powershell
cd .\validacao_windows
Rscript --vanilla validar.R
echo $LASTEXITCODE
```

Esperado com `loo` instalado: PASS em nativo/prior fixo, SBC nativo, GP condicional
e LOO PSIS; SKIP nos motores não solicitados; código de saída **0**.
Sem `loo`, o LOO é SKIP por dependência ausente e o código de saída é **2** — isso
não é falha do pacote, mas registre a ausência.

Alternativa com o lançador PowerShell (sujeito à política de execução local):

```powershell
.\validar.ps1
.\validar.ps1 -Rscript "C:\Program Files\R\R-4.5.0\bin\Rscript.exe"
```

## 3. Motores opcionais (um de cada vez; prepare as dependências antes)

```powershell
Rscript --vanilla validar.R --rstan   # brms + rstan + posterior + loo + compilador C++
Rscript --vanilla validar.R --brms    # brms + cmdstanr + CmdStan funcional + loo
Rscript --vanilla validar.R --pymc    # reticulate + Python com pymc, pymc-bart, arviz, numpy
```

- Para PyMC, se necessário defina `RETICULATE_PYTHON` antes de iniciar o R
  apontando para o Python desejado; o kit não baixa dependências nem cria ambientes.
- Cada execução brms usa quatro cadeias e verifica diagnósticos, LOO, stacking e um
  GP aproximado; a PyMC usa BART com duas cadeias, diagnósticos e LOO.
- Examine os diagnósticos mesmo quando o teste passar (divergências, R-hat, ESS,
  pareto_k). Erros de compilação são registrados como FAIL.

## 4. Oito exemplos trabalhados

```powershell
cd ..\exemplos
Rscript --vanilla validar.R
# esperado ao final: "Verificação das oito aulas concluída."
```

## 5. Check completo do tarball

```powershell
cd ..\validacao_windows
.\validar_pacote.ps1            # R CMD check --no-manual, Suggests ausentes permitidos
.\validar_pacote.ps1 -Visual    # + comparação visual se vdiffr estiver instalado
```

Use `-RExe "C:\Program Files\R\R-4.5.0\bin\R.exe"` e `-Tarball <arquivo>` para
indicar outra instalação/arquivo. Referência Linux da 9012: **Status: 1 NOTE**
(CRAN-incoming). Qualquer ERROR/WARNING novo no Windows deve ser registrado na
íntegra. O manual PDF exige LaTeX e é verificado separadamente.

## 6. Códigos de saída

| Código | Significado |
|---|---|
| 0 | Nenhuma falha e nenhum motor solicitado foi omitido |
| 1 | Alguma verificação falhou (FAIL) |
| 2 | Motor solicitado foi omitido por dependência ausente (SKIP) |

PASS = executou e as condições foram satisfeitas; SKIP = não solicitado ou
dependência ausente. Testes aprovados não comprovam adequação do modelo a dados
de campo, e a SBC curta é verificação operacional, não demonstração geral de
calibração.

## 7. O que registrar e devolver

- Versões: Windows, R, Rtools (se usado) e `sessionInfo()` (o kit grava
  `logs_validacao/sessionInfo.txt`).
- A pasta `logs_validacao/` completa (`validacao.txt` e RDS de diagnóstico) de
  cada execução — atenção: cada execução substitui arquivos com os mesmos nomes,
  então copie a pasta entre execuções de motores diferentes.
- Códigos de saída de cada comando e o `00check.log` do check completo.
- Lista dos pacotes opcionais instalados (brms, cmdstanr, rstan, loo, posterior,
  reticulate, vdiffr etc.) e qualquer FAIL/SKIP com a mensagem completa.
- Preencha o modelo de registro do `LOCAL_VALIDATION.md` (seção 9).
