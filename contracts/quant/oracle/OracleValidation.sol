// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/// @title Oracle observation validation
/// @notice Applies provider-neutral integrity, freshness, and range checks.
library OracleValidation {
    struct Price {
        int256 answer;
        uint8 decimals;
        uint64 observedAt;
        uint64 roundId;
        uint64 answeredInRound;
    }

    error InvalidRound();
    error NonPositiveAnswer();
    error FutureObservation();
    error StaleObservation();
    error DecimalsMismatch();
    error PriceOutOfBounds();

    function validate(
        Price memory price,
        uint64 nowTimestamp,
        uint64 maxAge,
        uint8 expectedDecimals,
        uint256 minAnswer,
        uint256 maxAnswer
    ) internal pure {
        if (price.roundId == 0 || price.answeredInRound < price.roundId) {
            revert InvalidRound();
        }
        if (price.answer <= 0) revert NonPositiveAnswer();
        if (price.decimals != expectedDecimals) revert DecimalsMismatch();
        if (price.observedAt > nowTimestamp) revert FutureObservation();
        if (nowTimestamp - price.observedAt > maxAge) revert StaleObservation();

        uint256 answer = uint256(price.answer);
        if (answer < minAnswer || (maxAnswer != 0 && answer > maxAnswer)) {
            revert PriceOutOfBounds();
        }
    }
}
