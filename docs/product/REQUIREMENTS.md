# Chronicle Workflow Framework — Product Requirements

- Status: Proposed
- Phase: 1 — Product Discovery
- Dependency: PR #9 scope-reconciliation ADR

## Functional requirements

| ID | Requirement | Priority |
|---|---|---|
| WF-001 | Register a workflow definition under a deterministic identifier | Must |
| WF-002 | Publish immutable definition versions | Must |
| WF-003 | Bind exact extension references to a published version | Must |
| WF-004 | Create isolated instances from published versions | Must |
| WF-005 | Enforce creator and transition authorization on-chain | Must |
| WF-006 | Validate state transitions before mutation | Must |
| WF-007 | Emit canonical events for definition, instance, transition, and async lifecycle changes | Must |
| WF-008 | Support permissionless and administrator-managed creation policies | Must |
| WF-009 | Create bounded asynchronous execution requests | Must |
| WF-010 | Accept only non-replayed, policy-compliant confirmations | Must |
| WF-011 | Allow off-chain projections to reconstruct canonical history | Must |
| WF-012 | Preserve existing ProposalContract behavior | Must |
| WF-013 | Provide deterministic failure semantics for extension errors | Must |
| WF-014 | Expose enough trace data to audit an execution | Must |

## Non-functional requirements

| ID | Requirement | Acceptance signal |
|---|---|---|
| NFR-001 | Deterministic execution | Same state/input yields same result |
| NFR-002 | Instance isolation | A transition cannot mutate another instance |
| NFR-003 | Version immutability | Existing definitions keep exact extension references |
| NFR-004 | Bounded resources | No unbounded iteration in core transition paths |
| NFR-005 | Least privilege | Admin permissions are narrow and tested |
| NFR-006 | Replay resistance | Request IDs/nonces/expiry are enforced |
| NFR-007 | Observability | Canonical events cover every state mutation |
| NFR-008 | Compatibility | Stable proposal ABI/storage/gas remain unchanged |
| NFR-009 | Testability | Core behavior is testable through a small external interface |
| NFR-010 | Reproducibility | Build and test evidence identifies source and tool versions |

## Requirement boundaries

These requirements do not authorize implementation of arbitrary external calls, financial strategies, custody, or workflow-core imports from `contracts/quant/**`.

Each requirement requires a technical specification and acceptance tests before implementation.
