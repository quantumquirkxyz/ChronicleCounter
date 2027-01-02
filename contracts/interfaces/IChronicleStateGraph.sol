// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface IChronicleStateGraph {
    function defineEdge(bytes32 definitionId, uint64 version, bytes32 fromState, bytes32 toState) external;
    function edgeAllowed(bytes32 definitionId, uint64 version, bytes32 fromState, bytes32 toState)
        external
        view
        returns (bool);
}
