// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/// @title Proposal voting contract interface
/// @notice Defines proposal data, lifecycle events, errors, and public API.
/// @dev Implementations must preserve the declared proposal layout and semantics.
interface IProposalContract {
    /// @notice Available vote choices.
    enum VoteChoice {
        Pass,
        Approve,
        Reject
    }
    /// @notice Proposal lifecycle states.
    enum ProposalStatus {
        None,
        Active,
        Ended,
        Terminated
    }

    /// @notice Stored proposal state.
    /// @dev A zero-initialized proposal has status ProposalStatus.None.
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

    /// @notice The vote limit is zero.
    error InvalidVoteLimit();
    /// @notice The title is empty.
    error EmptyTitle();
    /// @notice The proposal identifier does not exist.
    /// @param proposalId The missing proposal identifier.
    error ProposalNotFound(uint256 proposalId);
    /// @notice The proposal is not active.
    /// @param proposalId The inactive proposal identifier.
    error ProposalNotActive(uint256 proposalId);
    /// @notice The voter has already voted on the proposal.
    /// @param proposalId The proposal identifier.
    /// @param voter The voter address.
    error AlreadyVoted(uint256 proposalId, address voter);
    /// @notice A zero address was supplied.
    error ZeroAddress();
    /// @notice The caller is not authorized.
    error Unauthorized();

    /// @notice Emitted when a proposal is created.
    /// @param proposalId Created proposal identifier.
    /// @param creator Account that created the proposal.
    /// @param title Proposal title.
    /// @param totalVoteToEnd Vote limit.
    event ProposalCreated(uint256 indexed proposalId, address indexed creator, string title, uint256 totalVoteToEnd);
    /// @notice Emitted when a vote is counted.
    /// @param proposalId Proposal identifier.
    /// @param voter Account that voted.
    /// @param choice Vote choice.
    /// @param totalVotes Counted votes after this vote.
    event Voted(uint256 indexed proposalId, address indexed voter, VoteChoice choice, uint256 totalVotes);
    /// @notice Emitted when a proposal reaches its vote limit.
    /// @param proposalId Proposal identifier.
    /// @param passed Whether approval had a strict majority.
    /// @param approve Approval votes.
    /// @param reject Rejection votes.
    /// @param pass Pass votes.
    event ProposalEnded(uint256 indexed proposalId, bool passed, uint256 approve, uint256 reject, uint256 pass);
    /// @notice Emitted when an active proposal is terminated.
    /// @param proposalId Proposal identifier.
    /// @param terminatedBy Account that terminated it.
    /// @param passed Cached strict-majority result.
    event ProposalTerminated(uint256 indexed proposalId, address indexed terminatedBy, bool passed);
    /// @notice Emitted when two-step ownership transfer starts.
    /// @param previousOwner Current owner.
    /// @param newOwner Proposed owner.
    event OwnershipTransferStarted(address indexed previousOwner, address indexed newOwner);
    /// @notice Emitted when ownership transfer completes.
    /// @param previousOwner Previous owner.
    /// @param newOwner New owner.
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    /// @notice Creates a proposal.
    /// @param title Proposal title.
    /// @param description Proposal description.
    /// @param totalVoteToEnd Votes required to end it.
    /// @return id The new proposal identifier.
    function create(string calldata title, string calldata description, uint256 totalVoteToEnd)
        external
        returns (uint256 id);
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
    /// @dev Only the pending owner can call this function.
    function acceptOwnership() external;
    /// @notice Tests whether approval is greater than reject plus pass.
    /// @param approve Approval votes.
    /// @param reject Rejection votes.
    /// @param pass Pass votes.
    /// @return majority True for a strict majority.
    function isStrictMajority(uint256 approve, uint256 reject, uint256 pass) external pure returns (bool majority);
}
