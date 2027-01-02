# Phase 4 independent review and resolutions

- Review status: proposed for approval
- Reviewed specification: PR #15
- Review source: independent architecture/security subagent findings plus orchestrator review

## Findings and resolutions

| Finding | Resolution |
|---|---|
| Definition identity must be deterministic | Use `definitionKey = keccak256(abi.encode(definitionId, version))`; duplicate pairs revert |
| Historical versions need non-destructive retirement | Add a deprecation operation/policy; deprecation prevents new instances but preserves metadata and existing instances |
| Caller-controlled instance IDs are ambiguous | Generate instance IDs inside the engine from engine domain, definition key, creator, and monotonic nonce |
| Async completion needs idempotency | Bind completion to request/instance and reject consumed or duplicate execution IDs |
| Off-chain result claims need explicit limits | Store input/output/final-state hashes; never expose arbitrary state mutation or callbacks |
| Existing contracts could be affected by broad interfaces | Keep all new interfaces additive under workflow namespaces; no imports into ProposalContract or Quant |

## Required implementation tests

The implementation PR must cover:

- duplicate definition registration;
- deprecation and historical read behavior;
- creation from unpublished/deprecated definitions;
- instance ID uniqueness;
- lifecycle transition matrix;
- unauthorized pause/resume/complete/cancel;
- completion replay and duplicate execution IDs;
- expiry boundaries;
- cross-instance request/confirmation binding;
- event topic/indexing assertions;
- existing proposal regression and gas snapshot checks.

## Unresolved approval decisions

The following require explicit architecture/security approval before deployment:

1. Whether definition publication is administrator-only, allowlisted, or permissionless with structural validation.
2. Which proof mechanism satisfies each async verification policy.
3. Whether cancellation authority includes an administrator.
4. Whether deprecated definitions permit new instances during a grace period.

No unresolved item authorizes weakening the core invariants or modifying existing contracts.
