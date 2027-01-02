// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface IWorkflowInstanceEngine {
    enum InstanceStatus {
        None,
        Active,
        Paused,
        Completed,
        Cancelled,
        Expired
    }

    struct WorkflowInstance {
        bytes32 instanceId;
        bytes32 definitionId;
        uint64 definitionVersion;
        bytes32 state;
        address creator;
        address executor;
        uint64 deadline;
        InstanceStatus status;
    }

    error InstanceNotFound(bytes32 instanceId);
    error InstanceNotActive(bytes32 instanceId);
    error InvalidTransition(bytes32 instanceId, bytes32 transitionId);
    error UnauthorizedActor(address caller);
    error RequestExpired(bytes32 requestId);
    error RequestAlreadyConsumed(bytes32 requestId);

    event InstanceCreated(
        bytes32 indexed instanceId,
        bytes32 indexed definitionId,
        uint64 indexed definitionVersion,
        address creator,
        bytes32 initialState
    );

    event TransitionAccepted(
        bytes32 indexed instanceId,
        bytes32 indexed transitionId,
        bytes32 previousState,
        bytes32 newState,
        address indexed actor,
        bytes32 inputHash
    );

    event ExecutionRequested(
        bytes32 indexed requestId,
        bytes32 indexed instanceId,
        bytes32 indexed transitionId,
        uint64 nonce,
        uint64 expiresAt,
        bytes32 inputHash
    );

    function createInstance(
        bytes32 definitionId,
        uint64 version,
        bytes calldata initData
    ) external returns (bytes32 instanceId);

    function transition(
        bytes32 instanceId,
        bytes32 transitionId,
        bytes calldata input
    ) external;

    function getInstance(bytes32 instanceId)
        external
        view
        returns (WorkflowInstance memory);
}
