// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {IChronicleAsyncExecution} from "../interfaces/IChronicleAsyncExecution.sol";

contract ChronicleAsyncExecution is IChronicleAsyncExecution {
    error InvalidRequest();
    error NotFound();
    error Unauthorized();
    error Expired();
    error AlreadySettled();

    mapping(uint256 => Execution) private _executions;
    mapping(uint256 => uint64) private _nonces;
    uint256 private _nextExecutionId = 1;

    event AsyncRequested(uint256 indexed executionId, uint256 indexed instanceId, address requester, uint64 nonce, uint64 deadline, bytes32 requestHash);
    event AsyncSettled(uint256 indexed executionId, bytes32 resultHash);
    event AsyncTimedOut(uint256 indexed executionId);

    function request(uint256 instanceId, bytes32 requestHash, uint64 deadline) external returns (uint256 executionId) {
        if (instanceId == 0 || requestHash == bytes32(0) || deadline <= block.timestamp) revert InvalidRequest();
        uint64 nonce = ++_nonces[instanceId];
        executionId = _nextExecutionId++;
        _executions[executionId] = Execution(instanceId, msg.sender, nonce, deadline, requestHash, false);
        emit AsyncRequested(executionId, instanceId, msg.sender, nonce, deadline, requestHash);
    }

    function settle(uint256 executionId, bytes32 resultHash) external {
        Execution storage execution = _executions[executionId];
        if (execution.instanceId == 0) revert NotFound();
        if (msg.sender != execution.requester) revert Unauthorized();
        if (block.timestamp > execution.deadline) revert Expired();
        if (execution.settled || resultHash == bytes32(0)) revert AlreadySettled();
        execution.settled = true;
        emit AsyncSettled(executionId, resultHash);
    }

    function timeout(uint256 executionId) external {
        Execution storage execution = _executions[executionId];
        if (execution.instanceId == 0) revert NotFound();
        if (execution.settled) revert AlreadySettled();
        if (block.timestamp <= execution.deadline) revert Expired();
        if (msg.sender != execution.requester) revert Unauthorized();
        execution.settled = true;
        emit AsyncTimedOut(executionId);
    }

    function getExecution(uint256 executionId) external view returns (Execution memory) {
        Execution memory execution = _executions[executionId];
        if (execution.instanceId == 0) revert NotFound();
        return execution;
    }
}
