// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {ChronicleAsyncExecution} from "../contracts/core/ChronicleAsyncExecution.sol";

contract ChronicleAsyncExecutionTest is Test {
    ChronicleAsyncExecution private asyncExecution;

    function setUp() public { asyncExecution = new ChronicleAsyncExecution(); }

    function testRequestAndSettleOnce() public {
        uint256 id = asyncExecution.request(1, keccak256("request"), uint64(block.timestamp + 1 days));
        asyncExecution.settle(id, keccak256("result"));
        vm.expectRevert(ChronicleAsyncExecution.AlreadySettled.selector);
        asyncExecution.settle(id, keccak256("again"));
    }

    function testTimeoutAfterDeadline() public {
        uint256 id = asyncExecution.request(1, keccak256("request"), uint64(block.timestamp + 1));
        vm.warp(block.timestamp + 2);
        asyncExecution.timeout(id);
        assertTrue(asyncExecution.getExecution(id).settled);
    }
}
