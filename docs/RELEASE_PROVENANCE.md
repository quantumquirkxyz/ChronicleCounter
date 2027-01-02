# Release Provenance Requirements

Every Chronicle release must record:

- source commit and tag;
- Solidity compiler version;
- Foundry toolchain version;
- dependency commit hashes;
- ABI and bytecode checksums;
- storage-layout output;
- gas snapshot;
- unit, fuzz, invariant, and static-analysis results;
- generated artifact checksums;
- deployment chain ID and addresses, when applicable.

A release is not production-ready merely because CI is green. Independent security review and explicit approval remain required before real-value deployment.
