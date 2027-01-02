# Chronicle Workflow Framework — Product Scope

- Status: Proposed
- Phase: 1 — Product Discovery
- Dependency: PR #9 scope-reconciliation ADR

## MVP included

### Workflow definitions

- Register a definition with a stable identifier.
- Publish immutable versions.
- Validate structural constraints and resource limits.
- Bind exact extension references, versions, and implementation identity.
- Support permissionless and administrator-managed publication according to policy.

### Workflow instances

- Create an instance from an exact published definition version.
- Maintain isolated on-chain state per instance.
- Enforce configured creator, participant, and transition permissions.
- Validate transitions on-chain.
- Emit canonical lifecycle and execution events.

### Extensions

- Define narrow interfaces for conditions, synchronous actions, and asynchronous requests.
- Register extension implementations independently.
- Prevent existing definitions from silently resolving to new implementations.
- Bound execution resources and define explicit failure semantics.

### Hybrid execution

- Emit requests for off-chain coordination.
- Accept only policy-compliant confirmations.
- Bind confirmations to instance, action, request, and nonce identifiers.
- Prevent replay and stale-result acceptance.
- Keep the chain as the authority for canonical state.

### Off-chain foundation

- Index canonical events.
- Expose read-optimized queries.
- Track pending work without mutating canonical state.
- Provide observability and retry metadata.

## Explicitly deferred

- Domain-specific workflow packs.
- Cross-chain execution.
- Zero-knowledge proof verification.
- Automatic upgradeability.
- Arbitrary scripting or unbounded loops.
- A production SDK before the core interfaces stabilize.
- Proposal voting and Quant modules as first-party extensions.

## MVP success criteria

- A developer can publish a definition, create an instance, and execute a valid transition.
- Invalid transitions and unauthorized calls fail deterministically.
- Exact extension identity is visible in state and events.
- Async requests cannot be replayed or rebound to another instance.
- An indexer can reconstruct instance history from canonical events.
- Existing ProposalContract behavior remains unchanged.
