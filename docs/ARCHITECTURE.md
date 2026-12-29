# Architecture

`ProposalContract` is an owner-administered, one-address-one-vote proposal system. Proposals are independent and addressed by monotonically increasing IDs.

```mermaid
stateDiagram-v2
    [*] --> None
    None --> Active: create
    Active --> Ended: vote reaches limit
    Active --> Terminated: owner terminate
```

Voter membership uses `mapping(proposalId => mapping(voter => bool))`, making reads and writes O(1). The legacy `voted_addresses` array required O(n) scans and was therefore removed from the active contract. Proposal counters are bounded by `totalVoteToEnd`; a strict majority is `approve > reject + pass`, with overflow-safe handling.

Ownership uses a two-step transfer (`transferOwnership`, then `acceptOwnership`) to prevent accidental transfers to an unusable address. The owner-only administration model is intentional for this educational portfolio scope; there is no token-weighted governance, delegation, timelock, or proxy.

The contract is unaudited and should not secure real funds.
