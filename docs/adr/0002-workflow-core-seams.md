# ADR-0002: workflow core seams

- Status: Proposed
- Phase: 3
- Related issue: #12

## Decision

Separate Chronicle's workflow core into a definition registry and an instance engine behind narrow interfaces. The registry owns immutable published versions; the engine owns instance creation, transitions, async request state, and canonical events.

The core exposes only lifecycle operations and hides validation, authorization, replay protection, and event bookkeeping behind those interfaces.

## Invariants

- An instance references one exact published definition version.
- Instance storage is isolated by instance identifier.
- A transition commits state atomically or not at all.
- The core does not import ProposalContract, Quant, or legacy modules.

## Rejected alternative

A single domain-specific proposal contract is rejected because it would be shallow for generic workflows and would break the existing contract's compatibility surface.
