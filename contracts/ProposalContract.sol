// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/**
 * @title ProposalContract
 * @notice Owner-driven proposal voting: proposals carry a short title and a longer description,
 *         participants vote approve (1), reject (2), or pass (0), and each proposal ends when its
 *         vote limit is reached or when the owner terminates it.
 * @dev A proposal's `current_state` is computed by a custom strict-majority rule implemented in
 *      `calculateCurrentState`: a proposal passes only if `approve * 2 > approve + reject + pass`,
 *      and returns false when no votes have been cast. Reject and pass votes both count against
 *      approval. Voting is guarded by the `active` and `newVoter` modifiers, and the owner can
 *      terminate an active proposal with `terminateProposal`.
 */
contract ProposalContract {
    address owner;
    uint256 private counter;

    struct Proposal {
        string title; // Short title of the proposal for quick identification
        string description; // Description of the proposal
        uint256 approve; // Number of approve votes
        uint256 reject; // Number of reject votes
        uint256 pass; // Number of pass votes
        uint256 total_vote_to_end; // When the total votes in the proposal reaches this limit, proposal ends
        bool current_state; // This shows the current state of the proposal, meaning whether if passes of fails
        bool is_active; // This shows if others can vote to our contract
    }

    mapping(uint256 => Proposal) proposal_history; // Recordings of previous proposals
    address[] private voted_addresses;

    /// @notice Emitted when a new proposal is created.
    /// @dev Emitted by `create` after the proposal is stored in `proposal_history`, so `id` is
    ///      the counter value assigned to that proposal and `creator` is `msg.sender`.
    /// @param id The id assigned to the newly created proposal.
    /// @param creator The address that created the proposal.
    /// @param title The short title stored with the proposal.
    /// @param total_vote_to_end The vote limit at which the proposal auto-deactivates.
    event ProposalCreated(uint256 indexed id, address indexed creator, string title, uint256 total_vote_to_end);

    /// @notice Emitted when a vote is counted on the current proposal.
    /// @dev Emitted by `vote` after the vote counters are updated and before the deactivation
    ///      check, so `totalVotes` already includes this vote. Invalid choices revert before this
    ///      point, so the event only ever carries a counted 0, 1 or 2 choice.
    /// @param proposalId The id of the proposal that was voted on.
    /// @param voter The address that cast the vote.
    /// @param choice The submitted choice: 1 = approve, 2 = reject, 0 = pass.
    /// @param totalVotes The sum of approve, reject and pass after this vote.
    event Voted(uint256 indexed proposalId, address indexed voter, uint8 choice, uint256 totalVotes);

    /// @notice Emitted when the owner terminates the current proposal.
    /// @dev Emitted by `terminateProposal` after `is_active` is set to false. Vote counters and
    ///      `voted_addresses` are left unchanged on this path.
    /// @param proposalId The id of the terminated proposal.
    /// @param terminatedBy The owner address that terminated the proposal.
    event ProposalTerminated(uint256 indexed proposalId, address indexed terminatedBy);

    /// @notice Emitted when ownership of the contract is transferred.
    /// @dev Emitted by `setOwner` after the `owner` state variable has been updated. The
    ///      constructor does not emit this event; the initial owner is the deploying account.
    /// @param previousOwner The address that owned the contract before the transfer.
    /// @param newOwner The address that owns the contract after the transfer.
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    constructor() {
        owner = msg.sender;
        voted_addresses.push(msg.sender);
    }

    modifier onlyOwner() {
        require(msg.sender == owner);
        _;
    }

    modifier active() {
        require(proposal_history[counter].is_active == true);
        _;
    }

    modifier newVoter(address _address) {
        require(!isVoted(_address), "Address has already voted");
        _;
    }

    /// @notice Transfers ownership of the contract to a new address.
    /// @dev Restricted to the current owner by the `onlyOwner` modifier.
    /// @param new_owner The address that becomes the new owner.
    function setOwner(address new_owner) external onlyOwner {
        address previous_owner = owner;
        owner = new_owner;
        emit OwnershipTransferred(previous_owner, new_owner);
    }

    // Creates a new proposal with a title, description, and vote limit,
    // then stores it in proposal_history under the incremented counter id.
    /// @notice Creates a new proposal with a title, a description, and a vote limit.
    /// @dev Increments the internal `counter` and stores the proposal in `proposal_history` under
    ///      the incremented counter id. The new proposal starts with zero votes,
    ///      `current_state = false`, and `is_active = true`. Restricted to the owner by the
    ///      `onlyOwner` modifier, so only the owner can open a proposal.
    /// @param _title Short title of the proposal, used for quick identification.
    /// @param _description Longer description of the proposal.
    /// @param _total_vote_to_end Total number of counted votes after which the proposal ends.
    function create(string calldata _title, string calldata _description, uint256 _total_vote_to_end)
        external
        onlyOwner
    {
        counter += 1;
        proposal_history[counter] = Proposal(_title, _description, 0, 0, 0, _total_vote_to_end, false, true);
        emit ProposalCreated(counter, msg.sender, _title, _total_vote_to_end);
    }

    /// @notice Casts a vote on the current proposal: 1 = approve, 2 = reject, 0 = pass.
    /// @dev Guarded by `active` (the current proposal must still be active) and `newVoter` (an
    ///      address may vote only once per voting round). Any `choice` outside 0/1/2 reverts
    ///      before the caller is recorded, so an invalid choice can never burn a voter's single
    ///      vote. After each counted vote the proposal's `current_state` is recomputed with
    ///      `calculateCurrentState`. When the last allowed vote is cast, the proposal is
    ///      deactivated and `voted_addresses` resets to `[owner]`.
    /// @param choice The vote choice: 1 = approve, 2 = reject, 0 = pass/abstain.
    function vote(uint8 choice) external active newVoter(msg.sender) {
        require(choice <= 2, "Invalid vote choice");

        Proposal storage proposal = proposal_history[counter];
        uint256 total_vote = proposal.approve + proposal.reject + proposal.pass;
        voted_addresses.push(msg.sender);

        if (choice == 1) {
            proposal.approve += 1;
            proposal.current_state = calculateCurrentState();
        } else if (choice == 2) {
            proposal.reject += 1;
            proposal.current_state = calculateCurrentState();
        } else if (choice == 0) {
            proposal.pass += 1;
            proposal.current_state = calculateCurrentState();
        }

        emit Voted(counter, msg.sender, choice, proposal.approve + proposal.reject + proposal.pass);

        if ((proposal.total_vote_to_end - total_vote == 1) && (choice == 1 || choice == 2 || choice == 0)) {
            proposal.is_active = false;
            voted_addresses = [owner];
        }
    }

    /// @notice Deactivates the current proposal so that no further votes can be cast.
    /// @dev Restricted to the owner by `onlyOwner` and requires the proposal to still be active
    ///      via `active`. Vote counters and `current_state` are left untouched, and
    ///      `voted_addresses` is not reset by this path.
    function terminateProposal() external onlyOwner active {
        proposal_history[counter].is_active = false;
        emit ProposalTerminated(counter, msg.sender);
    }

    // Calculates the current state of the active proposal using a custom rule:
    // a proposal passes only if approve votes form a strict majority of all cast votes.
    // Reject and pass votes both count against approval.
    function calculateCurrentState() private view returns (bool) {
        Proposal storage proposal = proposal_history[counter];

        uint256 approve = proposal.approve;
        uint256 reject = proposal.reject;
        uint256 pass = proposal.pass;

        uint256 total = approve + reject + pass;

        if (total == 0) {
            return false;
        }

        if (approve * 2 > total) {
            return true;
        } else {
            return false;
        }
    }

    /// @notice Checks whether an address has already voted in the current voting round.
    /// @dev Scans the `voted_addresses` array. The array is reset to `[owner]` when a proposal
    ///      ends by reaching its vote limit; it is not reset by `terminateProposal`.
    /// @param _address The address to look up.
    /// @return True if the address is present in `voted_addresses`, false otherwise.
    function isVoted(address _address) public view returns (bool) {
        for (uint256 i = 0; i < voted_addresses.length; i++) {
            if (voted_addresses[i] == _address) {
                return true;
            }
        }
        return false;
    }

    /// @notice Returns the proposal that is currently being voted on.
    /// @dev Reads `proposal_history` at the current `counter` key; before the first `create` call
    ///      this returns the zero-initialized struct.
    /// @return The full Proposal struct of the current proposal.
    function getCurrentProposal() external view returns (Proposal memory) {
        return proposal_history[counter];
    }

    /// @notice Returns a stored proposal by its id.
    /// @dev Reads `proposal_history` at the given id; ids start at 1 after the first `create` call.
    /// @param number The proposal id to fetch.
    /// @return The full Proposal struct stored under that id.
    function getProposal(uint256 number) external view returns (Proposal memory) {
        return proposal_history[number];
    }
}
