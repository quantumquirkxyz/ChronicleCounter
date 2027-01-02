// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface IChronicleEngine {
    struct Instance {
        bytes32 definitionId;
        uint64 definitionVersion;
        bytes32 state;
        address creator;
        bool terminal;
    }

    function createInstance(bytes32 definitionId, uint64 version, bytes32 initialState)
        external returns (uint256 instanceId);
    function transition(uint256 instanceId, bytes32 nextState, bytes32 actionHash) external;
    function getInstance(uint256 instanceId) external view returns (Instance memory);
}
