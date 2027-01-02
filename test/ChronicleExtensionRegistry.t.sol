// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {ChronicleExtensionRegistry} from "../contracts/core/ChronicleExtensionRegistry.sol";
import {IChronicleExtensionRegistry} from "../contracts/interfaces/IChronicleExtensionRegistry.sol";

contract ChronicleExtensionRegistryTest is Test {
    ChronicleExtensionRegistry private registry;
    bytes32 private constant EXTENSION = keccak256("approval-policy");

    function setUp() public {
        registry = new ChronicleExtensionRegistry();
    }

    function testVersionsAreAppendOnly() public {
        bytes32 hash = address(this).codehash;
        assertEq(registry.registerExtension(EXTENSION, address(this), hash), 1);
        assertEq(registry.registerExtension(EXTENSION, address(registry), address(registry).codehash), 2);

        IChronicleExtensionRegistry.ExtensionReference memory first = registry.getExtension(EXTENSION, 1);
        IChronicleExtensionRegistry.ExtensionReference memory second = registry.getExtension(EXTENSION, 2);
        assertEq(first.implementation, address(this));
        assertEq(first.codeHash, hash);
        assertEq(second.implementation, address(registry));
        assertEq(registry.latestVersion(EXTENSION), 2);
    }

    function testRejectsInvalidReference() public {
        vm.expectRevert(ChronicleExtensionRegistry.InvalidExtension.selector);
        registry.registerExtension(EXTENSION, address(0), bytes32(uint256(1)));

        vm.expectRevert(ChronicleExtensionRegistry.InvalidExtension.selector);
        registry.registerExtension(EXTENSION, address(this), bytes32(uint256(1)));

        vm.expectRevert(ChronicleExtensionRegistry.InvalidExtension.selector);
        registry.registerExtension(EXTENSION, address(0x1111), bytes32(uint256(1)));
    }

    function testMissingVersionReverts() public {
        vm.expectRevert(ChronicleExtensionRegistry.ExtensionNotFound.selector);
        registry.getExtension(EXTENSION, 1);
    }
}
