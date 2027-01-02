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

    function testPublishesImmutableVersions() public {
        assertEq(workflow.publishDefinition(DEFINITION, DRAFT, HASH, false), 1);
        assertEq(workflow.publishDefinition(DEFINITION, DRAFT, keccak256("definition-v2"), false), 2);

        IChronicleWorkflow.Definition memory first = workflow.getDefinition(DEFINITION, 1);
        IChronicleWorkflow.Definition memory second = workflow.getDefinition(DEFINITION, 2);
        assertEq(first.definitionHash, HASH);
        assertFalse(first.definitionHash == second.definitionHash);
    }

    function testInstancesAreIsolated() public {
        workflow.publishDefinition(DEFINITION, DRAFT, HASH, false);
        uint256 first = workflow.createInstance(DEFINITION, DRAFT);
        uint256 second = workflow.createInstance(DEFINITION, DRAFT);

        workflow.transition(first, APPROVED, ACTION);

        assertEq(workflow.getInstance(first).state, APPROVED);
        assertEq(workflow.getInstance(second).state, DRAFT);
    }

    function testOnlyCreatorCanTransition() public {
        workflow.publishDefinition(DEFINITION, DRAFT, HASH, false);
        uint256 instanceId = workflow.createInstance(DEFINITION, DRAFT);

        vm.prank(address(0xBEEF));
        vm.expectRevert(ChronicleWorkflow.Unauthorized.selector);
        workflow.transition(instanceId, APPROVED, ACTION);
    }

    function testRestrictedCreation() public {
        workflow.publishDefinition(DEFINITION, DRAFT, HASH, true);

        vm.prank(address(0xBEEF));
        vm.expectRevert(ChronicleWorkflow.RestrictedCreation.selector);
        workflow.createInstance(DEFINITION, DRAFT);
    }
}
