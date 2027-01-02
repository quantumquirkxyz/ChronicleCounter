# Original Prompt 1 requirements registry

- Source: attached `Texto pegado(6).txt`
- Repository: `quantumquirkxyz/Chronicle`
- Baseline inspected: `main@3527e86617642bde4e82948a65a8279362353566`
- Registry status: active; requirements are not complete until evidence is integrated.

## Product constraints

- Chronicle is a modular Workflow Framework.
- Execution is hybrid: canonical workflow state is on-chain; coordination and projections are off-chain.
- Workflow creation supports permissionless and administrator-managed policies.
- Published extensions are immutable and versioned.
- A shared core manages multiple definitions and isolated instances.
- Initial core upgradeability is disabled.
- Existing ProposalContract and Quant modules are preserved until an explicit scope decision is approved.

## Phase requirements

| ID | Phase | Required outcome |
|---|---|---|
| P0 | Repository intelligence | Inventory, baseline, scope reconciliation, threat model, stable/experimental policy |
| P1 | Product discovery | Product vision, product scope, requirements, acceptance criteria |
| P2 | Domain and architecture | Domain model, lifecycle, logical architecture, boundaries |
| P3 | ADRs | Explicit decisions for scope, immutability, execution, trust, and compatibility |
| P4 | Technical specifications | Contract interfaces, extension protocol, async protocol, state/event schemas |
| P5 | GitHub bootstrap | Issue hierarchy, labels/templates, review and branch policy |
| P6 | Core implementation | Registry, workflow engine, instance isolation, transitions, canonical events |
| P7 | Extension system | Versioned extension registration and invocation seams |
| P8 | Async execution | Request/confirmation lifecycle, replay resistance, verification policy |
| P9 | Off-chain infrastructure | Indexer, monitoring, scheduler, external coordination, read API |
| P10 | Data engineering | Persistence schema, event ingestion, consistency and provenance |
| P11 | SDK/DX | SDK interfaces, examples, local development and integration tooling |
| P12 | Security/reliability | Threat mitigations, fuzz/invariant/security review, performance/reliability |
| P13 | CI/release | Quality gates, reproducibility, artifact checksums, release workflow |

## Global constraints

- Do not silently repurpose existing contracts.
- Do not let off-chain workers become canonical authorities.
- Do not bind definitions to mutable latest-version lookups.
- Do not introduce unbounded core execution.
- Do not claim completion without tests, review, CI evidence, and integrated PRs.
- Every implementation task follows requirements -> specification -> ADR -> issue -> implementation -> tests -> review -> PR -> CI -> integration -> documentation.
