# Workflow core interfaces

- Status: Proposed
- Phase: 4
- Related ADRs: ADR-0002, ADR-0003, ADR-0005
- Compatibility: additive; does not modify existing ProposalContract

## Design rule

The core presents small interfaces with deep implementations. Callers do not manage validation, replay protection, state bookkeeping, or event consistency themselves.

## Definition registry interface

```solidity
interface IWorkflowDefinitionRegistry {
    struct ExtensionReference {
        bytes32 extensionId;
        address implementation;
        uint64 version;
        bytes32 codeHash;
    }

    struct DefinitionVersion {
        bytes32 definitionId;
        uint64 version;
        bytes32 schemaHash;
        bytes32 transitionGraphHash;
        ExtensionReference[] extensions;
        bool permissionlessCreation;
        bool published;
    }

    function publishDefinition(
        bytes32 definitionId,
        bytes32 schemaHash,
        bytes32 transitionGraphHash,
        ExtensionReference[] calldata extensions,
        bool permissionlessCreation
    ) external returns (uint64 version);

    function getDefinition(bytes32 definitionId, uint64 version)
        external view returns (DefinitionVersion memory);

    function isPublished(bytes32 definitionId, uint64 version)
        external view returns (bool);
}
```

### Registry invariants

- A version is published at most once.
- A published version cannot be edited.
- Extension references are copied into immutable version state.
- Empty identifiers, duplicate extension identifiers, and invalid implementations are rejected.
- Version numbers increase deterministically per definition.

## Workflow engine interface

```solidity
interface IWorkflowEngine {
    struct Instance {
        uint256 instanceId;
        bytes32 definitionId;
        uint64 definitionVersion;
        bytes32 state;
        address creator;
        bool active;
        bool terminal;
    }

    function createInstance(bytes32 definitionId, uint64 version, bytes calldata initData)
        external returns (uint256 instanceId);

    function transition(uint256 instanceId, bytes32 transitionId, bytes calldata input)
        external;

    function getInstance(uint256 instanceId)
        external view returns (Instance memory);

    function instanceCount() external view returns (uint256);
}
```

### Engine invariants

- An instance references exactly one published definition version.
- Instance identifiers are unique and never reused.
- A transition checks current state and authorization before mutation.
- A failed transition leaves state unchanged.
- Terminal instances reject further transitions.
- State changes emit one canonical transition event.

## Authorization

Creation and transition authorization are definition-version policy, not implicit global assumptions. The interface must expose deterministic custom errors for unauthorized callers and invalid policy configuration.

The initial core must not expose upgrade or arbitrary delegatecall operations.
