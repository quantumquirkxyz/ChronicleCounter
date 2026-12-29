# ChronicleCounter — Proposal Voting Contract

## Overview

`contracts/core/ProposalContract.sol` is the active implementation. `contracts/legacy/ChronicleCounter.sol` is preserved read-only for historical reference and is not part of deployment or active testing.

`contracts/core/ProposalContract.sol` is the active contract. `contracts/legacy/ChronicleCounter.sol` is read-only historical code and is not deployed or covered by the active test suite.

The owner creates proposals with `create(title, description, totalVoteToEnd)`. Anyone can cast one `vote(id, choice)`, where `choice` is `Pass (0)`, `Approve (1)`, or `Reject (2)`. A proposal ends at its vote limit, or the owner can call `terminateProposal(id)`. Approval passes only when `approve > reject + pass`.

## API

- Queries: `getProposal(id)`, `getCurrentProposal()`, `proposalCount()`, `hasVoted(id, voter)`, `owner()`, `pendingOwner()`.
- Ownership: `transferOwnership(newOwner)` starts a two-step transfer; `acceptOwnership()` completes it.
- Voting rule: `isStrictMajority(approve, reject, pass)`.
- Enums: `VoteChoice` and `ProposalStatus` (`None`, `Active`, `Ended`, `Terminated`).
- Custom errors: `InvalidVoteLimit`, `EmptyTitle`, `ProposalNotFound`, `ProposalNotActive`, `AlreadyVoted`, `ZeroAddress`, `Unauthorized`.
- Events: `ProposalCreated`, `Voted`, `ProposalEnded`, `ProposalTerminated`, `OwnershipTransferStarted`, `OwnershipTransferred`.

The getters return an empty struct with `ProposalStatus.None` when a proposal is not found or when `proposalCount == 0`.

## Dependencies

There are zero third-party Solidity runtime dependencies. `lib/forge-std` v1.18.0, pinned by `.gitmodules`/`foundry.lock`, is used only for development, tests, and scripts.

## Repository layout

The active contract is `contracts/core/ProposalContract.sol`; `contracts/legacy/ChronicleCounter.sol` is preserved read-only for history. `contracts/interfaces/IProposalContract.sol` defines the public API. `contracts/libraries/.gitkeep` is retained as an empty reserved directory marker.

## Getting started

Install [Foundry](https://getfoundry.sh), then:

```bash
forge build
forge test -vv
```

## Testing and gas snapshots

```bash
forge test -vv
forge coverage
forge snapshot
make test
make snapshot
make gas-report
```

The committed `.gas-snapshot` protects the recorded gas of `create`, `vote`, `terminateProposal`, and ownership operations.

## Static analysis

```bash
slither . --solc-version 0.8.18
make slither
```

Slither runs in CI and reports SARIF results. The current CI uses `actions/checkout@v7` and CodeQL Action v4 for SARIF upload.

## Current verification

The latest green CI run reports 13 tests passing and 96.15% line coverage for `ProposalContract.sol`.

## Deployment

For a Remix smoke test, open `contracts/core/ProposalContract.sol`, compile with Solidity 0.8.18, deploy through Injected Provider - MetaMask, then call `create`, `vote(id, choice)`, `getCurrentProposal()`, and `terminateProposal(id)` as appropriate.

Use Remix with Solidity 0.8.18, or configure `RPC_URL` and `PRIVATE_KEY` and run:

```bash
RPC_URL=<your testnet RPC endpoint> PRIVATE_KEY=<your signing key> forge script script/Deploy.s.sol:Deploy --rpc-url $RPC_URL --broadcast
```

## Security

This project is unaudited and educational/portfolio software. Do not use it with real funds. See [SECURITY.md](SECURITY.md).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md), run the checks above, and update documentation/NatSpec when public behavior changes.

## License

MIT — see [LICENSE](LICENSE).
