#!/usr/bin/env bash
set -euo pipefail

output="${1:-provenance-manifest.txt}"
{
  echo "source_commit=$(git rev-parse HEAD)"
  echo "source_tree=$(git rev-parse HEAD^{tree})"
  echo "foundry=$(forge --version | head -n 1)"
  echo "solidity_config=$(sha256sum foundry.toml | awk '{print $1}')"
  echo "gas_snapshot=$(sha256sum .gas-snapshot | awk '{print $1}')"
  echo "dependency_lock=$(sha256sum foundry.lock | awk '{print $1}')"
  echo "generated_at_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
} > "$output"
echo "Wrote $output"
