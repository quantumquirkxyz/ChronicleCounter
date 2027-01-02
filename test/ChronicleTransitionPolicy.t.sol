// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {ChronicleTransitionPolicy} from "../contracts/core/ChronicleTransitionPolicy.sol";

contract ChronicleTransitionPolicyTest is Test {
    ChronicleTransitionPolicy private policy;
    bytes32 private constant DEF = keccak256("def");
    bytes32 private constant DRAFT = keccak256("draft");
    bytes32 private constant DONE = keccak256("done");

    function setUp() public { policy = new ChronicleTransitionPolicy(); }

    function testAllowsDeclaredEdgesAndBlocksTerminal() public {
        policy.registerDefinition(DEF, 1, address(this));
        policy.defineTransition(DEF, 1, DRAFT, DONE, true);
        assertTrue(policy.isAllowed(DEF, 1, DRAFT, DONE));
        assertTrue(policy.isTerminal(DEF, 1, DONE));
        assertFalse(policy.isAllowed(DEF, 1, DONE, DRAFT));
    }

    function testOnlyOwnerDefinesTransitions() public {
        policy.registerDefinition(DEF, 1, address(this));
        vm.prank(address(0xBEEF));
        vm.expectRevert(ChronicleTransitionPolicy.Unauthorized.selector);
        policy.defineTransition(DEF, 1, DRAFT, DONE, true);
    }
}
