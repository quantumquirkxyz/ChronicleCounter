# ChronicleCounter Quantitative Solidity Tooling Roadmap

## 1. Product direction

ChronicleCounter will evolve from a proposal-voting contract into a research-grade Solidity toolkit for quantitative finance and data-science developers.

The project will remain safe by default:

- No live trading, custody, or order submission.
- No implicit external data access from correctness tests.
- No financial-profitability claims.
- No production deployment guidance without explicit risk controls and independent review.
- Experimental quant modules remain isolated from the stable proposal contract.

The target user is a developer who needs to move a quantitative idea across a reproducible boundary:

```text
market data -> validated schema -> reference model -> fixed-point Solidity model
          -> deterministic tests -> deployable artifact -> observable release
```

## 2. Current baseline

The active implementation is `contracts/core/ProposalContract.sol`, with its public surface defined by `contracts/interfaces/IProposalContract.sol`. It provides proposal lifecycle management, one-address-one-vote accounting, strict-majority evaluation, two-step ownership transfer, fuzz tests, invariant tests, gas snapshots, Slither analysis, and GitHub Actions checks.

`contracts/legacy/ChronicleCounter.sol` remains historical and must not be imported by active modules.

The current repository does not yet provide:

- fixed-point numerical primitives;
- explicit market-data schemas;
- oracle adapters with freshness and bounds validation;
- a reference implementation for differential testing;
- deterministic fork-test fixtures;
- ABI/storage/bytecode compatibility reports;
- quant-specific CI artifacts or research provenance manifests.

## 3. Target architecture

```text
contracts/
  core/                  Stable proposal contract
  interfaces/            Stable public interfaces
  quant/
    math/                Fixed-point arithmetic and rounding policies
    data/                Typed market-data validation
    oracle/              Oracle interfaces and defensive adapters
    risk/                Small, auditable risk primitives
  legacy/                Read-only historical code

test/
  unit/                  Local deterministic behavior
  fuzz/                  Stateless numerical and boundary fuzzing
  invariant/             Stateful accounting and safety properties
  differential/          Reference-model parity vectors
  fork/                  Pinned chain-state integration tests
  regression/            Minimized historical failures

research/
  reference/             High-precision reference implementations
  fixtures/              Small, licensed, checksummed datasets
  notebooks/             Exploratory analysis only

tools/
  manifest/              Reproducibility and artifact metadata
  abi/                   Generated typed bindings or ABI checks

docs/
  QUANT_TOOLING_ROADMAP.md
  QUANT_DATA_CONTRACT.md
  QUANT_RISK_MODEL.md
```

The `quant` modules must not be imported by `ProposalContract`. This keeps the existing proposal ABI, storage layout, bytecode, and gas snapshots stable while the quantitative toolkit is developed independently.

## 4. Engineering principles

### Determinism

Every simulation or test result must identify:

- Git commit;
- Solidity compiler and Foundry versions;
- dependency commit hashes;
- chain ID and fork block, when applicable;
- configuration profile;
- random seed and fuzz configuration;
- oracle addresses and freshness parameters;
- dataset and model hashes.

Correctness tests must not depend on live RPC state, wall-clock time, unpinned dependencies, or uncontrolled network calls.

### Explicit units and scales

On-chain values use integer fixed-point representations with explicit scale metadata. Every public financial value must document:

- unit;
- quote currency;
- decimals or scale;
- sign convention;
- rounding direction;
- overflow bounds;
- timestamp semantics.

No module may infer decimals from a UI, dataframe, token symbol, or external convention.

### Layered validation

Each financial primitive must have:

1. unit tests for normal and boundary values;
2. fuzz tests for malformed and extreme values;
3. a high-precision reference implementation;
4. differential vectors comparing reference and Solidity results;
5. stateful invariants when state is involved;
6. regression fixtures for every discovered defect.

### Economic safety

Data is an input with failure modes, not truth. Oracle consumers must explicitly handle:

- zero or negative answers;
- stale timestamps;
- invalid rounds;
- decimals mismatch;
- extreme discontinuities;
- wrong feed addresses;
- sequencer outages where relevant;
- confidence or deviation limits;
- fallback, pause, or manual-review behavior.

### Release provenance

A release artifact must identify source revision, compiler settings, dependency revisions, ABI, bytecode, storage layout, gas report, test results, and deployment metadata. Research results must identify data provenance, transformation history, seed, configuration, and validation windows.

## 5. Ordered implementation phases

### Phase 0 — Baseline and boundaries

Deliver:

- this roadmap;
- a module ownership map;
- a threat model distinguishing proposal governance, quant math, data, oracle, and deployment risks;
- explicit stable/experimental API policy;
- repository checks proving `contracts/legacy/` is not imported by active code;
- release and versioning policy.

Exit gate:

- architecture is documented;
- no active contract depends on experimental quant modules;
- existing CI remains fully green;
- existing ABI, storage layout, and gas snapshot are unchanged.

### Phase 1 — Fixed-point mathematics

Deliver:

- a minimal fixed-point library with one scale policy;
- explicit floor/ceil rounding helpers;
- checked multiplication and division;
- overflow and boundary tests;
- NatSpec documenting units and rounding;
- a high-precision reference implementation;
- differential test vectors.

