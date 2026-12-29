// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {IProposalContract} from "../interfaces/IProposalContract.sol";

/// @title Proposal voting contract
/// @notice Owner-created proposals with one address, one vote, and strict-majority results.
/// @dev Proposal data is stored by monotonically increasing identifier.
contract ProposalContract is IProposalContract {
    address public override owner;
    address public override pendingOwner;
    uint256 public override proposalCount;
    mapping(uint256 => Proposal) private _proposals;
    mapping(uint256 => mapping(address => bool)) private _hasVoted;

    /// @dev Restricts a call to the current owner.
    modifier onlyOwner() {
        if (msg.sender != owner) revert Unauthorized();
        _;
    }

    /// @notice Sets the deployer as owner.
    constructor() {
        owner = msg.sender;
    }

    /// @notice Starts a two-step ownership transfer.
    /// @param newOwner Proposed owner.
    function transferOwnership(address newOwner) external override onlyOwner {
        if (newOwner == address(0)) revert ZeroAddress();
        pendingOwner = newOwner;
        emit OwnershipTransferStarted(owner, newOwner);
    }

    /// @notice Accepts ownership as the pending owner.
    function acceptOwnership() external override {
        if (msg.sender != pendingOwner) revert Unauthorized();
        address previous = owner;
        owner = msg.sender;
        pendingOwner = address(0);
        emit OwnershipTransferred(previous, msg.sender);
    }

    /// @notice Creates an active proposal.
    /// @param title Proposal title.
    /// @param description Proposal description.
    /// @param totalVoteToEnd Votes required to end the proposal.
    /// @return id The new proposal identifier.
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

    /// @notice Casts one vote on an active proposal.
    /// @param id Proposal identifier.
    /// @param choice Vote choice.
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

    /// @notice Terminates an active proposal.
    /// @param id Proposal identifier.
    function terminateProposal(uint256 id) external override onlyOwner {
        Proposal storage p = _proposals[id];
        if (p.status == ProposalStatus.None) revert ProposalNotFound(id);
        if (p.status != ProposalStatus.Active) revert ProposalNotActive(id);
        p.status = ProposalStatus.Terminated;
        emit ProposalTerminated(id, msg.sender, p.passed);
    }

    /// @notice Returns whether a voter has voted on a proposal.
    /// @param id Proposal identifier.
    /// @param voter Voter address.
    /// @return voted True when the voter has voted.
    function hasVoted(uint256 id, address voter) public view override returns (bool voted) {
        return _hasVoted[id][voter];
    }

    /// @notice Returns a proposal, or an empty struct with ProposalStatus.None when not found.
    /// @param id Proposal identifier.
    /// @return proposal Stored proposal data.
    function getProposal(uint256 id) external view override returns (Proposal memory proposal) {
        return _proposals[id];
    }

    /// @notice Returns the latest proposal, or an empty struct with ProposalStatus.None when proposalCount is zero.
    /// @return proposal Current proposal data.
    function getCurrentProposal() external view override returns (Proposal memory proposal) {
        return _proposals[proposalCount];
    }

    /// @notice Returns whether approval is greater than reject plus pass.
    /// @param approve Approval votes.
    /// @param reject Rejection votes.
    /// @param pass Pass votes.
    /// @return majority True for a strict majority.
    function isStrictMajority(uint256 approve, uint256 reject, uint256 pass)\n        public\n        pure\n        override\n        returns (bool majority)\n    {
        uint256 against = reject;
        unchecked {
            if (pass > type(uint256).max - against) return false;
            against += pass;
        }
        return approve > against;
    }
}
