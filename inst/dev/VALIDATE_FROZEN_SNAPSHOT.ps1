param(
  [Parameter(Mandatory=$false)][string]$Tarball = ".\bayesAgriFlow_1.0.0.tar.gz",
  [Parameter(Mandatory=$false)][string]$ShaFile = ".\bayesAgriFlow_1.0.0.tar.gz.sha256",
  [Parameter(Mandatory=$false)][int]$NCpus = 8,
  [Parameter(Mandatory=$false)][ValidateSet("core","full")][string]$Mode = "full"
)

$ErrorActionPreference = "Stop"
$Tarball = (Resolve-Path $Tarball).Path
$ShaFile = (Resolve-Path $ShaFile).Path
$Work = Join-Path (Split-Path $Tarball -Parent) "validation_snapshot_1.0.0"
if (Test-Path $Work) { Remove-Item -Recurse -Force $Work }
New-Item -ItemType Directory -Path $Work | Out-Null

$expected = ((Get-Content $ShaFile -Raw).Trim() -split '\s+')[0].ToLowerInvariant()
$actual = (Get-FileHash $Tarball -Algorithm SHA256).Hash.ToLowerInvariant()
if ($actual -ne $expected) { throw "SHA-256 mismatch. Expected $expected but got $actual" }
Write-Host "SHA-256 verified: $actual"

tar -xzf $Tarball -C $Work
$Pkg = Join-Path $Work "bayesAgriFlow"
if (-not (Test-Path (Join-Path $Pkg "DESCRIPTION"))) { throw "Extracted package root not found" }

$Rscript = Get-Command Rscript -ErrorAction SilentlyContinue
if ($null -eq $Rscript) {
  Write-Host "Rscript was not found. Snapshot integrity is verified and extracted at $Pkg."
  Write-Host "Install R, CmdStanR/CmdStan and dependencies, then rerun this script."
  exit 2
}

$ValidationScript = Join-Path $Pkg "inst\dev\RUNTIME_VALIDATION_1.0.0.R"
& $Rscript.Source $ValidationScript "--package-root=$Pkg" "--out-dir=$Work\runtime-results" "--mode=$Mode" "--n-cpus=$NCpus" "--seed=20260824"
exit $LASTEXITCODE
