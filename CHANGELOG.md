# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Lifecycle events on `ProposalContract`: `ProposalCreated`, `Voted`, `ProposalTerminated`, and
  `OwnershipTransferred`, each with NatSpec documentation and emitted from the corresponding
  state-changing function.
- Owner-only proposal creation: `create` now carries the `onlyOwner` modifier, matching the
  owner-centric governance model documented in the README.
- Explicit input validation in `vote`: any `choice` outside `0`, `1` and `2` reverts before the
  caller is recorded, so a mistyped choice can no longer consume a voter's single allowed vote.
- Event emission tests (`vm.expectEmit`), consolidated access-control tests, voting edge-case
  tests (invalid choice, `total_vote_to_end == 1`, voting after `terminateProposal`), a test for
  reading a non-existent proposal id, and a second fuzz test asserting the proposal is never
  marked passed without a strict majority.
- A sequence invariant fuzz test that re-checks the strict-majority rule after every vote of an
  arbitrary fuzzed vote sequence, and that verifies a proposal deactivates exactly at its vote
  limit.
- `forge fmt --check` and `forge coverage --report summary` steps in CI, plus a separate Slither
  job (`crytic/slither-action@v0.4.2`) that fails only on high-severity findings.
- Contributor documentation: `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`,
  `CHANGELOG.md`, and `docs/ARCHITECTURE.md`.
- Developer tooling: `Makefile` with `build`, `test`, `coverage`, `gas-report`, `snapshot`, `fmt`,
  `fmt-check`, `slither` and `clean` targets, and `.editorconfig`.
- `[fmt]` configuration in `foundry.toml` (`line_length = 120`, `tab_width = 4`).
- Gas snapshots: dedicated `test_gas_*` tests for `create`, `vote`, `terminateProposal` and
  `setOwner`, plus a committed `.gas-snapshot` file and a `Gas Snapshots` README section.
- `contracts/interfaces/IProposalContract.sol`, the external interface (struct, events and
  function signatures) for integrations.
- An `Access Control Matrix` table in the README, with a one-line rationale per restricted
  function.

### Changed

- `script/Deploy.s.sol` now reads `RPC_URL` and `PRIVATE_KEY` from environment variables by name
  and reverts with a clear message when they are missing; no credential is stored in the
  repository.
- `README.md` expanded with features, testing, static analysis, gas snapshots, access control
  matrix, contributing, security, changelog and roadmap sections.
- The legacy `ChronicleCounter.sol` counter contract moved to `contracts/legacy/`.
- `ProposalContract.sol` moved to `contracts/core/ProposalContract.sol` to follow the common
  Foundry layout; test and script imports were updated, and `contracts/libraries/` was added as
  a reserved folder for future extracted helper logic.

## [0.1.0] - 2026-12-28

Initial release of the proposal voting contract.

### Added

- `ProposalContract` (Solidity `^0.8.18`) with the `Proposal` struct whose first field is a short
  `title`, followed by `description`, the `approve`/`reject`/`pass` counters,
  `total_vote_to_end`, `current_state`, and `is_active`.
- Proposal storage in the `proposal_history` mapping keyed by an incrementing `counter`, with
  `getCurrentProposal()` and `getProposal(id)` read access.
- `create` to open a proposal with a title, a description, and a vote limit.
- `vote(uint8 choice)` accepting `1` (approve), `2` (reject) and `0` (pass), guarded by the
  `active` and `newVoter` modifiers so a proposal must be open and each address votes once per
  round.
- Auto-deactivation when `total_vote_to_end` is reached, resetting `voted_addresses` to
  `[owner]`.
- `terminateProposal()` to close the current proposal, restricted to the owner.
- `setOwner(address)` to transfer ownership, restricted to the owner.
- The custom `calculateCurrentState()` rule: a proposal passes only if
  `approve * 2 > approve + reject + pass`, and returns `false` when no votes have been cast.
- `isVoted(address)` membership query over `voted_addresses`.
- Foundry configuration (`foundry.toml`), unit and fuzz test suite, deployment script, GitHub
  Actions workflow, MIT `LICENSE`, and `.gitignore`.

## 0.2.0

Breaking API redesign: explicit proposal IDs, VoteChoice/ProposalStatus enums, custom errors, O(1) voter mapping, lifecycle events, and two-step ownership.
