// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {Test} from "forge-std/Test.sol";
import {ProposalContract} from "../contracts/core/ProposalContract.sol";
import {IProposalContract} from "../contracts/interfaces/IProposalContract.sol";

contract ProposalContractTest is Test {
    ProposalContract proposal;
    address voter = address(0xBEEF);

    function setUp() public {
        proposal = new ProposalContract();
    }

    function testInitialState() public {
        assertEq(proposal.owner(), address(this));
        assertEq(proposal.proposalCount(), 0);
    }

    function testCreateAndVote() public {
        uint256 id = proposal.create("Title", "Description", 2);
        assertEq(id, 1);
        vm.prank(voter);
        proposal.vote(id, IProposalContract.VoteChoice.Approve);
        assertTrue(proposal.hasVoted(id, voter));
        IProposalContract.Proposal memory p = proposal.getProposal(id);
        assertEq(p.approve, 1);
        assertEq(uint256(p.status), 1);
    }

    function testAutoEnd() public {
        proposal.create("T", "D", 1);
        vm.prank(voter);
        proposal.vote(1, IProposalContract.VoteChoice.Reject);
        assertEq(uint256(proposal.getProposal(1).status), 2);
    }

    function testStrictMajorityOverflowSafe() public {
        assertTrue(proposal.isStrictMajority(3, 1, 1));
        assertFalse(proposal.isStrictMajority(type(uint256).max, type(uint256).max, type(uint256).max));
    }

    function testTwoStepOwnership() public {
        address next = address(0x1234);
        proposal.transferOwnership(next);
        vm.prank(next);
        proposal.acceptOwnership();
        assertEq(proposal.owner(), next);
    }

    function testConcurrentProposalsAndTermination() public {
        proposal.create("One", "D", 3);
        proposal.create("Two", "D", 3);
        vm.prank(voter);
        proposal.vote(1, IProposalContract.VoteChoice.Approve);
        vm.prank(address(0xCAFE));
        proposal.vote(2, IProposalContract.VoteChoice.Reject);
        proposal.terminateProposal(1);
        assertEq(uint256(proposal.getProposal(1).status), uint256(IProposalContract.ProposalStatus.Terminated));
        assertEq(uint256(proposal.getProposal(2).status), uint256(IProposalContract.ProposalStatus.Active));
        vm.expectRevert(abi.encodeWithSelector(IProposalContract.ProposalNotActive.selector, 1));
        vm.prank(address(0xB0B));
        proposal.vote(1, IProposalContract.VoteChoice.Pass);
    }

    function testValidationAndDuplicateVote() public {
        vm.expectRevert(IProposalContract.EmptyTitle.selector);
        proposal.create("", "D", 1);
        vm.expectRevert(IProposalContract.InvalidVoteLimit.selector);
        proposal.create("T", "D", 0);
        vm.expectRevert(abi.encodeWithSelector(IProposalContract.ProposalNotFound.selector, 9));
        proposal.vote(9, IProposalContract.VoteChoice.Pass);
        proposal.create("T", "D", 2);
        proposal.vote(1, IProposalContract.VoteChoice.Approve);
        vm.expectRevert(abi.encodeWithSelector(IProposalContract.AlreadyVoted.selector, 1, address(this)));
        proposal.vote(1, IProposalContract.VoteChoice.Pass);
    }

    function testOwnershipValidation() public {
        vm.expectRevert(IProposalContract.ZeroAddress.selector);
        proposal.transferOwnership(address(0));
        proposal.transferOwnership(voter);
        vm.expectRevert(IProposalContract.Unauthorized.selector);
        vm.prank(address(0xCAFE));
        proposal.acceptOwnership();
    }
}
