// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface IChronicleAction {
    function execute(bytes32 contextHash, bytes calldata input) external returns (bytes32 resultHash);
}
