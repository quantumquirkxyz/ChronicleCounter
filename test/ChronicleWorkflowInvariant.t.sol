// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {ChronicleWorkflow} from "../contracts/core/ChronicleWorkflow.sol";
import {IChronicleWorkflow} from "../contracts/interfaces/IChronicleWorkflow.sol";

contract ChronicleWorkflowInvariantTest is Test {
    ChronicleWorkflow private workflow;
    bytes32 private constant DEFINITION = keccak256("invariant");
    bytes32 private constant STATE = keccak256("state");
    bytes32 private constant HASH = keccak256("hash");

    function setUp() public {
        workflow = new ChronicleWorkflow();
        workflow.publishDefinition(DEFINITION, STATE, HASH, bytes32(0), 0, false);
    }

    function testInvariantInstanceFieldsRemainBound() public {
        uint256 instanceId = workflow.createInstance(DEFINITION, 1, STATE);
        IChronicleWorkflow.Instance memory beforeInstance = workflow.getInstance(instanceId);

        workflow.transition(instanceId, keccak256("next"), keccak256("action"));

        IChronicleWorkflow.Instance memory afterInstance = workflow.getInstance(instanceId);
        assertEq(afterInstance.definitionId, beforeInstance.definitionId);
        assertEq(afterInstance.definitionVersion, beforeInstance.definitionVersion);
        assertEq(afterInstance.creator, beforeInstance.creator);
        assertEq(afterInstance.createdAt, beforeInstance.createdAt);
    }

    function test_RevertWhen_UnauthorizedTransitionDoesNotConsumeAction() public {
        uint256 instanceId = workflow.createInstance(DEFINITION, 1, STATE);
        bytes32 action = keccak256("failed");

        vm.prank(address(0xBEEF));
        vm.expectRevert(ChronicleWorkflow.Unauthorized.selector);
        workflow.transition(instanceId, keccak256("next"), action);

        assertFalse(workflow.actionUsed(instanceId, action));
    }

    function testActionNamespaceIsPerInstance() public {
        uint256 first = workflow.createInstance(DEFINITION, 1, STATE);
        uint256 second = workflow.createInstance(DEFINITION, 1, STATE);
        bytes32 action = keccak256("shared-action");

        workflow.transition(first, keccak256("first"), action);
        workflow.transition(second, keccak256("second"), action);

        assertTrue(workflow.actionUsed(first, action));
        assertTrue(workflow.actionUsed(second, action));
    }
}
