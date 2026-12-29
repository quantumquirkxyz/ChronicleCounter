# ChronicleCounter — Proposal Voting Contract

## Overview

`ProposalContract` is a small Solidity contract for structured on-chain proposal voting. The owner creates proposals with a short title, a longer description, and a vote limit; participants then vote approve (`1`), reject (`2`), or pass (`0`) until the limit is reached or the owner terminates the proposal. After every counted vote the contract recomputes the proposal's state with a custom strict-majority rule, so a proposal only passes when approve votes outweigh all other votes combined. Every lifecycle change is announced through events, and the owner can terminate an active proposal or transfer ownership at any time.

## Features

- **Lifecycle events** — `ProposalCreated`, `Voted`, `ProposalTerminated`, and `OwnershipTransferred` are emitted at each state change so indexers and dashboards can rebuild the full history without replaying transactions.
- **Access control** — `create`, `setOwner`, and `terminateProposal` are restricted to the owner with the `onlyOwner` modifier; voting is guarded by the `active` modifier (the proposal must still be open) and the `newVoter` modifier (one vote per address per round).
- **Custom voting rule** — a proposal passes only if `approve * 2 > approve + reject + pass`, and returns `false` when no votes have been cast.
- **Query functions** — `getCurrentProposal()`, `getProposal(id)`, and `isVoted(address)` expose the current proposal, any stored proposal, and voter membership as read-only calls.
- **Vote limit and auto-close** — a proposal deactivates itself as soon as `total_vote_to_end` counted votes are reached, and reopens participation for the next round by resetting the voter registry.
- **Input validation** — `vote` rejects any choice outside `0`, `1`, and `2`, so a mistyped value can never consume a voter's single allowed vote.

## Design Decisions

- **Why the `Proposal` struct has a `title` field:** each proposal carries a short `title` (stored as the first field) in addition to its longer `description`, so proposals can be identified quickly in lists, dashboards, and event readers without reading the full description text.
- **Why the voting rule is a strict majority:** a proposal passes only if `approve * 2 > approve + reject + pass`, and returns `false` when total votes are zero. Reject and pass votes both count against approval. This rule is a single arithmetic comparison that is trivial to audit, it is deterministic (no ties, no rounding, no time-based effects), and it cannot be diluted by a large number of pass votes, because every non-approve vote increases the required approve threshold. A worked example lives in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
- **Access control model:** ownership powers are restricted to the owner through `onlyOwner` — `create` opens a proposal, `setOwner` transfers ownership and `terminateProposal` closes the active proposal. Voting is guarded by the `active` modifier (the current proposal must still be active) and the `newVoter` modifier (one vote per address per round). This keeps proposal creation owner-only, matching the owner-centric governance model.

## Access Control Matrix

| Function | Owner | Any address |
|-------------------|-------|-------------|
| create            |  ✔   |      ✘      |
| vote              |  ✘¹  |      ✔²     |
| terminateProposal |  ✔   |      ✘      |
| setOwner          |  ✔   |      ✘      |
| isVoted           |  ✔   |      ✔      |
| getCurrentProposal|  ✔   |      ✔      |
| getProposal       |  ✔   |      ✔      |

¹ The owner address is pushed into `voted_addresses` by the constructor and the array is only ever
reset to `[owner]`, so `vote` always reverts for the registered owner with
`"Address has already voted"`. Ownership transferred with `setOwner` does not change that list: a
new owner who has not voted yet can vote, while the original owner still cannot.
² Any address may vote, provided the current proposal is still active (`active` modifier) and that
address has not voted in the current round (`newVoter` modifier).

Why each restricted function is restricted:

- **`create`** — only the owner may open proposals, so the agenda cannot be spammed by arbitrary
  addresses and every proposal carries the owner's intent.
- **`terminateProposal`** — closing a live vote would silently decide its outcome, so the owner
  alone may end a proposal (it must also still be active).
- **`setOwner`** — transferring ownership hands over every owner power at once, so only the current
  owner may perform it.

## Security Assumptions and Limitations

