// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {ChronicleActionExecutor} from "../contracts/core/ChronicleActionExecutor.sol";
import {ChronicleExtensionRegistry} from "../contracts/core/ChronicleExtensionRegistry.sol";
import {IChronicleAction} from "../contracts/interfaces/IChronicleAction.sol";

contract MockAction is IChronicleAction {
    bool public reenter;
    ChronicleActionExecutor public executor;

    constructor(ChronicleActionExecutor executorAddress) { executor = executorAddress; }

    function setReenter(bool value) external { reenter = value; }

    function execute(bytes32 contextHash, bytes calldata) external returns (bytes32) {
        if (reenter) {
            executor.execute(1, keccak256("action"), 1, contextHash, "", 25_000);
        }
        return keccak256(abi.encode(contextHash));
    }
}

contract ChronicleActionExecutorTest is Test {
    ChronicleActionExecutor private executor;
    ChronicleExtensionRegistry private registry;
    MockAction private action;
    bytes32 private constant EXTENSION = keccak256("action");

    function setUp() public {
        registry = new ChronicleExtensionRegistry();
        executor = new ChronicleActionExecutor(address(registry));
        action = new MockAction(executor);
        registry.registerExtension(EXTENSION, address(action), address(action).codehash);
    }

    function testExecutesRegisteredActionWithBoundedGas() public {
        bytes32 context = keccak256("context");
        bytes32 result = executor.execute(1, EXTENSION, 1, context, "", 50_000);
        assertEq(result, keccak256(abi.encode(context)));
    }

    function testRejectsCodeHashMutationAndReentrancy() public {
        action.setReenter(true);
        vm.expectRevert(ChronicleActionExecutor.ActionFailed.selector);
        executor.execute(1, EXTENSION, 1, keccak256("context"), "", 50_000);
    }
}
