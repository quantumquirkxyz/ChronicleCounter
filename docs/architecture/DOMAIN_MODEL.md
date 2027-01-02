# Chronicle domain model

- Status: Proposed
- Phase: 2 — Domain modeling
- Depends on: Phase 1 requirements and PR #9 scope constraints

## Core concepts

### WorkflowDefinition

A logical workflow identity. It is not executable by itself and does not mutate instance state.

### WorkflowDefinitionVersion

An immutable published version of a definition. It contains the state model, transition rules, resource limits, authorization policy, and exact extension references.

### ExtensionReference

An immutable reference to one extension implementation, including extension kind, implementation address, version, and code hash where applicable.

### WorkflowInstance

An isolated state container created from exactly one published definition version. Its definition reference never changes.

### Transition

A validated request to move an instance from one state to another. The engine validates authorization, current state, conditions, resource limits, and extension results before committing state.

### ExecutionRequest

A bounded request for off-chain or asynchronous work. It binds the instance, transition/action, request nonce, expiry, and expected extension identity.

### ExecutionConfirmation

A result accepted only if it satisfies the configured verification policy and matches the original request binding.

### ExecutionTrace

Canonical event and state evidence describing accepted transitions, requests, confirmations, failures, and terminal outcomes.

## Invariants

1. A definition version is immutable after publication.
2. An instance references one exact definition version.
3. Instance state is isolated from every other instance.
4. A transition cannot be accepted from an unexpected current state.
5. A request cannot be confirmed more than once.
6. A confirmation cannot be rebound to another instance or request.
7. Off-chain projections cannot directly mutate canonical state.
8. Extension identity is resolved from the immutable version reference, never from mutable latest-version metadata.

## State ownership

| Data | Canonical owner |
|---|---|
| Definition versions | On-chain registry |
| Instance state | On-chain engine |
| Transition acceptance | On-chain engine |
| Async request status | On-chain engine |
| External scheduling metadata | Off-chain coordinator |
| Read model and search index | Off-chain indexer |
| Notifications | Off-chain delivery system |

## Deep module seam

The workflow engine should expose a small interface centered on:

- publish a version;
- create an instance;
- submit a transition;
- request asynchronous work;
- confirm a verified result;
- inspect canonical state.

Validation, authorization, event emission, replay protection, and lifecycle bookkeeping belong behind this interface.
