// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {IProposalContract} from "../interfaces/IProposalContract.sol";

contract ProposalContract is IProposalContract {
    address public override owner;
    address public override pendingOwner;
    uint256 public override proposalCount;
    mapping(uint256 => Proposal) private _proposals;
    mapping(uint256 => mapping(address => bool)) private _hasVoted;
    modifier onlyOwner() {
        if (msg.sender != owner) revert Unauthorized();
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function transferOwnership(address newOwner) external override onlyOwner {
        if (newOwner == address(0)) revert ZeroAddress();
        pendingOwner = newOwner;
        emit OwnershipTransferStarted(owner, newOwner);
    }

    function acceptOwnership() external override {
        if (msg.sender != pendingOwner) revert Unauthorized();
        address previous = owner;
        owner = msg.sender;
        pendingOwner = address(0);
        emit OwnershipTransferred(previous, msg.sender);
    }

    function create(string calldata title, string calldata description, uint256 totalVoteToEnd)
        external
        override
        onlyOwner
        returns (uint256 id)
    {
        if (bytes(title).length == 0) revert EmptyTitle();
        if (totalVoteToEnd == 0) revert InvalidVoteLimit();
        id = ++proposalCount;
        _proposals[id] = Proposal(title, description, 0, 0, 0, totalVoteToEnd, ProposalStatus.Active, false);
        emit ProposalCreated(id, msg.sender, title, totalVoteToEnd);
    }

    function vote(uint256 id, VoteChoice choice) public override {
        Proposal storage p = _proposals[id];
        if (p.status == ProposalStatus.None) revert ProposalNotFound(id);
        if (p.status != ProposalStatus.Active) revert ProposalNotActive(id);
        if (_hasVoted[id][msg.sender]) revert AlreadyVoted(id, msg.sender);
        _hasVoted[id][msg.sender] = true;
        if (choice == VoteChoice.Approve) p.approve++;
        else if (choice == VoteChoice.Reject) p.reject++;
        else p.pass++;
        p.passed = isStrictMajority(p.approve, p.reject, p.pass);
        uint256 total = p.approve + p.reject + p.pass;
        emit Voted(id, msg.sender, choice, total);
        if (total == p.totalVoteToEnd) {
            p.status = ProposalStatus.Ended;
            emit ProposalEnded(id, p.passed, p.approve, p.reject, p.pass);
        }
    }

    function terminateProposal(uint256 id) external override onlyOwner {
        Proposal storage p = _proposals[id];
        if (p.status == ProposalStatus.None) revert ProposalNotFound(id);
        if (p.status != ProposalStatus.Active) revert ProposalNotActive(id);
        p.status = ProposalStatus.Terminated;
        emit ProposalTerminated(id, msg.sender, p.passed);
    }

    function hasVoted(uint256 id, address voter) public view override returns (bool) {
        return _hasVoted[id][voter];
    }

    function getProposal(uint256 id) external view override returns (Proposal memory) {
        return _proposals[id];
    }

    function getCurrentProposal() external view override returns (Proposal memory) {
        return _proposals[proposalCount];
    }

    function isStrictMajority(uint256 approve, uint256 reject, uint256 pass) public pure override returns (bool) {
        uint256 against = reject;
        unchecked {
            if (pass > type(uint256).max - against) return false;
            against += pass;
        }
        return approve > against;
    }
}
