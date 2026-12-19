param(
  [string]$Rscript = "Rscript",
  [switch]$Brms,
  [switch]$Rstan,
  [switch]$Pymc
)
$ErrorActionPreference = "Stop"
$flags = @()
if ($Brms) { $flags += "--brms" }
if ($Rstan) { $flags += "--rstan" }
if ($Pymc) { $flags += "--pymc" }
Push-Location $PSScriptRoot
try {
  & $Rscript --vanilla "validar.R" @flags
  $code = $LASTEXITCODE
} finally {
  Pop-Location
}
exit $code
