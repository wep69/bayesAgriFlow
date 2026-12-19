# Validação local no Windows 11

Instale o candidato fornecido na biblioteca R que será usada no teste. O kit não instala pacotes, não cria ambientes Python e não altera configurações do sistema. O processamento opcional pode consumir CPU e levar vários minutos.

## Execução

Abra PowerShell nesta pasta. Se Rscript estiver no PATH, execute:

```powershell
Rscript --vanilla validar.R
Rscript --vanilla validar.R --brms
Rscript --vanilla validar.R --rstan
Rscript --vanilla validar.R --pymc
Rscript --vanilla validar.R --brms --rstan --pymc
```

Também é possível usar o caminho completo de Rscript.exe ou o lançador:

```powershell
.\validar.ps1 -Rscript "C:\Program Files\R\R-4.5.0\bin\Rscript.exe" -Brms
.\validar.ps1 -Rscript "C:\Program Files\R\R-4.5.0\bin\Rscript.exe" -Rstan
```

Ajuste o caminho à versão instalada. O lançador segue a política de execução do PowerShell configurada no computador. A chamada direta a Rscript dispensa o lançador.

Para os testes básicos, instale o candidato e, para PSIS-LOO independente, o pacote loo. Para --brms, prepare brms, cmdstanr, posterior, loo e uma instalação funcional de CmdStan com compilador C++. Para --rstan, prepare brms, rstan, posterior, loo e a cadeia de compilação C++ compatível com a versão do R. A presença de rstan não garante que a compilação funcione. Erros de compilação são registrados como FAIL. Para --pymc, prepare reticulate e um Python com pymc, pymc-bart, arviz e numpy. Se necessário, configure RETICULATE_PYTHON antes de iniciar R para apontar para o Python desejado. O kit não baixa dependências.

## Resultados

A pasta logs_validacao recebe validacao.txt, sessionInfo.txt e resultados RDS. Cada execução substitui arquivos com os mesmos nomes. PASS indica que a verificação executou e suas condições foram satisfeitas. FAIL indica erro ou condição não satisfeita. SKIP indica teste não solicitado ou dependência ausente. Código de saída 0 indica que não houve falha e nenhum motor solicitado foi omitido, 1 indica falha e 2 indica dependência ausente de motor solicitado. Testes opcionais aprovados não comprovam adequação do modelo aos dados de campo.

Cada execução brms usa quatro cadeias e verifica diagnósticos, LOO, stacking e um processo gaussiano aproximado. A opção --brms usa CmdStan e --rstan usa RStan. As opções podem ser combinadas para testar os dois motores separadamente. A execução PyMC usa BART com duas cadeias e verifica diagnósticos e LOO. Examine os arquivos de diagnóstico mesmo quando o teste passar. A calibração SBC curta é uma verificação operacional, não uma demonstração de calibração geral.

Os arquivos evidencia_linux_9010.txt e evidencia_optin_linux_9010.txt registram apenas a execução Linux na versão anterior 1.3.0.9010. A execução Windows e os motores opcionais continuam sob responsabilidade da validação local.
