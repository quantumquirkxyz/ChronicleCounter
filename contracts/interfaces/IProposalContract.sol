// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/// @title Proposal voting contract interface
/// @notice Defines proposal data, lifecycle events, errors, and public API.
interface IProposalContract {
    /// @notice Available vote choices.
    enum VoteChoice {\n        Pass,\n        Approve,\n        Reject\n    }
    /// @notice Proposal lifecycle states.
    enum ProposalStatus {\n        None,\n        Active,\n        Ended,\n        Terminated\n    }

    /// @notice Stored proposal state.
    struct Proposal {
        string title;
        string description;
        uint256 approve;
        uint256 reject;
        uint256 pass;
        uint256 totalVoteToEnd;
        ProposalStatus status;
        bool passed;
    }

    /// @dev The vote limit is zero.
    error InvalidVoteLimit();
    /// @dev The title is empty.
    error EmptyTitle();
    /// @param proposalId The missing proposal identifier.
    error ProposalNotFound(uint256 proposalId);
    /// @param proposalId The inactive proposal identifier.
    error ProposalNotActive(uint256 proposalId);
    /// @param proposalId The proposal identifier.
    /// @param voter The voter address.
    error AlreadyVoted(uint256 proposalId, address voter);
    /// @dev A zero address was supplied.
    error ZeroAddress();
    /// @dev The caller is not authorized.
    error Unauthorized();

    /// @notice Emitted when a proposal is created.
    event ProposalCreated(uint256 indexed proposalId, address indexed creator, string title, uint256 totalVoteToEnd);
    /// @notice Emitted when a vote is counted.
    event Voted(uint256 indexed proposalId, address indexed voter, VoteChoice choice, uint256 totalVotes);
    /// @notice Emitted when a proposal reaches its vote limit.
    event ProposalEnded(uint256 indexed proposalId, bool passed, uint256 approve, uint256 reject, uint256 pass);
    /// @notice Emitted when an active proposal is terminated.
    event ProposalTerminated(uint256 indexed proposalId, address indexed terminatedBy, bool passed);
    /// @notice Emitted when two-step ownership transfer starts.
    event OwnershipTransferStarted(address indexed previousOwner, address indexed newOwner);
    /// @notice Emitted when ownership transfer completes.
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    /// @notice Creates a proposal.
    /// @param title Proposal title.
    /// @param description Proposal description.
    /// @param totalVoteToEnd Votes required to end it.
    /// @return id The new proposal identifier.
    function create(string calldata title, string calldata description, uint256 totalVoteToEnd)\n        external\n        returns (uint256 id);
    /// @notice Casts one vote on a proposal.
    /// @param id Proposal identifier.
    /// @param choice Vote choice.
    function vote(uint256 id, VoteChoice choice) external;
    /// @notice Terminates an active proposal.
    /// @param id Proposal identifier.
    function terminateProposal(uint256 id) external;
    /// @notice Returns whether a voter has voted on a proposal.
    /// @param id Proposal identifier.
    /// @param voter Voter address.
    /// @return voted True when the voter has voted.
    function hasVoted(uint256 id, address voter) external view returns (bool voted);
    /// @notice Returns a proposal, or an empty struct with status None when not found.
    /// @param id Proposal identifier.
    /// @return proposal Stored proposal data.
    function getProposal(uint256 id) external view returns (Proposal memory proposal);
    /// @notice Returns the latest proposal, or an empty struct with status None when proposalCount is zero.
    /// @return proposal Current proposal data.
    function getCurrentProposal() external view returns (Proposal memory proposal);
    /// @notice Returns the number of proposals created.
    /// @return count Proposal count.
    function proposalCount() external view returns (uint256 count);
    /// @notice Returns the current owner.
    /// @return currentOwner Owner address.
    function owner() external view returns (address currentOwner);
    /// @notice Returns the pending owner.
    /// @return nextOwner Pending owner address.
    function pendingOwner() external view returns (address nextOwner);
    /// @notice Starts a two-step ownership transfer.
    /// @param newOwner Proposed owner.
    function transferOwnership(address newOwner) external;
    /// @notice Accepts a pending ownership transfer.
    function acceptOwnership() external;
    /// @notice Tests whether approval is greater than reject plus pass.
    /// @param approve Approval votes.
    /// @param reject Rejection votes.
    /// @param pass Pass votes.
    /// @return majority True for a strict majority.
    function isStrictMajority(uint256 approve, uint256 reject, uint256 pass) external pure returns (bool majority);
}
