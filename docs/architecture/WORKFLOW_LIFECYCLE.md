# Chronicle workflow lifecycle

- Status: Proposed
- Phase: 2 — Domain modeling
- Depends on: `docs/architecture/DOMAIN_MODEL.md`

## Definition lifecycle

```mermaid
stateDiagram-v2
    [*] --> Draft
    Draft --> Published: publish(version)
    Published --> [*]: immutable
```

Only published versions may create instances. A published version cannot be edited, replaced, or silently redirected.

## Instance lifecycle

```mermaid
stateDiagram-v2
    [*] --> Created
    Created --> Active: initialize
    Active --> Active: valid transition
    Active --> Waiting: async request
    Waiting --> Active: verified confirmation
    Active --> Completed: terminal transition
    Active --> Failed: explicit failure policy
    Waiting --> Failed: expiry or rejected result
```

The exact state identifiers and transition graph are definition data, but the engine must enforce the lifecycle invariants.

## Transition sequence

1. Caller identifies an instance and intended transition.
2. Engine loads the immutable definition version.
3. Engine verifies instance status and expected current state.
4. Engine checks caller authorization.
5. Engine evaluates bounded conditions.
6. Engine invokes the referenced extension under resource limits, when applicable.
7. Engine commits the new state atomically.
8. Engine emits a canonical transition event with trace identifiers.

If a required check fails, the state mutation does not commit and the failure is explicit.

## Async sequence

1. Engine creates a unique request identifier and records its expiry.
2. Engine emits a request event for off-chain coordination.
3. A worker performs external work under the declared trust policy.
4. A confirmation is submitted with request identity, nonce, result hash, and proof/signature as required.
5. Engine validates identity, freshness, replay status, extension identity, and verification policy.
6. Engine marks the request consumed and applies the result atomically.

A worker, indexer, or API cannot advance canonical state by writing to an off-chain store.
