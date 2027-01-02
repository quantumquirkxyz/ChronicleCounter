# ADR-0001: Reconcile Proposal Voting and Chronicle Workflow Framework

- Status: Accepted
- Date: 2027-01-02

## Context

The repository currently contains an educational proposal-voting contract and isolated quantitative Solidity modules. The approved product direction is a modular Chronicle Workflow Framework with canonical on-chain workflow state.

## Decision

Add Chronicle workflow modules alongside the existing implementation. Do not silently delete, rename, or import the proposal or quantitative modules into the workflow core. Chronicle owns new workflow-specific interfaces and contracts under dedicated paths.

## Consequences

- Existing users retain the current proposal contract.
- New workflow functionality has an explicit migration path.
- CI can independently verify proposal compatibility and workflow invariants.
- The repository temporarily contains multiple product surfaces, which requires clear documentation and ownership.
