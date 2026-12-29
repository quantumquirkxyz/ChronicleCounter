// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/// @title Deterministic quant risk primitives
/// @notice Computes WAD-scaled PnL and exposure without custody or execution logic.
library RiskMath {
    uint256 internal constant WAD = 1e18;

    error InvalidPrice();
    error InvalidScale();
    error LimitExceeded();

    function pnlWad(
        int256 quantityWad,
        uint256 entryPriceWad,
        uint256 exitPriceWad
    ) internal pure returns (int256) {
        if (entryPriceWad == 0) revert InvalidPrice();
        int256 priceDelta = int256(exitPriceWad) - int256(entryPriceWad);
        return (quantityWad * priceDelta) / int256(WAD);
    }

    function notionalWad(
        uint256 quantityWad,
        uint256 priceWad
    ) internal pure returns (uint256) {
        return (quantityWad * priceWad) / WAD;
    }

    function enforceLimit(uint256 value, uint256 limit) internal pure {
        if (limit == 0 || value > limit) revert LimitExceeded();
    }
}
