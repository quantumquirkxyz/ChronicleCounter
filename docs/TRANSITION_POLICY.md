# Chronicle MVP Transition Policy

## Canonical authority

The workflow contract is the only authority that may mutate instance state. Off-chain workers are submitters, not state authorities.

## Authorization

The MVP permits the instance creator to submit transitions. A future role or signature policy must be introduced behind a dedicated interface and must not weaken instance isolation.

## Idempotency

Every transition includes a non-zero actionHash. An actionHash can be consumed once per instance. Replaying a consumed actionHash reverts with ActionAlreadyUsed.

## Extension references

Definitions may pin an extension identity and version. The reference is metadata-only in this MVP; arbitrary extension execution is intentionally deferred until call limits, failure semantics, and verification policy are approved.

## State validation

The MVP validates non-zero state identifiers and preserves the current state until an authorized transition succeeds. A future state-graph module will validate allowed edges without changing the instance seam.

## Off-chain coordination

Indexers and workers may observe events, schedule work, and submit requests. They must rebuild from canonical events and cannot be treated as authoritative when their projection diverges.
