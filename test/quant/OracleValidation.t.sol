// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {OracleValidation} from "../../contracts/quant/oracle/OracleValidation.sol";

contract OracleValidationHarness {
    function validate(
        OracleValidation.Price memory price,
        uint64 nowTimestamp,
        uint64 maxAge,
        uint8 expectedDecimals,
        uint256 minAnswer,
        uint256 maxAnswer
    ) external pure {
        OracleValidation.validate(
            price,
            nowTimestamp,
            maxAge,
            expectedDecimals,
            minAnswer,
            maxAnswer
        );
    }
}

contract OracleValidationTest is Test {
    OracleValidationHarness private harness;

    function setUp() public {
        harness = new OracleValidationHarness();
    }

    function testAcceptsFreshCompleteRound() public {
        OracleValidation.Price memory price =
            OracleValidation.Price(50_000e8, 8, 100, 3, 3);
        harness.validate(price, 150, 60, 8, 1, 100_000e8);
    }

    function testRejectsIncompleteRound() public {
        OracleValidation.Price memory price =
            OracleValidation.Price(50_000e8, 8, 100, 3, 2);
        vm.expectRevert(OracleValidation.InvalidRound.selector);
        harness.validate(price, 150, 60, 8, 1, 100_000e8);
    }

    function testRejectsStalePrice() public {
        OracleValidation.Price memory price =
            OracleValidation.Price(50_000e8, 8, 100, 3, 3);
        vm.expectRevert(OracleValidation.StaleObservation.selector);
        harness.validate(price, 200, 60, 8, 1, 100_000e8);
    }

    function testRejectsOutOfRangePrice() public {
        OracleValidation.Price memory price =
            OracleValidation.Price(1, 8, 100, 3, 3);
        vm.expectRevert(OracleValidation.PriceOutOfBounds.selector);
        harness.validate(price, 150, 60, 8, 100e8, 100_000e8);
    }
}
