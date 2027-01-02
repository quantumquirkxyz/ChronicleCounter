# Chronicle Workflow Framework — Product Vision

- Status: Proposed
- Phase: 1 — Product Discovery
- Dependency: PR #9 scope-reconciliation ADR

## Vision

Chronicle provides a reusable, auditable framework for defining and executing workflows whose canonical state and critical policy decisions are enforced on-chain, while monitoring, scheduling, external coordination, and read-optimized access remain off-chain.

Chronicle is infrastructure, not a single business workflow. A workflow definition can represent approval, authorization, escrow, governance, verification, or external-system coordination without embedding that domain into the core engine.

## Core promise

A caller should be able to answer:

1. Which workflow definition and exact extension versions govern this instance?
2. What state is the instance in?
3. Which transition was attempted and why was it accepted or rejected?
4. Which actor or verified worker supplied each input?
5. What canonical events and execution trace prove the current state?

## Product principles

- On-chain state is canonical.
- Off-chain systems are coordinators and projections, not implicit authorities.
- Extensions are explicit, versioned, and immutable once referenced.
- Permissionless publication is distinct from permissionless execution.
- Security and failure behavior are part of the interface.
- A small, deep workflow-core interface should hide lifecycle and validation complexity from callers.
- Existing proposal and Quant modules remain isolated until an approved extension decision exists.

## Target users

- Protocol and application developers defining reusable workflows.
- Organizations requiring auditable multi-step approvals.
- Infrastructure operators indexing and monitoring workflow execution.
- Extension authors implementing validated actions and conditions.
- Security reviewers inspecting state transitions, permissions, and trust assumptions.

## Out of scope for the initial framework

- General-purpose arbitrary code execution.
- Custody, trading strategies, or investment recommendations.
- Implicit trust in an off-chain database or worker.
- Upgradeability of the initial workflow core.
- Automatic migration of ProposalContract or Quant modules into the core.
