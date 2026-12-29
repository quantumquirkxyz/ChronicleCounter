// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {StdInvariant} from "forge-std/StdInvariant.sol";
import {Test} from "forge-std/Test.sol";
import {ProposalContract} from "../../contracts/core/ProposalContract.sol";
import {IProposalContract} from "../../contracts/interfaces/IProposalContract.sol";

contract ProposalHandler {
    ProposalContract public p;

    constructor(ProposalContract _p) {
        p = _p;
    }

    function create(uint256 limit) external {
        if (p.proposalCount() >= 5) return;
        limit = bound(limit, 1, 20);
        p.create("x", "y", limit);
    }

    function vote(uint256 id, uint8 choice) external {
        if (p.proposalCount() == 0) return;
        id = bound(id, 1, p.proposalCount());
        choice %= 3;
        try p.vote(id, IProposalContract.VoteChoice(choice)) {} catch {}
    }

    function bound(uint256 x, uint256 min, uint256 max) internal pure returns (uint256) {
        return min + (x % (max - min + 1));
    }
}

contract ProposalContractInvariant is StdInvariant, Test {
    ProposalContract p;
    ProposalHandler handler;

    function setUp() public {
        p = new ProposalContract();
        handler = new ProposalHandler(p);
        p.transferOwnership(address(handler));
        vm.prank(address(handler));
        p.acceptOwnership();
        targetContract(address(handler));
    }

    function invariantAccounting() public view {
        for (uint256 i = 1; i <= p.proposalCount(); i++) {
            IProposalContract.Proposal memory x = p.getProposal(i);
            assertLe(x.approve + x.reject + x.pass, x.totalVoteToEnd);
            if (x.approve + x.reject + x.pass == x.totalVoteToEnd) assertEq(uint256(x.status), 2);
            assertEq(x.passed, p.isStrictMajority(x.approve, x.reject, x.pass));
        }
    }
}
