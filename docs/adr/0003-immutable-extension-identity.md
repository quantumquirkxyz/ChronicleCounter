# ADR-0003: immutable extension identity

- Status: Proposed
- Phase: 3
- Related issue: #12

## Decision

Each published workflow definition version stores exact extension references: kind, implementation address, version, and code hash when available. Existing versions never resolve through a mutable "latest" pointer.

A new implementation requires a new extension version and, when necessary, a new workflow definition version.

## Invariants

- Published references cannot be edited.
- Extension lookup is deterministic.
- An existing instance cannot silently change implementation.
- Extension calls are bounded by explicit resource policy.

## Rejected alternative

Mutable registries with transparent latest-version resolution are rejected because they make historical execution non-reproducible and allow behavior substitution.
