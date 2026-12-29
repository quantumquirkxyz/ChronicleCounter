# Convenience targets for the common Foundry commands.
# Requires Foundry on PATH: https://getfoundry.sh

.PHONY: build test coverage gas-report snapshot fmt fmt-check slither clean

## Compile the contracts with Solidity 0.8.18.
build:
	forge build

## Run the full test suite with verbose output.
test:
	forge test -vv

## Print a coverage summary (informational only; no threshold is enforced).
coverage:
	forge coverage --report summary

## Print a per-function gas report for the whole test suite.
gas-report:
	forge test --gas-report

## Regenerate the committed gas snapshot file (.gas-snapshot).
snapshot:
	forge snapshot

## Rewrite Solidity sources in place using the [fmt] rules in foundry.toml.
fmt:
	forge fmt

## Verify formatting without writing (this is what CI runs).
fmt-check:
	forge fmt --check

## Run the Slither static analyser locally (https://github.com/crytic/slither).
slither:
	slither . --solc-version 0.8.18

## Remove build artifacts and caches.
clean:
	forge clean
