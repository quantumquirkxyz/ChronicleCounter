// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {MarketData} from "../../contracts/quant/data/MarketData.sol";

contract MarketDataHarness {
    function validate(
        MarketData.Observation memory observation,
        bytes32 instrument,
        bytes32 quote,
        bytes32 source,
        uint256 nowTimestamp
    ) external pure {
        MarketData.validate(observation, instrument, quote, source, nowTimestamp);
    }

    function toWad(uint256 value, uint8 decimals) external pure returns (uint256) {
        return MarketData.toWad(value, decimals);
    }
}

contract MarketDataTest is Test {
    MarketDataHarness private harness;
    bytes32 private constant INSTRUMENT = keccak256("BTC/USD");
    bytes32 private constant QUOTE = keccak256("USD");
    bytes32 private constant SOURCE = keccak256("oracle");

    function setUp() public {
        harness = new MarketDataHarness();
    }

    function testValidateAndNormalize() public {
        MarketData.Observation memory observation =
            MarketData.Observation(INSTRUMENT, QUOTE, SOURCE, 25_000e8, 8, 100, 200);
        harness.validate(observation, INSTRUMENT, QUOTE, SOURCE, 150);
        assertEq(harness.toWad(observation.value, observation.decimals), 25_000e18);
    }

    function testRejectsStaleObservation() public {
        MarketData.Observation memory observation = MarketData.Observation(
            INSTRUMENT,
            QUOTE,
            SOURCE,
            1e8,
            8,
            100,
            200
        );
        vm.expectRevert(MarketData.StaleObservation.selector);
        harness.validate(observation, INSTRUMENT, QUOTE, SOURCE, 200);
    }

    function testRejectsIdentityMismatch() public {
        MarketData.Observation memory observation = MarketData.Observation(
            INSTRUMENT,
            QUOTE,
            SOURCE,
            1e8,
            8,
            100,
            200
        );
        vm.expectRevert(MarketData.InvalidInstrument.selector);
        harness.validate(observation, keccak256("ETH/USD"), QUOTE, SOURCE, 150);
    }

    function testScaleConversions() public {
        assertEq(harness.toWad(123, 0), 123e18);
        assertEq(harness.toWad(123e20, 20), 123e18);
        assertEq(harness.toWad(123e18, 18), 123e18);
    }

    function testFuzzScaleConversion(uint128 value, uint8 decimals) public {
        decimals %= 19;
        uint256 result = harness.toWad(value, decimals);
        assertEq(result, uint256(value) * (10 ** (18 - decimals)));
    }
}
