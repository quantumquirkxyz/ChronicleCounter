# Chronicle release policy

## Versioning

Chronicle uses semantic versioning for released framework interfaces:

- MAJOR: incompatible public interface, storage, lifecycle, or trust-model changes.
- MINOR: backward-compatible framework capability or new extension interface.
- PATCH: backward-compatible defect fix or documentation correction.

Before the first workflow-framework release, repository changes are classified as:

- `stable`: proposal contract and its interface;
- `experimental`: quantitative modules and unreleased workflow modules;
- `historical`: legacy sources.

## Required release evidence

A release candidate must identify:

- source commit and tag;
- Solidity compiler, EVM target, Foundry, and dependency revisions;
- ABI and bytecode for deployed contracts;
- storage layout for stateful contracts;
- test, fuzz, invariant, coverage, gas, and static-analysis results;
- dependency and artifact checksums;
- migration notes for every public or storage change;
- deployment network, chain ID, addresses, and verification links when deployed.

## Reproducibility

Correctness and release checks must not depend on live RPC data, wall-clock time, unpinned dependencies, or uncontrolled network calls. Generated artifacts must be traceable to the source revision and configuration that produced them.

## Release gates

A release is blocked when:

- stable ABI or storage changes lack an approved migration;
- required tests or static analysis fail;
- an artifact cannot be reproduced;
- an extension reference can resolve to a different implementation;
- off-chain assumptions are presented as canonical on-chain state;
- security findings remain unresolved without a documented exception.

This policy is a baseline. Workflow-specific release criteria must be added before the first framework release.
