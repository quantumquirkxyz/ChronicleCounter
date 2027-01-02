// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface IChronicleExtensionRegistry {
    struct ExtensionReference {
        bytes32 extensionId;
        uint64 version;
        address implementation;
        bytes32 codeHash;
        address publisher;
        bool active;
    }

    function registerExtension(
        bytes32 extensionId,
        address implementation,
        bytes32 codeHash
    ) external returns (uint64 version);

    function getExtension(bytes32 extensionId, uint64 version)
        external
        view
        returns (ExtensionReference memory);
}
