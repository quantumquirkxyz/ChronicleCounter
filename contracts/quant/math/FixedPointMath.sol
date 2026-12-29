// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/// @title Fixed-point arithmetic for quantitative primitives
/// @notice Provides deterministic WAD-scaled multiplication and division.
/// @dev WAD values use 18 decimal places. Callers must document units and rounding.
library FixedPointMath {
    uint256 internal constant WAD = 1e18;

    error DivisionByZero();
    error MulOverflow();

    /// @notice Multiplies two WAD-scaled unsigned values and rounds down.
    /// @param x First WAD-scaled value.
    /// @param y Second WAD-scaled value.
    /// @return result The WAD-scaled product rounded down.
    function mulWadDown(uint256 x, uint256 y) internal pure returns (uint256 result) {
        if (x != 0 && y > type(uint256).max / x) revert MulOverflow();
        result = (x * y) / WAD;
    }

    /// @notice Multiplies two WAD-scaled unsigned values and rounds up.
    /// @param x First WAD-scaled value.
    /// @param y Second WAD-scaled value.
    /// @return result The WAD-scaled product rounded up.
    function mulWadUp(uint256 x, uint256 y) internal pure returns (uint256 result) {
        if (x != 0 && y > type(uint256).max / x) revert MulOverflow();
        uint256 product = x * y;
        result = product / WAD;
        if (product % WAD != 0) result++;
    }

    /// @notice Divides two WAD-scaled unsigned values and rounds down.
    /// @param x First WAD-scaled value.
    /// @param y Second WAD-scaled value.
    /// @return result The WAD-scaled quotient rounded down.
    function divWadDown(uint256 x, uint256 y) internal pure returns (uint256 result) {
        if (y == 0) revert DivisionByZero();
        if (x > type(uint256).max / WAD) revert MulOverflow();
        result = (x * WAD) / y;
    }

    /// @notice Divides two WAD-scaled unsigned values and rounds up.
    /// @param x First WAD-scaled value.
    /// @param y Second WAD-scaled value.
    /// @return result The WAD-scaled quotient rounded up.
    function divWadUp(uint256 x, uint256 y) internal pure returns (uint256 result) {
        if (y == 0) revert DivisionByZero();
        if (x > type(uint256).max / WAD) revert MulOverflow();
        uint256 numerator = x * WAD;
        result = numerator / y;
        if (numerator % y != 0) result++;
    }

    /// @notice Returns the absolute difference between two unsigned values.
    /// @param x First value.
    /// @param y Second value.
    /// @return difference Absolute difference.
    function absDiff(uint256 x, uint256 y) internal pure returns (uint256 difference) {
        difference = x >= y ? x - y : y - x;
    }
}
