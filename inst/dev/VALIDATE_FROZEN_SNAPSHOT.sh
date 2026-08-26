#!/usr/bin/env bash
set -euo pipefail
TARBALL="${1:-./bayesAgriFlow_1.0.0.tar.gz}"
SHAFILE="${2:-./bayesAgriFlow_1.0.0.tar.gz.sha256}"
NCPUS="${3:-8}"
MODE="${4:-full}"
TARBALL="$(realpath "$TARBALL")"
SHAFILE="$(realpath "$SHAFILE")"
WORK="$(dirname "$TARBALL")/validation_snapshot_1.0.0"
rm -rf "$WORK" && mkdir -p "$WORK"
expected="$(awk '{print $1}' "$SHAFILE")"
actual="$(sha256sum "$TARBALL" | awk '{print $1}')"
[[ "$actual" == "$expected" ]] || { echo "SHA-256 mismatch" >&2; exit 1; }
echo "SHA-256 verified: $actual"
tar -xzf "$TARBALL" -C "$WORK"
PKG="$WORK/bayesAgriFlow"
[[ -f "$PKG/DESCRIPTION" ]] || { echo "Extracted package root not found" >&2; exit 1; }
if ! command -v Rscript >/dev/null 2>&1; then
  echo "Rscript was not found. Snapshot integrity is verified and extracted at $PKG."
  echo "Install R, CmdStanR/CmdStan and dependencies, then rerun this script."
  exit 2
fi
Rscript "$PKG/inst/dev/RUNTIME_VALIDATION_1.0.0.R" \
  "--package-root=$PKG" \
  "--out-dir=$WORK/runtime-results" \
  "--mode=$MODE" \
  "--n-cpus=$NCPUS" \
  "--seed=20260824"
