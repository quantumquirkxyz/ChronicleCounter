// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {ChronicleEngine} from "../contracts/core/ChronicleEngine.sol";
import {ChronicleExtensionRegistry} from "../contracts/core/ChronicleExtensionRegistry.sol";
import {ChronicleTransitionPolicy} from "../contracts/core/ChronicleTransitionPolicy.sol";

contract ChronicleEngineTest is Test {
    ChronicleEngine private engine;
    ChronicleExtensionRegistry private registry;
    ChronicleTransitionPolicy private policy;
    bytes32 private constant DEF = keccak256("def");
    bytes32 private constant DRAFT = keccak256("draft");
    bytes32 private constant DONE = keccak256("done");

    function setUp() public {
        registry = new ChronicleExtensionRegistry();
        policy = new ChronicleTransitionPolicy();
        engine = new ChronicleEngine(address(registry), address(policy));
        uint64 version = registry.registerExtension(keccak256("policy"), address(registry), address(registry).codehash);
        policy.registerDefinition(DEF, 1, address(this));
        policy.defineTransition(DEF, 1, DRAFT, DONE, true);
        engine.bindDefinition(DEF, 1, DRAFT, keccak256("policy"), version);
    }

    function testRejectsIllegalTransitionAndEnforcesTerminality() public {
        uint256 id = engine.createInstance(DEF, 1, DRAFT);
        vm.expectRevert(ChronicleEngine.IllegalTransition.selector);
        engine.transition(id, DRAFT, keccak256("self"));

        engine.transition(id, DONE, keccak256("complete"));
        vm.expectRevert(ChronicleEngine.TerminalState.selector);
        engine.transition(id, DRAFT, keccak256("after"));
    }
}