Candidate primitives:

- signed and unsigned scaled multiplication;
- scaled division;
- bounded percentage change;
- absolute and relative error checks.

Exit gate:

- all arithmetic has boundary and fuzz coverage;
- reference parity is deterministic;
- no unchecked arithmetic is introduced without a proof and test;
- gas and bytecode reports are reviewed.

### Phase 2 — Market-data contracts

Deliver:

- versioned market-data schema;
- instrument and quote identifiers;
- timestamp and freshness validation;
- explicit decimal normalization;
- canonical encoding and data hash;
- malformed, duplicate, out-of-order, and stale-data fixtures.

Exit gate:

- schema validation rejects ambiguous units and invalid timestamps;
- all fixtures have checksums and licenses;
- schema changes are versioned and migration-documented.

### Phase 3 — Oracle adapters

Deliver:

- narrow oracle interfaces;
- defensive adapters for supported providers;
- feed identity, decimals, round, timestamp, and bounds checks;
- configurable stale-data policy;
- tests for stale, zero, negative, discontinuous, replaced, and misconfigured feeds.

Exit gate:

- no consumer trusts a price without freshness validation;
- failure behavior is explicit and tested;
- provider-specific assumptions are documented;
- oracle adapters remain independent from the proposal contract.

### Phase 4 — Risk primitives

Deliver small, auditable, non-strategy-specific primitives:

- exposure and notional calculations;
- collateral ratios;
- fixed-point PnL;
- fee and funding calculations;
- drawdown and loss limits;
- conservative rounding policies.

Exit gate:

- formulas are documented mathematically;
- reference-model parity passes;
- invariants cover conservation, monotonicity, and bounded loss;
- no module presents itself as an investment strategy.

### Phase 5 — Differential research harness

Deliver:

- Python or equivalent high-precision reference package;
- deterministic vector generator;
- ABI-driven execution harness;
- comparison reports with absolute and relative tolerances;
- dataset/model provenance manifest;
- reproducible examples and notebooks.

Required safeguards:

- no look-ahead;
- no survivorship leakage;
- explicit fees, gas, slippage, latency, funding, and capacity assumptions;
- deterministic seeds;
- no live order execution.

Exit gate:

- a clean environment reproduces reference outputs;
- Solidity/reference discrepancies are explained or fail the gate;
- every report identifies data and code hashes.

### Phase 6 — Quant CI/CD

Add separate CI jobs for:

- formatting and compilation;
- unit, fuzz, and invariant tests;
- differential vectors;
- pinned fork tests;
- coverage thresholds;
- gas regression;
- ABI and storage-layout diffs;
- Slither and dependency scans;
- reproducibility manifests;
- release artifact checksums and SBOMs.

CI rules:

- least-privilege permissions;
- pinned action versions;
- explicit timeouts;
- no secrets in pull-request jobs;
- no live market data in correctness jobs;
- artifacts retained for failed and successful runs.

Exit gate:

- required checks are branch-protection rules;
- release builds are reproducible from tags;
- generated artifacts match the source revision.

### Phase 7 — OSS release and security readiness

Deliver:

- CODEOWNERS and ownership map;
- semantic versioning policy;
- changelog and migration policy;
- security response policy;
- release workflow with manual approval;
- deployment registry and verification metadata;
- independent audit scope;
- economic-risk review checklist.

Exit gate:

- no unresolved release-blocking security findings;
- audit scope matches the release commit;
- artifacts, ABI, bytecode, and deployment addresses are traceable;
- experimental modules are clearly labeled.

## 6. Agent-loop execution model

Each phase follows the same bounded loop:

```text
inventory -> threat model -> research -> design -> implementation
         -> tests -> static analysis -> artifact review -> PR
         -> CI -> review findings -> fix -> repeat until green
```

Recommended specialist roles:

- Solidity systems engineer: implementation and ABI/storage safety;
- quantitative mathematician: formulas, bounds, rounding, and invariants;
- data engineer: schemas, provenance, validation, and fixtures;
- reference-model engineer: high-precision parity harness;
- security auditor: oracle, access-control, arithmetic, and economic abuse cases;
- DevOps engineer: CI/CD, reproducibility, artifact integrity, and release policy;
- technical writer: NatSpec, examples, migration notes, and research limitations.

Each role must produce reviewable artifacts, not only prose. Agents may write only within their assigned module and must not bypass CI or modify unrelated runtime behavior.

## 7. Immediate implementation order

The next concrete changes should be:

1. Add `docs/QUANT_DATA_CONTRACT.md` defining the versioned data schema and provenance manifest.
2. Add isolated `contracts/quant/math/` fixed-point primitives without importing them into the active proposal contract.
3. Add reference vectors and differential tests.
4. Add an ABI/storage/bytecode/gas compatibility CI job.
5. Add pinned fork-test infrastructure only after an RPC and fixture policy is documented.
6. Add oracle adapters after provider-specific freshness and failure semantics are approved.
7. Add risk primitives only after the arithmetic and data layers are stable.

No strategy, trading bot, custody flow, or production deployment should be added before these gates pass.
