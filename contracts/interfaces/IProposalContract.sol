// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/**
 * @title IProposalContract
 * @notice External interface of `contracts/core/ProposalContract.sol`: the struct, events, and
 *         function signatures that integrations (front-ends, indexers, bots, other contracts)
 *         may rely on. It contains no logic.
 * @dev This file mirrors the public surface of `ProposalContract` and must be kept in sync with
 *      it manually; the contract itself does not inherit from this interface, so adding a
 *      function to the contract does not automatically add it here. Field order of `Proposal`
 *      matches the contract exactly, with `title` first, because the struct is returned by value
 *      from `getCurrentProposal` and `getProposal`.
 */
interface IProposalContract {
    /// @notice A stored proposal. Field order matches `ProposalContract.Proposal`.
    struct Proposal {
        string title; // Short title of the proposal for quick identification
        string description; // Description of the proposal
        uint256 approve; // Number of approve votes
        uint256 reject; // Number of reject votes
        uint256 pass; // Number of pass votes
        uint256 total_vote_to_end; // When the total votes in the proposal reaches this limit, proposal ends
        bool current_state; // Whether the strict-majority rule currently evaluates to true
        bool is_active; // Whether voting is still open on this proposal
    }

    /// @notice Emitted when a new proposal is created.
    /// @param id The id assigned to the newly created proposal.
    /// @param creator The address that created the proposal.
    /// @param title The short title stored with the proposal.
    /// @param total_vote_to_end The vote limit at which the proposal auto-deactivates.
    event ProposalCreated(uint256 indexed id, address indexed creator, string title, uint256 total_vote_to_end);

    /// @notice Emitted when a vote is counted on the current proposal.
    /// @param proposalId The id of the proposal that was voted on.
    /// @param voter The address that cast the vote.
    /// @param choice The submitted choice: 1 = approve, 2 = reject, 0 = pass.
    /// @param totalVotes The sum of approve, reject and pass after this vote.
    event Voted(uint256 indexed proposalId, address indexed voter, uint8 choice, uint256 totalVotes);

    /// @notice Emitted when the owner terminates the current proposal.
    /// @param proposalId The id of the terminated proposal.
    /// @param terminatedBy The owner address that terminated the proposal.
    event ProposalTerminated(uint256 indexed proposalId, address indexed terminatedBy);

    /// @notice Emitted when ownership of the contract is transferred.
    /// @param previousOwner The address that owned the contract before the transfer.
    /// @param newOwner The address that owns the contract after the transfer.
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    /// @notice Transfers ownership of the contract to a new address.
    /// @param new_owner The address that becomes the new owner.
    function setOwner(address new_owner) external;

    /// @notice Creates a new proposal with a title, a description, and a vote limit.
    /// @param _title Short title of the proposal, used for quick identification.
    /// @param _description Longer description of the proposal.
    /// @param _total_vote_to_end Total number of counted votes after which the proposal ends.
    function create(string calldata _title, string calldata _description, uint256 _total_vote_to_end) external;

    /// @notice Casts a vote on the current proposal: 1 = approve, 2 = reject, 0 = pass.
    /// @param choice The vote choice: 1 = approve, 2 = reject, 0 = pass/abstain.
    function vote(uint8 choice) external;

    /// @notice Deactivates the current proposal so that no further votes can be cast.
    function terminateProposal() external;

    /// @notice Checks whether an address has already voted in the current voting round.
    /// @param _address The address to look up.
    /// @return True if the address is present in `voted_addresses`, false otherwise.
    function isVoted(address _address) external view returns (bool);

    /// @notice Returns the proposal that is currently being voted on.
    /// @return The full Proposal struct of the current proposal.
    function getCurrentProposal() external view returns (Proposal memory);

    /// @notice Returns a stored proposal by its id.
    /// @param number The proposal id to fetch.
    /// @return The full Proposal struct stored under that id.
    function getProposal(uint256 number) external view returns (Proposal memory);
}
