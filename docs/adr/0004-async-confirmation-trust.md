# ADR-0004: asynchronous confirmation trust

- Status: Proposed
- Phase: 3
- Related issue: #12

## Decision

Asynchronous work is represented by an on-chain request containing instance ID, definition version, action ID, request nonce, expiry, and result policy. Off-chain workers may coordinate work but cannot advance canonical state directly.

A confirmation is accepted only after request identity, expiry, replay status, extension identity, and the configured verification policy are checked on-chain.

## Invariants

- A request is consumed at most once.
- A confirmation cannot be rebound to another instance or action.
- Expired or unverified results do not mutate canonical state.
- Failure and timeout behavior are explicit in the definition policy.

## Rejected alternative

Trusting an indexer or worker database as authoritative is rejected because it creates an unreviewed authority outside the chain.
