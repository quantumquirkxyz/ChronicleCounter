# Chronicle engineering inventory

- Baseline: `main` at `3527e86617642bde4e82948a65a8279362353566`
- Inventory date: 2027-01-02

## Classification

| Area | Paths | Classification | Current dependency direction |
|---|---|---|---|
| Proposal voting | `contracts/core/ProposalContract.sol`, `contracts/interfaces/IProposalContract.sol` | Stable active surface | ProposalContract -> IProposalContract |
| Historical counter | `contracts/legacy/ChronicleCounter.sol` | Historical, excluded from active behavior | No active imports found |
| Quant data | `contracts/quant/data/MarketData.sol` | Experimental | Isolated |
| Quant math | `contracts/quant/math/FixedPointMath.sol` | Experimental | Isolated |
| Quant oracle | `contracts/quant/oracle/OracleValidation.sol` | Experimental | Isolated |
| Quant risk | `contracts/quant/risk/RiskMath.sol` | Experimental | Isolated |
| Contract tests | `test/ProposalContract.t.sol`, fuzz/invariant tests | Compatibility and safety verification | Import active proposal surface |
| Quant tests | `test/quant/**` | Experimental verification | Import quant modules only |
| Deployment | `script/Deploy.s.sol` | Active tooling | Deploys the current core contract |
| CI | `.github/workflows/test.yml` | Active quality gate | Foundry build/test/snapshot/coverage/Slither |
| Documentation | `README.md`, `docs/**`, policies/templates | Mixed product and engineering documentation | No runtime dependency |

## Observations

- The repository has no workflow-definition, workflow-instance, extension-registry, async-execution, or off-chain worker modules yet.
- The current README and architecture document describe proposal voting, while the quant roadmap describes a separate experimental toolkit.
- The current CI protects proposal formatting, compilation, tests, gas snapshots, coverage, and Slither.
- The current root product naming remains ChronicleCounter in several documents even though the repository is Chronicle.
- No active imports from `contracts/legacy/**` were found in the published source tree.
- The proposal and quant test trees are separate; no proposal test imports a quant module.
- There are no open issues or pull requests at the inventory baseline.

## Compatibility-sensitive assets

The following must be treated as protected until a reviewed migration exists:

- `IProposalContract` public functions, events, errors, enums, and struct layout.
- Proposal storage layout and lifecycle semantics.
- `.gas-snapshot`.
- Existing proposal unit, fuzz, and invariant tests.
- The deployment script's target and compiler settings.
- CI's core coverage and snapshot checks.

## Open discovery questions

1. Should the future workflow core live under `contracts/workflow/**` or another explicit namespace?
2. Is proposal voting a first-party extension for the MVP, or only a compatibility example?
3. Are quant modules a Chronicle research subproject, future extension candidates, or a separate product?
4. Which off-chain runtime language and persistence layer are approved?
5. Which workflow actions require synchronous on-chain execution versus verified asynchronous confirmation?

These questions belong to product and architecture specifications; this inventory does not assume answers.
