// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {ChronicleExtensionRegistry} from "../contracts/core/ChronicleExtensionRegistry.sol";

contract ChronicleExtensionRegistryTest is Test {
    ChronicleExtensionRegistry private registry;
    bytes32 private constant EXTENSION = keccak256("approval-policy");
    bytes32 private constant HASH_V1 = keccak256("policy-v1");
    bytes32 private constant HASH_V2 = keccak256("policy-v2");

    function setUp() public {
        registry = new ChronicleExtensionRegistry();
    }

    function testVersionsAreAppendOnly() public {
        assertEq(registry.registerExtension(EXTENSION, address(0x1111), HASH_V1), 1);
        assertEq(registry.registerExtension(EXTENSION, address(0x2222), HASH_V2), 2);

        assertEq(registry.getExtension(EXTENSION, 1).implementation, address(0x1111));
        assertEq(registry.getExtension(EXTENSION, 1).codeHash, HASH_V1);
        assertEq(registry.getExtension(EXTENSION, 2).implementation, address(0x2222));
    }

    function testRejectsInvalidReference() public {
        vm.expectRevert(ChronicleExtensionRegistry.InvalidExtension.selector);
        registry.registerExtension(EXTENSION, address(0), HASH_V1);

        vm.expectRevert(ChronicleExtensionRegistry.InvalidExtension.selector);
        registry.registerExtension(EXTENSION, address(0x1111), bytes32(0));
    }

    function testMissingVersionReverts() public {
        vm.expectRevert(ChronicleExtensionRegistry.ExtensionNotFound.selector);
        registry.getExtension(EXTENSION, 1);
    }
}
