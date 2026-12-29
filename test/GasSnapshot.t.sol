// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {Test} from "forge-std/Test.sol";
import {ProposalContract} from "../contracts/core/ProposalContract.sol";
import {IProposalContract} from "../contracts/interfaces/IProposalContract.sol";

contract GasSnapshotTest is Test {
    function testGasCreateVote() public {
        ProposalContract p = new ProposalContract();
        uint256 id = p.create("Gas", "benchmark", 2);
        vm.prank(address(1));
        p.vote(id, IProposalContract.VoteChoice.Pass);
    }

    function testGasTerminateAndOwnership() public {
        ProposalContract p = new ProposalContract();
        p.create("Gas", "benchmark", 100);
        p.terminateProposal(1);
        p.transferOwnership(address(2));
        vm.prank(address(2));
        p.acceptOwnership();
    }

    function testGasHundredthVoter() public {
        ProposalContract p = new ProposalContract();
        p.create("Gas", "benchmark", 101);
        for (uint256 i = 1; i <= 100; i++) {
            vm.prank(address(uint160(i)));
            p.vote(1, IProposalContract.VoteChoice.Pass);
        }
    }
}
