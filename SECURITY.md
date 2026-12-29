# Security Policy

Please report vulnerabilities privately through [GitHub Security Advisories](https://github.com/quantumquirkxyz/ChronicleCounter/security/advisories/new), not public issues or pull requests.

## Scope

The active contract is `contracts/core/ProposalContract.sol`; `contracts/legacy/ChronicleCounter.sol` is historical and out of scope. Reports may also cover the Foundry tests, deployment script, and CI configuration.

## Limitations

- This contract is unaudited and must not be used with real funds.
- The owner is trusted to create, terminate, and transfer ownership.
- Voting power is one address, one vote, with no snapshotting or delegation.
- The active implementation uses proposal-scoped O(1) voter tracking and two-step ownership transfer.

Only the latest commit on `main` is supported. Include the affected function, reproduction steps, compiler version, and impact when reporting.
