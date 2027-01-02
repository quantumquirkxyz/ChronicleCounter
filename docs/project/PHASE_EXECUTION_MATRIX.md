# Chronicle phase execution matrix

Status values are evidence-based: `Not started`, `In progress`, `Blocked`, or `Completed`.

| Requirement ID | Phase | Deliverables | Dependencies | GitHub issue | Implementation PR | Verification | Status | Evidence |
|---|---|---|---|---|---|---|---|---|
| P0 | 0 | Inventory, threat model, API/release policy, scope ADR | Repository baseline | N/A | [#9](https://github.com/quantumquirkxyz/Chronicle/pull/9) | Checks successful; not integrated | In progress | PR #9 |
| P1 | 1 | Vision, scope, requirements | P0 constraints | N/A | [#10](https://github.com/quantumquirkxyz/Chronicle/pull/10) | Documentation review pending | In progress | PR #10 |
| P2 | 2 | Domain model, lifecycle, logical architecture | P1 requirements | N/A | [#11](https://github.com/quantumquirkxyz/Chronicle/pull/11) | Architecture review pending | In progress | PR #11 |
| P3 | 3 | ADR set for core, extensions, async trust, compatibility | P0-P2 review | TBD | TBD | ADR approval and review | Not started | — |
| P4 | 4 | Technical contract and protocol specifications | P3 ADRs | TBD | TBD | Specification review | Not started | — |
| P5 | 5 | Issue/label/review/bootstrap policy | P0 baseline | TBD | TBD | GitHub configuration review | In progress | Existing templates; inspect/update |
| P6 | 6 | Core registry and engine | P3-P4, approved interfaces | TBD | TBD | Forge unit/fuzz/invariant/gas/ABI checks | Not started | — |
| P7 | 7 | Extension registration and invocation | P4, core seams | TBD | TBD | Extension isolation and version tests | Not started | — |
| P8 | 8 | Async request/confirmation protocol | P4, core engine | TBD | TBD | Replay, expiry, proof and failure tests | Not started | — |
| P9 | 9 | Indexer, coordinator, read API | P6-P8 event schemas | TBD | TBD | Integration and reorg/idempotency tests | Not started | — |
| P10 | 10 | Persistence and provenance | P9 data contracts | TBD | TBD | Schema/migration/consistency tests | Not started | — |
| P11 | 11 | SDK, examples, local tooling | P4/P6 interfaces | TBD | TBD | SDK contract and integration tests | Not started | — |
| P12 | 12 | Security, performance, reliability | P6-P11 | TBD | TBD | Independent review and quality gates | Not started | — |
| P13 | 13 | CI/CD, reproducible release, artifacts | P6-P12 | TBD | TBD | Full release gate | Not started | — |

No phase is marked completed merely because a document exists; integration and verification evidence are required.
