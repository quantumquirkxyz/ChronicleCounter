// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {IChronicleEngine} from "../interfaces/IChronicleEngine.sol";
import {IChronicleExtensionRegistry} from "../interfaces/IChronicleExtensionRegistry.sol";
import {IChronicleTransitionPolicy} from "../interfaces/IChronicleTransitionPolicy.sol";

contract ChronicleEngine is IChronicleEngine {
    error UnknownDefinition();
    error InvalidState();
    error Unauthorized();
    error Replay();
    error IllegalTransition();
    error TerminalState();

    IChronicleExtensionRegistry public immutable extensionRegistry;
    IChronicleTransitionPolicy public immutable transitionPolicy;
    mapping(bytes32 => mapping(uint64 => bool)) private _definitions;
    mapping(bytes32 => mapping(uint64 => bytes32)) private _initialStates;
    mapping(uint256 => Instance) private _instances;
    mapping(uint256 => mapping(bytes32 => bool)) private _used;
    uint256 private _nextId = 1;

    event DefinitionBound(bytes32 indexed definitionId, uint64 indexed version, bytes32 initialState, bytes32 extensionId, uint64 extensionVersion);
    event InstanceCreated(uint256 indexed instanceId, bytes32 indexed definitionId, uint64 indexed version, address creator);
    event TransitionApplied(uint256 indexed instanceId, bytes32 previousState, bytes32 nextState, bytes32 actionHash);

    constructor(address registry, address policy) {
        if (registry == address(0) || policy == address(0)) revert UnknownDefinition();
        extensionRegistry = IChronicleExtensionRegistry(registry);
        transitionPolicy = IChronicleTransitionPolicy(policy);
    }

    function bindDefinition(bytes32 definitionId, uint64 version, bytes32 initialState, bytes32 extensionId, uint64 extensionVersion) external {
        if (definitionId == bytes32(0) || version == 0 || initialState == bytes32(0)) revert InvalidState();
        IChronicleExtensionRegistry.ExtensionReference memory ext = extensionRegistry.getExtension(extensionId, extensionVersion);
        _definitions[definitionId][version] = true;
        _initialStates[definitionId][version] = initialState;
        emit DefinitionBound(definitionId, version, initialState, ext.extensionId, ext.version);
    }

    function createInstance(bytes32 definitionId, uint64 version, bytes32 initialState) external returns (uint256 instanceId) {
        if (!_definitions[definitionId][version] || _initialStates[definitionId][version] != initialState) revert UnknownDefinition();
        instanceId = _nextId++;
        _instances[instanceId] = Instance(definitionId, version, initialState, msg.sender, false);
        emit InstanceCreated(instanceId, definitionId, version, msg.sender);
    }

    function transition(uint256 instanceId, bytes32 nextState, bytes32 actionHash) external {
        Instance storage instance = _instances[instanceId];
        if (instance.creator == address(0)) revert UnknownDefinition();
        if (msg.sender != instance.creator) revert Unauthorized();
        if (instance.terminal) revert TerminalState();
        if (actionHash == bytes32(0) || _used[instanceId][actionHash]) revert Replay();
        if (!transitionPolicy.isAllowed(instance.definitionId, instance.definitionVersion, instance.state, nextState)) revert IllegalTransition();
        _used[instanceId][actionHash] = true;
        bytes32 previousState = instance.state;
        instance.state = nextState;
        instance.terminal = transitionPolicy.isTerminal(instance.definitionId, instance.definitionVersion, nextState);
        emit TransitionApplied(instanceId, previousState, nextState, actionHash);
    }

    function getInstance(uint256 instanceId) external view returns (Instance memory) {
        Instance memory instance = _instances[instanceId];
        if (instance.creator == address(0)) revert UnknownDefinition();
        return instance;
    }
}
