# ADR-0001: Chronicle scope reconciliation

- Status: Proposed
- Date: 2027-01-02
- Decision owners: repository maintainers

## Context

The repository currently contains a stable proposal-voting contract and isolated quantitative Solidity modules. The approved product direction is the Chronicle Workflow Framework: a modular, hybrid framework with on-chain canonical workflow state and off-chain coordination.

These directions are not interchangeable. Reusing the proposal contract as the workflow engine would change its ABI, storage semantics, authorization model, lifecycle, and compatibility obligations. Importing quantitative modules into a workflow core would couple experimental numerical/data behavior to canonical workflow state.

## Decision

1. `contracts/core/ProposalContract.sol` and `contracts/interfaces/IProposalContract.sol` remain a compatibility-sensitive stable surface.
2. `contracts/legacy/ChronicleCounter.sol` remains historical and is not imported by active code.
3. `contracts/quant/**` remains isolated experimental infrastructure. It is not imported by `ProposalContract` and does not become a workflow dependency.
4. The Workflow Framework will be introduced through new modules and interfaces. It will not repurpose or rewrite ProposalContract in place.
5. Proposal voting may become a future workflow extension only through a separately specified adapter or extension contract, with explicit ABI, storage, security, and migration review.
6. Quantitative modules may become future workflow extensions only after their interfaces, trust model, and lifecycle are specified independently.
7. Until those extension decisions are approved, existing tests, gas snapshots, public interfaces, and documented behavior are preserved.

## Consequences

### Positive

- Existing users retain the current proposal ABI and semantics.
- Experimental quant work can evolve without contaminating canonical workflow state.
- The future workflow engine gets a clean seam for versioned, immutable extensions.
- Scope decisions become reviewable instead of being hidden in implementation changes.

### Trade-offs

- Chronicle temporarily contains multiple product surfaces.
- A later extension may require an adapter rather than direct reuse.
- Documentation must clearly distinguish stable, experimental, historical, and planned modules.

## Rejected alternatives

### Rewrite ProposalContract as the workflow engine

Rejected because it silently changes a compatibility-sensitive public contract and does not provide generic workflow definition/versioning or hybrid execution semantics.

### Delete the proposal and quant modules

Rejected because discovery has not established that they are unused, and deletion would destroy existing functionality and historical context.

### Import quant modules into the workflow core

Rejected because it creates a dependency from canonical workflow state to experimental financial/data logic.

## Approval gate

This ADR is proposed for maintainer approval. Until approved, implementation may add non-invasive discovery and specification artifacts but must not change the stable proposal ABI, storage layout, or behavior.
