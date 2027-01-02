// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface IChronicleTransitionPolicy {
    function registerDefinition(bytes32 definitionId, uint64 version, address owner) external;
    function defineTransition(bytes32 definitionId, uint64 version, bytes32 fromState, bytes32 toState, bool terminal) external;
    function isAllowed(bytes32 definitionId, uint64 version, bytes32 fromState, bytes32 toState) external view returns (bool);
    function isTerminal(bytes32 definitionId, uint64 version, bytes32 state) external view returns (bool);
}
