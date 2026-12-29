// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {Test} from "forge-std/Test.sol";
import {ProposalContract} from "../../contracts/core/ProposalContract.sol";

contract ProposalContractFuzzTest is Test {
    ProposalContract p;

    function setUp() public {
        p = new ProposalContract();
    }

    function testFuzzMajority(uint256 a, uint256 r, uint256 pass) public {
        bool expected;
        unchecked {
            expected = pass <= type(uint256).max - r && a > r + pass;
        }
        assertEq(p.isStrictMajority(a, r, pass), expected);
    }
}
