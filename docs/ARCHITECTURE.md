# Architecture

This document describes how `ProposalContract` stores data, how a proposal moves through its
lifecycle, and how the custom voting rule decides an outcome.

## Data model

### `Proposal` struct

```solidity
struct Proposal {
    string title;               // first field: short identifier for lists and dashboards
    string description;         // the full text of the proposal
    uint256 approve;            // running count of approve votes (choice 1)
    uint256 reject;             // running count of reject votes (choice 2)
    uint256 pass;               // running count of pass votes (choice 0)
    uint256 total_vote_to_end;  // vote limit at which the proposal auto-deactivates
    bool current_state;         // cached result of the voting rule
    bool is_active;             // whether voting is still open
}
```

`title` is deliberately the first field so a proposal can be identified at a glance in lists,
event consumers, and dashboards without decoding the full `description`.

### `proposal_history` mapping

```solidity
mapping(uint256 => Proposal) proposal_history;
```

Proposals are stored by an internal `counter` that is incremented at the start of `create`, so
ids begin at `1`. `getCurrentProposal()` reads `proposal_history[counter]` — the proposal being
voted on right now — while `getProposal(id)` reads any stored proposal by id.

Because the mapping is unbounded and Solidity mappings return the zero value for unset keys,
reading an id that was never created returns a zero-initialized `Proposal` rather than reverting.

### `voted_addresses` array

```solidity
address[] private voted_addresses;
```

This array is the voter-uniqueness ledger for the current voting round. The owner is pushed into
it by the constructor, and every successful `vote` pushes the caller. `isVoted(address)` performs
a linear scan over it and backs the `newVoter` modifier.

The array is **reset to `[owner]`** when a proposal reaches `total_vote_to_end`, which reopens
participation for the next proposal. It is **not** reset by `terminateProposal`.

### Ownership

`owner` is set to the deployer in the constructor. The `onlyOwner` modifier guards `create`,
`setOwner`, and `terminateProposal`.

## Proposal lifecycle

```
                 create(title, description, total_vote_to_end)
                                   |
                                   v
                        +---------------------+
                        |      CREATED        |  is_active = true
                        | current_state = false|  approve/reject/pass = 0
                        +---------------------+
                                   |
                 vote(1) / vote(2) / vote(0)      <-- active + newVoter
                                   |
                                   v
                     calculateCurrentState()
                     current_state = rule(...)
                                   |
              +--------------------+--------------------+
              |                                         |
   total votes == total_vote_to_end            terminateProposal()
              |                                         |
              v                                         v
   +----------------------+                  +----------------------+
   | AUTO-DEACTIVATED     |                  | TERMINATED           |
   | is_active = false    |                  | is_active = false    |
   | voted_addresses =    |                  | voted_addresses      |
   |   [owner]            |                  |   unchanged          |
   +----------------------+                  +----------------------+
              |                                         |
              +--------------------+--------------------+
                                   |
                                   v
                        next create() starts a
                        fresh voting round
```

1. **Create** — the owner calls `create`. The `counter` increments, a zero-voted, active
   proposal is stored under the new id, and `ProposalCreated` is emitted.
2. **Vote** — while `is_active` is true and the caller has not voted this round, `vote`
   increments one counter, recomputes `current_state`, emits `Voted`, and records the caller.
3. **State calculation** — after every counted vote the custom rule below is applied and its
   result is cached in `current_state`.
4. **End** — the proposal closes either by reaching `total_vote_to_end` (auto-deactivation,
   which also resets `voted_addresses` to `[owner]`) or by the owner calling
   `terminateProposal` (which emits `ProposalTerminated` and leaves `voted_addresses`
   untouched).
5. **Next round** — a subsequent `create` starts again from step 1.

Ownership can be moved at any time with `setOwner`, which emits `OwnershipTransferred`.

## The strict-majority voting rule

`calculateCurrentState()` implements a single custom rule:

> A proposal passes only if `approve * 2 > approve + reject + pass`.
> When no votes have been cast, it returns `false`.

Equivalently: approve votes must be a **strict majority of all cast votes**. Reject and pass
votes both count against approval, and the `total == 0` case is handled explicitly so an empty
proposal is never marked as passed.

Why this rule:

- **Simple to audit** — one integer comparison, no branches on time, no rounding, no oracle.
- **Deterministic** — no ties: with an even split the approve side must exceed half outright.
- **Not dilutable by abstention** — every pass or reject vote raises the number of approve votes
  required, so a large block of pass votes cannot carry a proposal.

### Worked example

Suppose a proposal receives **2 approve, 1 reject, and 3 pass** votes.

```
approve * 2            = 2 * 2 = 4
approve + reject + pass = 2 + 1 + 3 = 6
4 > 6 ?  ->  false  ->  proposal does not pass
```

Even though approve is the single largest individual bucket (2 of 6), it is not a strict majority,
so `current_state` stays `false`.

Now add two more approve votes — **4 approve, 1 reject, 3 pass**:

```
approve * 2            = 4 * 2 = 8
approve + reject + pass = 4 + 1 + 3 = 8
8 > 8 ?  ->  false  ->  proposal still does not pass
```

Exactly half is not enough; the rule requires more than half. One more approve vote — **5 approve,
1 reject, 3 pass**:

```
approve * 2            = 5 * 2 = 10
approve + reject + pass = 5 + 1 + 3 = 9
10 > 9 ?  ->  true   ->  proposal passes
```

And with **0 approve, 0 reject, 0 pass**, `total == 0` short-circuits to `false`.

## Events

| Event | Emitted by | Meaning |
| --- | --- | --- |
| `ProposalCreated(id, creator, title, total_vote_to_end)` | `create` | A new proposal was stored. |
| `Voted(proposalId, voter, choice, totalVotes)` | `vote` | A vote was counted (emitted after the counters update, before the deactivation check). |
| `ProposalTerminated(proposalId, terminatedBy)` | `terminateProposal` | The owner closed the proposal. |
| `OwnershipTransferred(previousOwner, newOwner)` | `setOwner` | Ownership moved. |

Off-chain systems can index these events to build dashboards without replaying every transaction.

## Known structural limitations

- No timelock on owner actions, no delegation, no snapshotting of voting power.
- `voted_addresses` is a linear-scan array; uniqueness checks are O(n) in the number of voters.
- One address, one vote — voting power is not weighted.
- The contract is unaudited; see [SECURITY.md](../SECURITY.md).
