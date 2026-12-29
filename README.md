# ChronicleCounter — Proposal Voting Contract

## Overview

`ProposalContract` is a small Solidity contract for structured on-chain proposal voting. Proposals are created with a short title, a longer description, and a vote limit; participants then vote approve (`1`), reject (`2`), or pass (`0`) until the limit is reached or the owner terminates the proposal. After every counted vote the contract recomputes the proposal's state with a custom strict-majority rule, so a proposal only passes when approve votes outweigh all other votes combined. The owner can also terminate an active proposal and transfer ownership.

## Design Decisions

- **Why the `Proposal` struct has a `title` field:** each proposal carries a short `title` (stored as the first field) in addition to its longer `description`, so proposals can be identified quickly in lists, dashboards, and event readers without reading the full description text.
- **Why the voting rule is a strict majority:** a proposal passes only if `approve * 2 > approve + reject + pass`, and returns `false` when total votes are zero. Reject and pass votes both count against approval. This rule is a single arithmetic comparison that is trivial to audit, it is deterministic (no ties, no rounding, no time-based effects), and it cannot be diluted by a large number of pass votes, because every non-approve vote increases the required approve threshold.
- **Access control model:** ownership powers are restricted to the owner through `onlyOwner` — `create` opens a proposal, `setOwner` transfers ownership and `terminateProposal` closes the active proposal. Voting is guarded by the `active` modifier (the current proposal must still be active) and the `newVoter` modifier (one vote per address per round). This keeps proposal creation owner-only, matching the owner-centric governance model.

## Security Assumptions and Limitations

- The owner is trusted to create, terminate and transfer ownership; all three actions are enforced on-chain by the `onlyOwner` modifier.
- Voter uniqueness is tracked in the `voted_addresses` array and is reset to `[owner]` when a proposal ends by reaching its vote limit. Termination by the owner closes the proposal but does not reset that array.
- Invalid vote choices: `vote` reverts on any `choice` outside `0`, `1` and `2`. This was added during hardening — previously an out-of-range choice was silently accepted, recorded the caller in `voted_addresses` and burned that address's single allowed vote without counting anything.
- Known limitations / future work: no timelock on owner actions, no delegation, and no snapshotting of voting power (the model is one address, one vote).
- This contract has not been audited. Do not use it with real funds.

## Repository Structure

```
.
├── contracts/
│   └── ProposalContract.sol    # Voting contract (Solidity ^0.8.18)
├── test/
│   └── ProposalContract.t.sol  # Foundry unit tests and fuzz test
├── script/
│   └── Deploy.s.sol            # Minimal Foundry deployment script
├── .github/
│   └── workflows/
│       └── test.yml            # CI: forge build + forge test -vv
├── ChronicleCounter.sol        # Standalone counter contract (not part of the Foundry setup)
├── foundry.toml                # Foundry configuration (solc 0.8.18)
├── LICENSE                     # MIT license
└── README.md
```

## Getting Started

Local development uses [Foundry](https://getfoundry.sh):

```bash
git clone https://github.com/quantumquirkxyz/ChronicleCounter.git
cd ChronicleCounter
forge build
forge test -vv
```

## Deployment

Deploy manually via Remix + MetaMask:

1. Open https://remix.ethereum.org.
2. Create `contracts/ProposalContract.sol` in the Remix file explorer and paste the file from this repository.
3. Compile with Solidity 0.8.18.
4. In **Deploy & Run Transactions**, select **Injected Provider - MetaMask**.
5. Switch MetaMask to an EVM-compatible testnet (for example Ethereum Sepolia or BNB Chain Testnet).
6. Deploy and copy the deployed contract address.

## Deployed Contract Address

<TO_BE_FILLED_BY_USER>
<!-- Replace the placeholder above with the deployed contract address after deploying via Remix + MetaMask. -->

## Testing in Remix (manual smoke test)

1. Deploy the contract.
2. Call `create(title, description, total_vote_to_end)`.
3. From different accounts, call `vote(1)` (approve), `vote(2)` (reject), and `vote(0)` (pass).
4. Call `getCurrentProposal()` and confirm the vote counters and `current_state` follow the strict-majority rule.
5. Call `isVoted(address)` for an address that voted and for one that did not.
6. Call `terminateProposal()`, then call `vote(...)` again and confirm it reverts because the proposal is no longer active.

Note: the deploying account is recorded in `voted_addresses` at construction, so use non-owner accounts for the test votes.

## License

MIT — see [LICENSE](LICENSE).
