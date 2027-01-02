// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {ChronicleStateGraph} from "../contracts/core/ChronicleStateGraph.sol";

contract ChronicleStateGraphTest is Test {
    ChronicleStateGraph private graph;
    bytes32 private constant DEFINITION = keccak256("approval");
    bytes32 private constant DRAFT = keccak256("draft");
    bytes32 private constant APPROVED = keccak256("approved");

    function setUp() public {
        graph = new ChronicleStateGraph();
    }

    function testDefinesOnlyAuthorizedEdges() public {
        graph.registerDefinition(DEFINITION, 1);
        graph.defineEdge(DEFINITION, 1, DRAFT, APPROVED);
        assertTrue(graph.edgeAllowed(DEFINITION, 1, DRAFT, APPROVED));

        vm.prank(address(0xBEEF));
        vm.expectRevert(ChronicleStateGraph.Unauthorized.selector);
        graph.defineEdge(DEFINITION, 1, APPROVED, DRAFT);
    }

    function testRejectsSelfEdges() public {
        graph.registerDefinition(DEFINITION, 1);
        vm.expectRevert(ChronicleStateGraph.InvalidEdge.selector);
        graph.defineEdge(DEFINITION, 1, DRAFT, DRAFT);
    }
}
