// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/// @title Validated market-data primitives
/// @notice Validates positive, versioned observations and normalizes them to WAD scale.
/// @dev Consumers must still apply instrument-specific bounds and oracle policies.
library MarketData {
    uint256 internal constant WAD = 1e18;

    struct Observation {
        bytes32 instrumentId;
        bytes32 quoteCurrency;
        bytes32 sourceId;
        uint256 value;
        uint8 decimals;
        uint64 eventTime;
        uint64 validUntil;
    }

    error InvalidInstrument();
    error InvalidQuoteCurrency();
    error InvalidSource();
    error InvalidValue();
    error InvalidScale();
    error InvalidTimestamp();
    error StaleObservation();
    error ScaleOverflow();

    /// @notice Validates an observation against identity and time requirements.
    /// @param observation Observation to validate.
    /// @param expectedInstrument Expected instrument identifier.
    /// @param expectedQuote Expected quote-currency identifier.
    /// @param expectedSource Expected source identifier.
    /// @param nowTimestamp Current timestamp supplied by the caller.
    function validate(
        Observation memory observation,
        bytes32 expectedInstrument,
        bytes32 expectedQuote,
        bytes32 expectedSource,
        uint256 nowTimestamp
    ) internal pure {
        if (observation.instrumentId != expectedInstrument) revert InvalidInstrument();
        if (observation.quoteCurrency != expectedQuote) revert InvalidQuoteCurrency();
        if (observation.sourceId != expectedSource) revert InvalidSource();
        if (observation.value == 0) revert InvalidValue();
        if (observation.decimals > 36) revert InvalidScale();
        if (observation.eventTime > nowTimestamp || observation.validUntil <= observation.eventTime) {
            revert InvalidTimestamp();
        }
        if (nowTimestamp >= observation.validUntil) revert StaleObservation();
    }

    /// @notice Converts a validated unsigned observation to WAD scale.
    /// @param value Raw positive value.
    /// @param decimals Raw decimal scale.
    /// @return wadValue Value represented with 18 decimals.
    function toWad(uint256 value, uint8 decimals) internal pure returns (uint256 wadValue) {
        if (value == 0) revert InvalidValue();
        if (decimals > 36) revert InvalidScale();
        if (decimals < 18) {
            uint256 factor = 10 ** (18 - decimals);
            if (value > type(uint256).max / factor) revert ScaleOverflow();
            return value * factor;
        }
        if (decimals > 18) return value / (10 ** (decimals - 18));
        return value;
    }
}
