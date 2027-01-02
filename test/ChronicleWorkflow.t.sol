// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {ChronicleWorkflow} from "../contracts/core/ChronicleWorkflow.sol";
import {IChronicleWorkflow} from "../contracts/interfaces/IChronicleWorkflow.sol";

contract ChronicleWorkflowTest is Test {
    ChronicleWorkflow private workflow;
    bytes32 private constant DEFINITION = keccak256("approval");
    bytes32 private constant DRAFT = keccak256("draft");
    bytes32 private constant APPROVED = keccak256("approved");
    bytes32 private constant HASH = keccak256("definition-v1");
    bytes32 private constant ACTION = keccak256("approve");

    function setUp() public {
        workflow = new ChronicleWorkflow();
    }

    function testPublishesImmutableVersionsAndPinsExtension() public {
        assertEq(workflow.publishDefinition(DEFINITION, DRAFT, HASH, keccak256("policy"), 1, false), 1);
        assertEq(workflow.publishDefinition(DEFINITION, DRAFT, keccak256("definition-v2"), keccak256("policy"), 2, false), 2);

        IChronicleWorkflow.Definition memory first = workflow.getDefinition(DEFINITION, 1);
        IChronicleWorkflow.Definition memory second = workflow.getDefinition(DEFINITION, 2);
        assertEq(first.definitionHash, HASH);
        assertEq(first.extensionVersion, 1);
        assertFalse(first.definitionHash == second.definitionHash);
        assertEq(second.extensionVersion, 2);
    }

    function testInstancesAreIsolatedAndVersionPinned() public {
        workflow.publishDefinition(DEFINITION, DRAFT, HASH, bytes32(0), 0, false);
        uint256 first = workflow.createInstance(DEFINITION, 1, DRAFT);
        uint256 second = workflow.createInstance(DEFINITION, 1, DRAFT);

        workflow.transition(first, APPROVED, ACTION);

        IChronicleWorkflow.Instance memory firstInstance = workflow.getInstance(first);
        IChronicleWorkflow.Instance memory secondInstance = workflow.getInstance(second);
        assertEq(firstInstance.state, APPROVED);
        assertEq(secondInstance.state, DRAFT);
        assertEq(firstInstance.definitionVersion, 1);
    }

    function testRejectsReplayForAnInstance() public {
        workflow.publishDefinition(DEFINITION, DRAFT, HASH, bytes32(0), 0, false);
        uint256 instanceId = workflow.createInstance(DEFINITION, 1, DRAFT);
        workflow.transition(instanceId, APPROVED, ACTION);

        vm.expectRevert(ChronicleWorkflow.ActionAlreadyUsed.selector);
        workflow.transition(instanceId, DRAFT, ACTION);
        assertTrue(workflow.actionUsed(instanceId, ACTION));
    }

    function testOnlyCreatorCanTransition() public {
        workflow.publishDefinition(DEFINITION, DRAFT, HASH, bytes32(0), 0, false);
        uint256 instanceId = workflow.createInstance(DEFINITION, 1, DRAFT);

        vm.prank(address(0xBEEF));
        vm.expectRevert(ChronicleWorkflow.Unauthorized.selector);
        workflow.transition(instanceId, APPROVED, ACTION);
    }

    function testRestrictedCreation() public {
        workflow.publishDefinition(DEFINITION, DRAFT, HASH, bytes32(0), 0, true);

        vm.prank(address(0xBEEF));
        vm.expectRevert(ChronicleWorkflow.RestrictedCreation.selector);
        workflow.createInstance(DEFINITION, 1, DRAFT);
    }
}
