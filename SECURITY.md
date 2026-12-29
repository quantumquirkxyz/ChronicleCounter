# Security Policy

## Reporting a vulnerability

Please **do not** report security vulnerabilities through public GitHub issues, pull requests, or
discussions.

Report them privately using
[GitHub Security Advisories](https://github.com/quantumquirkxyz/ChronicleCounter/security/advisories/new)
("Report a vulnerability" on the repository's Security tab). A private advisory reaches only the
repository maintainers, keeps the discussion confidential until a fix is available, and lets us
coordinate disclosure.

If the repository's private vulnerability reporting is unavailable, contact the maintainers
directly through [GitHub](https://github.com/quantumquirkxyz) and ask for a private channel before
sharing any details.

When reporting, include as much of the following as you can:

- a description of the issue and its impact,
- the affected contract and function,
- steps or a proof of concept to reproduce it,
- the Solidity compiler version used (`^0.8.18`),
- any suggested fix or mitigation.

We will acknowledge the report, keep you informed of progress, and agree on a disclosure timeline
before any public announcement.

## Scope

In scope:

- `contracts/core/ProposalContract.sol` — the proposal voting contract, including its access control,
  voting rule, proposal lifecycle, and emitted events.
- The Foundry test suite, deployment script, and CI configuration in this repository.

Out of scope:

- The legacy `ChronicleCounter` counter contract under `contracts/legacy/`, which is retained
  only for historical reference and is not covered by the test suite or the deployment script.
- Third-party dependencies, tooling, and infrastructure (Foundry, GitHub Actions runners, Remix
  IDE, wallets).
- Social engineering, physical attacks, and denial-of-service against nodes or the network rather
  than against this contract's logic.
- Issues that require a privileged position we do not grant (there is no admin key beyond the
  contract's `owner`).

## Important limitations

- **This contract is unaudited.** It has not been reviewed by a third-party security firm and has
  no formal audit report.
- **Do not use it with real funds.** It is provided as-is for education, experimentation, and
  testnet use. Deploying it with value at risk is strongly discouraged.
- The owner is fully trusted: the owner can create proposals, terminate them at any time, and
  transfer ownership. There is no timelock, no multisig requirement, and no pause mechanism beyond
  `terminateProposal`.
- Voting power is one address, one vote, with no snapshotting and no delegation. `voted_addresses`
  is a plain array, so uniqueness is enforced by linear scan rather than by a dedicated mapping.

See [README.md](README.md) for the full list of security assumptions and limitations.

## Supported versions

Only the latest commit on the `main` branch is supported. Please update before reporting an issue
so that we are not investigating an already-resolved problem.

## Disclosure policy

We aim to release a fix and a public advisory as soon as the issue is confirmed and a patched
version is ready. We credit reporters who wish to be acknowledged, unless they prefer to remain
anonymous.

## Scope update

The active contract uses proposal-scoped O(1) voter tracking, rejects zero vote limits and empty titles, protects ownership with a two-step transfer, and uses overflow-safe strict-majority arithmetic. The legacy contract remains historical and unaudited.
