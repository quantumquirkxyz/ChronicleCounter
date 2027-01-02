# Chronicle Workflow Framework Architecture

## Scope

Chronicle is a shared, immutable-core workflow framework. The existing proposal-voting contract and quantitative toolkit remain preserved legacy and experimental modules respectively; neither is imported by the workflow core.

## Trust model

On-chain contracts are the canonical authority for workflow definitions, extension bindings, instances, authorization, transitions, critical condition evaluation, and emitted execution events. Off-chain indexers, schedulers, adapters, notifications, and read APIs are projections and coordinators. They cannot mutate canonical state except through validated contract entry points.

## Module seams

- Definition registry: registers immutable workflow definitions and exact extension references.
- Instance engine: creates isolated instances and validates state transitions.
- Authorization policy: evaluates creator and transition permissions.
- Extension registry: binds extension identity, version, address, and code hash.
- Event projection: off-chain adapter only; rebuildable from canonical events.

The external interface intentionally exposes a small set of operations: publish a definition, create an instance, request a transition, and query canonical state. Validation, version binding, isolation, and event traceability stay behind those seams.

## Isolation invariant

All mutable workflow state is keyed by instanceId. A transition for one instance MUST NOT read or write mutable state belonging to another instance.

## Extension invariant

A published definition stores exact extension references. Re-registering an extension identity creates a new version and cannot mutate an existing definition or instance.

## Compatibility policy

ProposalContract ABI, storage layout, gas snapshot, and tests are preserved. Quantitative modules remain isolated under contracts/quant/ and are not dependencies of the workflow core.
