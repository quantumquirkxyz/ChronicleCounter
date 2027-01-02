// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface IChronicleAsyncExecution {
    struct Execution { uint256 instanceId; address requester; uint64 nonce; uint64 deadline; bytes32 requestHash; bool settled; }
    function request(uint256 instanceId, bytes32 requestHash, uint64 deadline) external returns (uint256 executionId);
    function settle(uint256 executionId, bytes32 resultHash) external;
    function timeout(uint256 executionId) external;
    function getExecution(uint256 executionId) external view returns (Execution memory);
}
