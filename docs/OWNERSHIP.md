# Chronicle Ownership Map

| Surface | Owner role | Allowed changes |
| --- | --- | --- |
| contracts/core/ChronicleWorkflow.sol | Solidity systems engineer | Canonical workflow state and authorization |
| contracts/core/ChronicleExtensionRegistry.sol | Extension security engineer | Immutable extension references |
| contracts/core/ChronicleStateGraph.sol | Workflow semantics engineer | Versioned state edges |
| contracts/interfaces/ | Architecture owner | Stable external seams |
| contracts/quant/ | Quantitative toolkit owner | Isolated numerical modules |
| test/ | Verification owner | Unit, fuzz, invariant, and regression coverage |
| docs/ | Governance and documentation owner | ADRs, threat model, policies, release evidence |

Changes crossing more than one surface require a review that covers both the implementation and the affected interface.
