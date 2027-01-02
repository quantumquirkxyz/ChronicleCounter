// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {IChronicleStateGraph} from "../interfaces/IChronicleStateGraph.sol";

/// @title Chronicle State Graph
/// @notice Stores explicit workflow edges for deterministic transition validation.
contract ChronicleStateGraph is IChronicleStateGraph {
    error InvalidEdge();
    error Unauthorized();

    mapping(bytes32 => mapping(uint64 => mapping(bytes32 => mapping(bytes32 => bool)))) private _edges;
    mapping(bytes32 => mapping(uint64 => address)) private _owners;

    event EdgeDefined(
        bytes32 indexed definitionId,
        uint64 indexed version,
        bytes32 indexed fromState,
        bytes32 toState,
        address owner
    );

    function registerDefinition(bytes32 definitionId, uint64 version) external {
        if (definitionId == bytes32(0) || version == 0 || _owners[definitionId][version] != address(0)) {
            revert InvalidEdge();
        }
        _owners[definitionId][version] = msg.sender;
    }

    function defineEdge(bytes32 definitionId, uint64 version, bytes32 fromState, bytes32 toState) external {
        if (_owners[definitionId][version] != msg.sender) revert Unauthorized();
        if (fromState == bytes32(0) || toState == bytes32(0) || fromState == toState) revert InvalidEdge();
        _edges[definitionId][version][fromState][toState] = true;
        emit EdgeDefined(definitionId, version, fromState, toState, msg.sender);
    }

    function edgeAllowed(bytes32 definitionId, uint64 version, bytes32 fromState, bytes32 toState)
        external
        view
        returns (bool)
    {
        return _edges[definitionId][version][fromState][toState];
    }
}
