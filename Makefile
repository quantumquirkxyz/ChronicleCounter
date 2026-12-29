# Convenience targets for the common Foundry commands.
# Requires Foundry on PATH: https://getfoundry.sh

.PHONY: install build sizes test test-ci coverage gas-report snapshot snapshot-check fmt fmt-check slither deploy-dry-run clean
install:
	forge install foundry-rs/forge-std --no-commit

## Compile the contracts with Solidity 0.8.18.
build:
	forge build
sizes:
	forge build --sizes

## Run the full test suite with verbose output.
test:
	forge test -vv
test-ci:
	FOUNDRY_PROFILE=ci forge test -vv

## Print a coverage summary (informational only; no threshold is enforced).
coverage:
	forge coverage --report summary

## Print a per-function gas report for the whole test suite.
gas-report:
	forge test --gas-report

## Regenerate the committed gas snapshot file (.gas-snapshot).
snapshot:
	forge snapshot
snapshot-check:
	forge snapshot --check

## Rewrite Solidity sources in place using the [fmt] rules in foundry.toml.
fmt:
	forge fmt

## Verify formatting without writing (this is what CI runs).
fmt-check:
	forge fmt --check

## Run the Slither static analyser locally (https://github.com/crytic/slither).
slither:
	slither . --config-file slither.config.json
deploy-dry-run:
	forge script script/Deploy.s.sol:Deploy

## Remove build artifacts and caches.
clean:
	forge clean
