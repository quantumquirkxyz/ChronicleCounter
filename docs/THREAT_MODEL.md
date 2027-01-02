# Chronicle threat model baseline

This document is a Phase 0 threat-model boundary. It does not claim that the repository is production secure or audited.

## Assets

| Asset | Integrity/confidentiality concern |
|---|---|
| Canonical workflow state | Unauthorized transitions, cross-instance mutation, replay, inconsistent lifecycle |
| Definition registry | Unauthorized publication, mutable references, version/hash substitution |
| Extension execution | Malicious code, reentrancy, gas exhaustion, unsafe return data |
| Async confirmations | Forged worker results, replay, stale results, wrong instance binding |
| Proposal state | Unauthorized administration, duplicate voting, incorrect majority/lifecycle |
| Quant inputs | Wrong units, stale data, malformed scales, oracle manipulation |
| Release artifacts | ABI/bytecode mismatch, unreviewed dependency, non-reproducible build |
| Off-chain index | Stale or misleading read model; accidental authority over on-chain state |

## Trust boundaries

1. User or workflow creator -> on-chain registry.
2. Workflow engine -> immutable/versioned extension.
3. On-chain engine -> external system adapter.
4. External worker/oracle -> confirmation verifier.
5. Chain events -> off-chain indexer and read API.
6. Source repository -> CI and release artifacts.

## Primary threats and required controls

| Threat | Required control |
|---|---|
| Unauthorized definition publication | Explicit permissionless/admin policy and structural validation |
| Extension substitution | Bind exact address, version, and code hash where applicable |
| Cross-instance interference | Instance-scoped storage and authorization checks |
| Invalid transition | On-chain transition validation and explicit state machine |
| Replay of async result | Instance/action/request identifiers, nonce, expiry, and replay tracking |
| Forged worker result | Defined verification policy; signatures/proofs or independent on-chain validation |
| Reentrancy and callback abuse | Checks-effects-interactions, guarded callbacks, bounded external calls |
| Gas denial | Resource limits, bounded iteration, explicit failure semantics |
| Oracle/data failure | Freshness, identity, scale, bounds, and fail-safe policy |
| Off-chain authority drift | Treat indexers/workers as projections/coordinators, never canonical state authorities |
| ABI/storage break | Compatibility snapshots and reviewed migration/version policy |
| Supply-chain drift | Pinned compiler/dependencies, checksums, SBOM and artifact provenance |

## Non-goals for the baseline

- No claim of formal verification.
- No claim that Slither or Foundry alone proves economic safety.
- No production deployment or custody flow.
- No live market-data dependency in correctness tests.
- No replacement of existing proposal or quant behavior.

## Security review gates

Any workflow core or extension implementation must include:

1. threat-model update;
2. authorization and state-transition tests;
3. replay and cross-instance tests;
4. failure-path tests;
5. static analysis;
6. artifact/ABI/storage review;
7. explicit handling of off-chain trust assumptions.
