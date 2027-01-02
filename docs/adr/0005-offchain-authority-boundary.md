# ADR-0005: off-chain authority boundary

- Status: Proposed
- Phase: 3
- Related issue: #12

## Decision

Off-chain systems are projections and coordinators. They may index events, schedule tasks, call external systems, send notifications, and expose read-optimized APIs. They may not directly mutate canonical workflow state or reinterpret accepted transitions.

All write paths that affect canonical state terminate at the on-chain engine and are subject to its authorization and verification rules.

## Invariants

- The indexer can be rebuilt from canonical events.
- API data exposes canonical event/block references where relevant.
- Retries are idempotent and do not create duplicate canonical effects.
- External failures are observable and do not become implicit success.

## Rejected alternative

Allowing a privileged off-chain service to write state is rejected because it undermines auditability and creates a hidden trust boundary.
