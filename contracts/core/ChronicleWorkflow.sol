// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {IChronicleWorkflow} from "../interfaces/IChronicleWorkflow.sol";

/// @title Chronicle Workflow Core
/// @notice Shared workflow state engine with immutable definitions and isolated instances.
contract ChronicleWorkflow is IChronicleWorkflow {
    error Unauthorized();
    error InvalidDefinition();
    error DefinitionNotFound();
    error InstanceNotFound();
    error InvalidState();
    error RestrictedCreation();
    error ActionAlreadyUsed();

    mapping(bytes32 => mapping(uint64 => Definition)) private _definitions;
    mapping(bytes32 => uint64) private _latestVersion;
    mapping(uint256 => Instance) private _instances;
    mapping(uint256 => mapping(bytes32 => bool)) private _actionUsed;
    uint256 private _nextInstanceId = 1;

    event DefinitionPublished(bytes32 indexed definitionId, uint64 indexed version, address indexed publisher, bytes32 initialState, bytes32 definitionHash, bytes32 extensionId, uint64 extensionVersion, bool restricted);
    event InstanceCreated(uint256 indexed instanceId, bytes32 indexed definitionId, uint64 indexed version, address creator, bytes32 state);
    event TransitionApplied(uint256 indexed instanceId, bytes32 previousState, bytes32 nextState, bytes32 actionHash, address executor);

    function publishDefinition(bytes32 definitionId, bytes32 initialState, bytes32 definitionHash, bytes32 extensionId, uint64 extensionVersion, bool restricted)
        external
        returns (uint64 version)
    {
        if (definitionId == bytes32(0) || initialState == bytes32(0) || definitionHash == bytes32(0)) revert InvalidDefinition();
        if ((extensionId == bytes32(0)) != (extensionVersion == 0)) revert InvalidDefinition();
        version = _latestVersion[definitionId] + 1;
        _latestVersion[definitionId] = version;
        _definitions[definitionId][version] = Definition(definitionId, initialState, definitionHash, extensionId, extensionVersion, version, msg.sender, restricted);
        emit DefinitionPublished(definitionId, version, msg.sender, initialState, definitionHash, extensionId, extensionVersion, restricted);
    }

    function createInstance(bytes32 definitionId, bytes32 initialState) external returns (uint256 instanceId) {
        uint64 version = _latestVersion[definitionId];
        Definition memory definition = _definitions[definitionId][version];
        if (version == 0) revert DefinitionNotFound();
        if (definition.restricted && msg.sender != definition.publisher) revert RestrictedCreation();
        if (initialState != definition.initialState) revert InvalidState();

        instanceId = _nextInstanceId++;
        _instances[instanceId] = Instance(definitionId, version, initialState, msg.sender, uint64(block.timestamp), true);
        emit InstanceCreated(instanceId, definitionId, version, msg.sender, initialState);
    }

    function transition(uint256 instanceId, bytes32 nextState, bytes32 actionHash) external {
        if (nextState == bytes32(0) || actionHash == bytes32(0)) revert InvalidState();
        Instance storage instance = _instances[instanceId];
        if (!instance.exists) revert InstanceNotFound();
        if (msg.sender != instance.creator) revert Unauthorized();
        if (_actionUsed[instanceId][actionHash]) revert ActionAlreadyUsed();

        _actionUsed[instanceId][actionHash] = true;
        bytes32 previousState = instance.state;
        instance.state = nextState;
        emit TransitionApplied(instanceId, previousState, nextState, actionHash, msg.sender);
    }

    function getDefinition(bytes32 definitionId, uint64 version) external view returns (Definition memory) {
        Definition memory definition = _definitions[definitionId][version];
        if (definition.version == 0) revert DefinitionNotFound();
        return definition;
    }

    function getInstance(uint256 instanceId) external view returns (Instance memory) {
        Instance memory instance = _instances[instanceId];
        if (!instance.exists) revert InstanceNotFound();
        return instance;
    }

    function actionUsed(uint256 instanceId, bytes32 actionHash) external view returns (bool) {
        return _actionUsed[instanceId][actionHash];
    }
}
