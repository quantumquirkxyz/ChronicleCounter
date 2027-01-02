#!/usr/bin/env bash
set -euo pipefail

if rg -n 'contracts/legacy|ChronicleCounter' contracts/core contracts/interfaces contracts/quant; then
  echo "Active Chronicle modules must not import legacy contracts."
  exit 1
fi
