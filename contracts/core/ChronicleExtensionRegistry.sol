// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {IChronicleExtensionRegistry} from "../interfaces/IChronicleExtensionRegistry.sol";

/// @title Chronicle Extension Registry
/// @notice Registers immutable, versioned extension references.
contract ChronicleExtensionRegistry is IChronicleExtensionRegistry {
    error InvalidExtension();
    error ExtensionNotFound();
    error Unauthorized();

    address public immutable administrator;
    mapping(bytes32 => mapping(uint64 => ExtensionReference)) private _extensions;
    mapping(bytes32 => uint64) private _latestVersion;

    event ExtensionRegistered(bytes32 indexed extensionId, uint64 indexed version, address indexed implementation, bytes32 codeHash, address publisher);

    constructor() {
        administrator = msg.sender;
    }

    function registerExtension(bytes32 extensionId, address implementation, bytes32 codeHash)
        external
        returns (uint64 version)
    {
        if (msg.sender != administrator) revert Unauthorized();
        if (extensionId == bytes32(0) || implementation.code.length == 0 || codeHash == bytes32(0)) {
            revert InvalidExtension();
        }
        if (bytes32(implementation.codehash) != codeHash) revert InvalidExtension();

        version = _latestVersion[extensionId] + 1;
        _latestVersion[extensionId] = version;
        _extensions[extensionId][version] = ExtensionReference(
            extensionId, version, implementation, codeHash, msg.sender, true
        );
        emit ExtensionRegistered(extensionId, version, implementation, codeHash, msg.sender);
    }

    function getExtension(bytes32 extensionId, uint64 version)
        external
        view
        returns (ExtensionReference memory)
    {
        ExtensionReference memory reference = _extensions[extensionId][version];
        if (reference.version == 0) revert ExtensionNotFound();
        return reference;
    }

    function latestVersion(bytes32 extensionId) external view returns (uint64) {
        return _latestVersion[extensionId];
    }
}
