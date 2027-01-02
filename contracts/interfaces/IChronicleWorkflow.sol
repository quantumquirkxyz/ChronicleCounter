// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface IChronicleWorkflow {
    struct Definition {
        bytes32 definitionId;
        bytes32 initialState;
        bytes32 definitionHash;
        uint64 version;
        address publisher;
        bool restricted;
    }

    struct Instance {
        bytes32 definitionId;
        bytes32 state;
        address creator;
        uint64 createdAt;
        bool exists;
    }

    function publishDefinition(
        bytes32 definitionId,
        bytes32 initialState,
        bytes32 definitionHash,
        bool restricted
    ) external returns (uint64 version);

    function createInstance(bytes32 definitionId, bytes32 initialState)
        external
        returns (uint256 instanceId);

    function transition(uint256 instanceId, bytes32 nextState, bytes32 actionHash)
        external;

    function getDefinition(bytes32 definitionId, uint64 version)
        external
        view
        returns (Definition memory);

    function getInstance(uint256 instanceId)
        external
        view
        returns (Instance memory);
}
