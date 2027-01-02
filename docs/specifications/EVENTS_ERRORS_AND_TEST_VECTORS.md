# Events, errors, and test vectors

- Status: Proposed
- Phase: 4
- Related requirements: WF-001 to WF-014, NFR-001 to NFR-010

## Canonical definition events

```solidity
event DefinitionPublished(
    bytes32 indexed definitionId,
    uint64 indexed version,
    bytes32 schemaHash,
    bytes32 transitionGraphHash,
    address indexed publisher
);
```

## Canonical instance events

```solidity
event InstanceCreated(
    uint256 indexed instanceId,
    bytes32 indexed definitionId,
    uint64 indexed definitionVersion,
    address creator,
    bytes32 initialState
);

event TransitionAccepted(
    uint256 indexed instanceId,
    bytes32 indexed transitionId,
    bytes32 previousState,
    bytes32 newState,
    address indexed actor,
    bytes32 inputHash
);

event TransitionRejected(
    uint256 indexed instanceId,
    bytes32 indexed transitionId,
    address indexed actor,
    bytes32 reasonHash
);
```

## Core errors

- `DefinitionAlreadyPublished(bytes32 definitionId, uint64 version)`
- `DefinitionNotFound(bytes32 definitionId, uint64 version)`
- `DefinitionNotPublished(bytes32 definitionId, uint64 version)`
- `InvalidDefinition(bytes32 reason)`
- `InstanceNotFound(uint256 instanceId)`
- `InstanceNotActive(uint256 instanceId)`
- `InvalidCurrentState(uint256 instanceId, bytes32 expected, bytes32 actual)`
- `UnauthorizedTransition(uint256 instanceId, address actor)`
- `TransitionNotAllowed(uint256 instanceId, bytes32 transitionId)`
- `DuplicateExtension(bytes32 extensionId)`

## Minimum test vectors

| ID | Scenario | Expected result |
|---|---|---|
| TV-001 | Publish valid first version | Emits DefinitionPublished; version is queryable |
| TV-002 | Republish same version | Reverts; state unchanged |
| TV-003 | Create from unpublished version | Reverts |
| TV-004 | Create with permissionless policy | Succeeds for authorized valid caller |
| TV-005 | Unauthorized restricted creation | Reverts |
| TV-006 | Valid transition | State changes atomically and emits event |
| TV-007 | Wrong current state | Reverts; state unchanged |
| TV-008 | Terminal transition followed by transition | Second call reverts |
| TV-009 | Async confirmation replay | Second confirmation reverts |
| TV-010 | Expired confirmation | Reverts; request remains unconsumed |
| TV-011 | Cross-instance confirmation | Reverts |
| TV-012 | Existing ProposalContract regression | Existing suite and gas snapshot remain unchanged |

## ABI and storage constraints

These interfaces are new and additive. They must not be imported by or alter `ProposalContract`. Any future deployed implementation requires ABI, storage layout, gas, and event-indexing review before release.
