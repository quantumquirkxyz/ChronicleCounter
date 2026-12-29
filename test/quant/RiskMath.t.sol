// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {RiskMath} from "../../contracts/quant/risk/RiskMath.sol";

contract RiskMathHarness {
    function pnlWad(int256 quantity, uint256 entry, uint256 exit) external pure returns (int256) {
        return RiskMath.pnlWad(quantity, entry, exit);
    }

    function notionalWad(uint256 quantity, uint256 price) external pure returns (uint256) {
        return RiskMath.notionalWad(quantity, price);
    }

    function enforceLimit(uint256 value, uint256 limit) external pure {
        RiskMath.enforceLimit(value, limit);
    }
}

contract RiskMathTest is Test {
    RiskMathHarness private harness;

    function setUp() public {
        harness = new RiskMathHarness();
    }

    function testProfitAndLossUsesWadScale() public {
        assertEq(harness.pnlWad(2e18, 100e18, 125e18), 50e18);
        assertEq(harness.pnlWad(-2e18, 100e18, 125e18), -50e18);
    }

    function testNotionalUsesWadScale() public {
        assertEq(harness.notionalWad(2e18, 125e18), 250e18);
    }

    function testRejectsZeroEntryPrice() public {
        vm.expectRevert(RiskMath.InvalidPrice.selector);
        harness.pnlWad(1e18, 0, 100e18);
    }

    function testEnforcesPositiveLimit() public {
        vm.expectRevert(RiskMath.LimitExceeded.selector);
        harness.enforceLimit(101, 100);
        harness.enforceLimit(100, 100);
    }
}
