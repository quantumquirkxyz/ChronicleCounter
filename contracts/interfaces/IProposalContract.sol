// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface IProposalContract {
    enum VoteChoice {
        Pass,
        Approve,
        Reject
    }
    enum ProposalStatus {
        None,
        Active,
        Ended,
        Terminated
    }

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
    error InvalidVoteLimit();
    error EmptyTitle();
    error ProposalNotFound(uint256 proposalId);
    error ProposalNotActive(uint256 proposalId);
    error AlreadyVoted(uint256 proposalId, address voter);
    error ZeroAddress();
    error Unauthorized();
    event ProposalCreated(uint256 indexed proposalId, address indexed creator, string title, uint256 totalVoteToEnd);
    event Voted(uint256 indexed proposalId, address indexed voter, VoteChoice choice, uint256 totalVotes);
    event ProposalEnded(uint256 indexed proposalId, bool passed, uint256 approve, uint256 reject, uint256 pass);
    event ProposalTerminated(uint256 indexed proposalId, address indexed terminatedBy, bool passed);
    event OwnershipTransferStarted(address indexed previousOwner, address indexed newOwner);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    function create(string calldata, string calldata, uint256) external returns (uint256);
    function vote(uint256, VoteChoice) external;
    function terminateProposal(uint256) external;
    function hasVoted(uint256, address) external view returns (bool);
    function getProposal(uint256) external view returns (Proposal memory);
    function getCurrentProposal() external view returns (Proposal memory);
    function proposalCount() external view returns (uint256);
    function owner() external view returns (address);
    function pendingOwner() external view returns (address);
    function transferOwnership(address) external;
    function acceptOwnership() external;
    function isStrictMajority(uint256, uint256, uint256) external pure returns (bool);
}
