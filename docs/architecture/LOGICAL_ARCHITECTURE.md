# Chronicle logical architecture

- Status: Proposed
- Phase: 2 — Architecture
- Depends on: Phase 1 requirements and PR #9 scope constraints

```mermaid
flowchart TD
    Caller[Workflow caller] --> Engine[Workflow engine]
    Publisher[Definition publisher] --> Registry[Definition registry]
    Registry --> Engine
    Engine --> Extensions[Versioned extensions]
    Engine --> Events[Canonical events]
    Events --> Indexer[Off-chain indexer]
    Indexer --> ReadAPI[Read-optimized API]
    Engine --> Requests[Async request events]
    Requests --> Coordinator[Off-chain coordinator]
    Coordinator --> Confirm[Verified confirmation]
    Confirm --> Engine
```

## On-chain modules

### Definition registry

Stores immutable published versions and exact extension references. It owns publication policy and structural validation.

### Workflow engine

Creates instances, validates transitions, enforces authorization, applies state changes, tracks async requests, and emits canonical events.

### Extension adapters

Provide narrow, versioned seams for conditions, synchronous actions, and asynchronous verification. The core depends on interfaces, not domain-specific implementations.

### Trace/event layer

Emits deterministic evidence for state changes and execution requests. Events are part of the audit interface.

## Off-chain modules

### Indexer

Consumes canonical events and builds a query model. It must tolerate retries, reorganization handling, and delayed delivery without becoming state authority.

### Coordinator

Schedules and executes external tasks. It stores operational metadata and submits confirmations, but cannot bypass on-chain verification.

### Read API

Serves search, history, monitoring, and developer queries from projections. Responses should expose canonical block/event references.

## Dependency rule

```text
workflow interfaces <- workflow core <- versioned extensions
canonical events -> indexer -> read API
async request -> coordinator -> verified confirmation -> workflow core
```

The core must not import `contracts/quant/**` or `contracts/legacy/**`. Proposal voting remains an independent module until a separate extension ADR is approved.

## Initial interface boundaries

The first implementation should separate:

- registry publication;
- instance lifecycle;
- extension invocation;
- asynchronous request verification;
- event/indexing contracts.

Do not collapse these into a domain-specific proposal or Quant module.