- The owner is trusted to create, terminate and transfer ownership; all three actions are enforced on-chain by the `onlyOwner` modifier.
- Voter uniqueness is tracked in the `voted_addresses` array and is reset to `[owner]` when a proposal ends by reaching its vote limit. Termination by the owner closes the proposal but does not reset that array.
- Invalid vote choices: `vote` reverts on any `choice` outside `0`, `1` and `2`. This was added during hardening — previously an out-of-range choice was silently accepted, recorded the caller in `voted_addresses` and burned that address's single allowed vote without counting anything.
- Reading a proposal id that was never created returns a zero-initialized struct rather than reverting, because `proposal_history` is an unbounded mapping.
- Known limitations / future work: no timelock on owner actions, no delegation, and no snapshotting of voting power (the model is one address, one vote). See [Roadmap / Future Work](#roadmap--future-work).
- This contract has not been audited. Do not use it with real funds. Full details in [SECURITY.md](SECURITY.md).

## Repository Structure

> `contracts/legacy/ChronicleCounter.sol` is a legacy standalone counter contract kept for historical reference only; it is not covered by the test suite or the deployment script.
> `contracts/libraries/` is an empty folder (kept by a `.gitkeep`) reserved for pure/helper logic extracted from the contract in the future; there is no helper logic to move there yet.

```
.
├── contracts/
│   ├── core/
│   │   └── ProposalContract.sol       # Main voting contract (Solidity ^0.8.18)
│   ├── interfaces/
│   │   └── IProposalContract.sol      # External interface: struct, events, function signatures
│   ├── libraries/
│   │   └── .gitkeep                   # Reserved for future extracted helper logic
│   └── legacy/
│       └── ChronicleCounter.sol       # Legacy standalone counter (historical reference)
├── test/
│   ├── GasSnapshot.t.sol              # Gas snapshot tests for create/vote/terminate/setOwner
│   └── ProposalContract.t.sol         # Foundry unit, event, access-control and fuzz tests
├── script/
│   └── Deploy.s.sol                   # Foundry deployment script (RPC_URL / PRIVATE_KEY from env)
├── docs/
│   └── ARCHITECTURE.md                # Data model, lifecycle and voting rule explained
├── .github/
│   └── workflows/
│       └── test.yml                   # CI: fmt check, build, tests, coverage, Slither
├── .editorconfig                      # Editor settings (4-space Solidity indent, LF)
├── .gas-snapshot                      # Committed gas snapshot written by `forge snapshot`
├── .gitignore                         # Ignores out/, cache/, broadcast/, .env, node_modules/
├── CHANGELOG.md                       # Keep a Changelog format
├── CODE_OF_CONDUCT.md                 # Contributor Covenant v2.1
├── CONTRIBUTING.md                    # Development workflow and PR expectations
├── LICENSE                            # MIT license
├── Makefile                           # build / test / coverage / gas-report / snapshot / fmt / slither / clean
├── README.md
├── SECURITY.md                        # Private vulnerability reporting and scope
└── foundry.toml                       # Foundry config (solc 0.8.18, fmt rules)
```

## Getting Started

Local development uses [Foundry](https://getfoundry.sh). The repository vendors no third-party
Solidity dependencies, so there is nothing to install beyond Foundry itself.

1. Install Foundry:

   ```bash
   curl -L https://foundry.paradigm.xyz | bash
   foundryup
   ```

2. Clone the repository and enter it:

   ```bash
   git clone https://github.com/quantumquirkxyz/ChronicleCounter.git
   cd ChronicleCounter
   ```

3. Build and test:

   ```bash
   forge build
   forge test -vv
   ```

See [CONTRIBUTING.md](CONTRIBUTING.md) for formatting, testing and pull-request conventions.

## Testing

```bash
forge test -vv               # run the full test suite with verbose output
forge coverage               # print a coverage summary (informational, no threshold enforced)
forge snapshot               # re-run the suite and rewrite .gas-snapshot
make test                    # same as forge test -vv, via the Makefile
```

The suite covers proposal creation and its access control, vote counting for all three choices,
double-voting and inactive-proposal reverts, auto-deactivation at the vote limit, event emission
for all four events, getter behaviour, and three fuzz tests for the strict-majority rule — two
count-based ones and a sequence invariant that re-checks the rule after every vote of a fuzzed
vote sequence.

Run `forge fmt` before committing to satisfy the formatting check that CI enforces.

## Gas Snapshots

A committed [`.gas-snapshot`](.gas-snapshot) records the gas used by every test, so gas
regressions show up as a diff in pull requests.

```bash
forge snapshot               # re-run all tests and rewrite .gas-snapshot
forge test --gas-report      # per-function gas table (min/avg/max per function)
make snapshot                # same as forge snapshot, via the Makefile
make gas-report              # same as forge test --gas-report, via the Makefile
```

The snapshot file lives at the repository root (`.gas-snapshot`) and is committed. The four
`test_gas_*` tests in [`test/GasSnapshot.t.sol`](test/GasSnapshot.t.sol) isolate one
state-changing call each — `create`, `vote`, `terminateProposal`, and `setOwner` — so their
entries are directly comparable between runs; the prerequisite proposal for `vote` and
`terminateProposal` is created in `setUp`, whose gas is excluded from the recorded value.

To review a change, run `forge snapshot` and inspect `git diff .gas-snapshot`.

## Static Analysis

[Slither](https://github.com/crytic/slither) runs automatically in CI on every push and pull
request, and fails the build only on **high-severity** findings.

To run it locally:

```bash
slither . --solc-version 0.8.18
```

or, if you have the Makefile targets available:

```bash
make slither
```

## Deployment

Deploy manually via Remix + MetaMask:

1. Open https://remix.ethereum.org.
2. Create `contracts/core/ProposalContract.sol` in the Remix file explorer and paste the file from this repository.
3. Compile with Solidity 0.8.18.
4. In **Deploy & Run Transactions**, select **Injected Provider - MetaMask**.
5. Switch MetaMask to an EVM-compatible testnet (for example Ethereum Sepolia or BNB Chain Testnet).
6. Deploy and copy the deployed contract address.

The deploying account becomes the `owner`, so it is also the only account that can call `create`
and `terminateProposal`.

Alternatively, with Foundry and the environment variables set (never commit their values):

```bash
RPC_URL=<your testnet RPC endpoint> PRIVATE_KEY=<your signing key> \
  forge script script/Deploy.s.sol:Deploy --rpc-url $RPC_URL --broadcast
```

## Deployed Contract Address

<TO_BE_FILLED_BY_USER>
<!-- Replace the placeholder above with the deployed contract address after deploying via Remix + MetaMask. -->

## Testing in Remix (manual smoke test)

1. Deploy the contract.
2. From the owner account, call `create(title, description, total_vote_to_end)`.
3. From different accounts, call `vote(1)` (approve), `vote(2)` (reject), and `vote(0)` (pass).
4. Call `getCurrentProposal()` and confirm the vote counters and `current_state` follow the strict-majority rule.
5. Call `isVoted(address)` for an address that voted and for one that did not.
6. Call `terminateProposal()`, then call `vote(...)` again and confirm it reverts because the proposal is no longer active.

Note: the deploying account is recorded in `voted_addresses` at construction, so use non-owner accounts for the test votes.

## Contributing

Contributions are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) for the development
workflow, commit conventions, and pull-request expectations, and
[CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) for how we expect everyone in the community to behave.

## Security

This contract is unaudited and must not be used with real funds. To report a vulnerability
privately, use GitHub Security Advisories as described in [SECURITY.md](SECURITY.md) — please
do not open a public issue.

## Changelog

Notable changes are documented in [CHANGELOG.md](CHANGELOG.md).

## Roadmap / Future Work

- **Timelock on owner actions** — delay `terminateProposal`, `setOwner`, and `create` so
  participants can react before they take effect.
- **Delegation of votes** — let token holders delegate their voting power to a representative.
- **Snapshotting of voting power** — count voting power at a fixed block instead of relying on
  one-address-one-vote, so late transfers cannot influence a live proposal.
- **Front-end dashboard** — a small web UI that indexes the contract's events and renders live
  proposals, vote tallies, and results.

## License

MIT — see [LICENSE](LICENSE).

## Engineering Highlights

The active implementation uses O(1) voter tracking, interface inheritance, custom errors, overflow-safe strict majority, two-step ownership, lifecycle events, fuzz/invariant tests, and CI gates for formatting, sizes, snapshots, coverage, and Slither SARIF. `contracts/legacy/ChronicleCounter.sol` is preserved unchanged as the original starting point.

This is an unaudited educational/portfolio contract. Do not use it with real funds.
