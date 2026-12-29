// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {FixedPointMath} from "../../contracts/quant/math/FixedPointMath.sol";

contract FixedPointMathHarness {
    function divDown(uint256 x, uint256 y) external pure returns (uint256) {
        return FixedPointMath.divWadDown(x, y);
    }

    function mulDown(uint256 x, uint256 y) external pure returns (uint256) {
        return FixedPointMath.mulWadDown(x, y);
    }
}

contract FixedPointMathTest is Test {
    using FixedPointMath for uint256;

    FixedPointMathHarness private harness;

    function setUp() public {
        harness = new FixedPointMathHarness();
    }

    function testMulWadDown() public {
        assertEq(FixedPointMath.mulWadDown(2e18, 3e18), 6e18);
        assertEq(FixedPointMath.mulWadDown(15e17, 2e17), 3e17);
    }

    function testMulWadUpRoundsAwayFromZero() public {
        assertEq(FixedPointMath.mulWadUp(1, 1e18), 1);
        assertEq(FixedPointMath.mulWadUp(1, 1), 1);
    }

    function testDivWadDownAndUp() public {
        assertEq(FixedPointMath.divWadDown(3e18, 2e18), 15e17);
        assertEq(FixedPointMath.divWadUp(3e18 + 1, 2e18), 15e17 + 1);
    }

    function testAbsDiff() public {
        assertEq(FixedPointMath.absDiff(9, 4), 5);
        assertEq(FixedPointMath.absDiff(4, 9), 5);
    }

    function testRevertOnDivisionByZero() public {
        vm.expectRevert(FixedPointMath.DivisionByZero.selector);
        harness.divDown(1e18, 0);
    }

    function testRevertOnMultiplicationOverflow() public {
        vm.expectRevert(FixedPointMath.MulOverflow.selector);
        harness.mulDown(type(uint256).max, 2);
    }

    function testFuzzMulWadDownNeverExceedsExactProduct(uint128 x, uint128 y) public {
        uint256 xWad = uint256(x);
        uint256 yWad = uint256(y);
        uint256 result = FixedPointMath.mulWadDown(xWad, yWad);
        assertLe(result, (xWad * yWad) / 1e18);
    }
}
