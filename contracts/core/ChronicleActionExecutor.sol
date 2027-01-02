// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {IChronicleAction} from "../interfaces/IChronicleAction.sol";
import {IChronicleExtensionRegistry} from "../interfaces/IChronicleExtensionRegistry.sol";

contract ChronicleActionExecutor {
    error InvalidInput();
    error Unauthorized();
    error ExtensionMismatch();
    error ActionFailed();
    error Reentrant();

    IChronicleExtensionRegistry public immutable registry;
    bool private _entered;

    event ActionExecuted(uint256 indexed instanceId, bytes32 indexed extensionId, uint64 indexed version, bytes32 contextHash, bytes32 resultHash);

    constructor(address registryAddress) {
        if (registryAddress == address(0)) revert InvalidInput();
        registry = IChronicleExtensionRegistry(registryAddress);
    }

    modifier nonReentrant() {
        if (_entered) revert Reentrant();
        _entered = true;
        _;
        _entered = false;
    }

    function execute(
        uint256 instanceId,
        bytes32 extensionId,
        uint64 version,
        bytes32 contextHash,
        bytes calldata input,
        uint64 gasLimit
    ) external nonReentrant returns (bytes32 resultHash) {
        if (instanceId == 0 || extensionId == bytes32(0) || version == 0 || contextHash == bytes32(0) || gasLimit < 25_000) {
            revert InvalidInput();
        }

        IChronicleExtensionRegistry.ExtensionReference memory ext = registry.getExtension(extensionId, version);
        if (!ext.active || ext.implementation.codehash != ext.codeHash) revert ExtensionMismatch();

        (bool ok, bytes memory data) = ext.implementation.call{gas: gasLimit}(
            abi.encodeCall(IChronicleAction.execute, (contextHash, input))
        );
        if (!ok || data.length != 32) revert ActionFailed();
        resultHash = abi.decode(data, (bytes32));
        if (resultHash == bytes32(0)) revert ActionFailed();
        emit ActionExecuted(instanceId, extensionId, version, contextHash, resultHash);
    }
}
