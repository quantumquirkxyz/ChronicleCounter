// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {ProposalContract} from "../contracts/core/ProposalContract.sol";

/// @notice Minimal subset of Foundry's cheatcode interface used by this suite, so event emission
///         assertions work without vendoring forge-std into the repository.
interface Vm {
    /// @notice Expects the next emitted log to match the event emitted immediately after this call.
    /// @param checkTopic1 Compare the first indexed topic.
    /// @param checkTopic2 Compare the second indexed topic.
    /// @param checkTopic3 Compare the third indexed topic.
    /// @param checkData Compare the non-indexed data payload.
    function expectEmit(bool checkTopic1, bool checkTopic2, bool checkTopic3, bool checkData) external;
}

/// @dev Helper that calls `ProposalContract` from a different address than the test contract,
///      so owner-only paths can be exercised without Foundry cheatcodes (no forge-std dependency).
contract Caller {
    function callCreate(
        ProposalContract target,
        string calldata title,
        string calldata description,
        uint256 totalVoteToEnd
    ) external {
        target.create(title, description, totalVoteToEnd);
    }

    function callTerminate(ProposalContract target) external {
        target.terminateProposal();
    }

    function callSetOwner(ProposalContract target, address newOwner) external {
        target.setOwner(newOwner);
    }
}

/// @dev Helper that acts as a distinct voter address; one instance equals one voter.
contract Voter {
    function doVote(ProposalContract target, uint8 choice) external {
        target.vote(choice);
    }
}

/// @notice Unit tests for ProposalContract (a)-(j). Fuzz tests for the custom voting rule live
///         in the `testFuzz_*` functions below.
/// @dev Plain Solidity tests: assertions use `require`, reverts are checked with `try/catch`, and
///      independent addresses are simulated with helper contracts instead of `vm.prank`, so the
///      suite does not depend on forge-std.
contract ProposalContractTest {
    /// @dev Foundry cheatcode contract address, `keccak256("hevm cheat code")`.
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    // Mirror declarations of the contract's events, used to build the expected logs for
    // `vm.expectEmit` assertions.
    event ProposalCreated(uint256 indexed id, address indexed creator, string title, uint256 total_vote_to_end);
    event Voted(uint256 indexed proposalId, address indexed voter, uint8 choice, uint256 totalVotes);
    event ProposalTerminated(uint256 indexed proposalId, address indexed terminatedBy);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    ProposalContract internal proposal;

    function setUp() public {
        proposal = new ProposalContract(); // owner = this test contract
    }

    /// (a) Access control of `create`: only the owner may call it, non-owners revert.
    function test_create_revertsForNonOwner() public {
        Caller caller = new Caller();
        bool reverted;
        try caller.callCreate(proposal, "Opened By Anyone", "Should not be stored", 3) {
            reverted = false;
        } catch {
            reverted = true;
        }
        require(reverted, "non-owner create must revert");

        // The failed attempt must not have consumed an id or stored anything.
        require(keccak256(bytes(proposal.getCurrentProposal().title)) == keccak256(bytes("")), "no proposal stored");
        require(proposal.getProposal(1).is_active == false, "id 1 never created");

        // The owner can create, and the proposal lands on id 1.
        proposal.create("Owner Created", "Stored by the owner", 3);
        ProposalContract.Proposal memory stored = proposal.getCurrentProposal();
        require(keccak256(bytes(stored.title)) == keccak256(bytes("Owner Created")), "title stored");
        require(stored.total_vote_to_end == 3, "vote limit stored");
        require(stored.is_active == true, "proposal active");
    }

    /// (b) `create` increments the counter and stores the proposal fields.
    function test_create_incrementsCounterAndStoresProposal() public {
        proposal.create("First Proposal", "First description", 7);

        ProposalContract.Proposal memory first = proposal.getCurrentProposal();
        require(keccak256(bytes(first.title)) == keccak256(bytes("First Proposal")), "title");
        require(keccak256(bytes(first.description)) == keccak256(bytes("First description")), "description");
        require(first.total_vote_to_end == 7, "total_vote_to_end");
        require(first.approve == 0 && first.reject == 0 && first.pass == 0, "vote counters start at zero");
        require(first.current_state == false, "current_state starts false");
        require(first.is_active == true, "is_active starts true");

        // The incremented counter is the storage key: id 1 resolves after the first create...
        ProposalContract.Proposal memory byId = proposal.getProposal(1);
        require(keccak256(bytes(byId.title)) == keccak256(bytes("First Proposal")), "getProposal(1)");

        // ...and a second create increments the counter to 2.
        proposal.create("Second Proposal", "Second description", 9);
        require(
            keccak256(bytes(proposal.getProposal(2).title)) == keccak256(bytes("Second Proposal")), "counter -> id 2"
        );
        require(keccak256(bytes(proposal.getProposal(1).title)) == keccak256(bytes("First Proposal")), "id 1 unchanged");
    }

    /// (c) `vote` increments the correct counter for choices 1 (approve), 2 (reject) and 0 (pass).
    function test_vote_incrementsCorrectCounterForChoices() public {
        proposal.create("Vote Counters", "Counting all three choices", 10);

        Voter approveVoter = new Voter();
        approveVoter.doVote(proposal, 1);
        require(proposal.getCurrentProposal().approve == 1, "approve counter");

        Voter rejectVoter = new Voter();
        rejectVoter.doVote(proposal, 2);
        require(proposal.getCurrentProposal().reject == 1, "reject counter");

        Voter passVoter = new Voter();
        passVoter.doVote(proposal, 0);
        require(proposal.getCurrentProposal().pass == 1, "pass counter");

        ProposalContract.Proposal memory current = proposal.getCurrentProposal();
        require(current.approve == 1 && current.reject == 1 && current.pass == 1, "all three counters");
    }

    /// (d) `vote` reverts when the current proposal is no longer active (`active` modifier).
    function test_vote_revertsWhenProposalNotActive() public {
        proposal.create("Single Vote", "Only one vote allowed", 1);

        Voter closer = new Voter();
        closer.doVote(proposal, 1); // last allowed vote -> proposal auto-closes
        require(proposal.getCurrentProposal().is_active == false, "proposal closed by vote limit");

        Voter lateVoter = new Voter();
        bool reverted;
        try lateVoter.doVote(proposal, 1) {
            reverted = false;
        } catch {
            reverted = true;
        }
        require(reverted, "vote on an inactive proposal must revert");
    }

    /// (e) `vote` reverts when the same address votes twice (`newVoter` modifier).
    function test_vote_revertsWhenSameAddressVotesTwice() public {
        proposal.create("Double Vote", "One address, one vote", 10);

        Voter voter = new Voter();
        voter.doVote(proposal, 1);

        bool reverted;
        try voter.doVote(proposal, 1) {
            reverted = false;
        } catch {
            reverted = true;
        }
        require(reverted, "second vote from the same address must revert");
    }

    /// (f) The last allowed vote deactivates the proposal and resets `voted_addresses` to `[owner]`.
    function test_vote_lastVoteDeactivatesAndResetsVotersToOwner() public {
        proposal.create("Vote Limit Two", "Closes after two votes", 2);

        Voter firstVoter = new Voter();
        firstVoter.doVote(proposal, 1);
        require(proposal.getCurrentProposal().is_active == true, "still active after first vote");
        require(proposal.isVoted(address(firstVoter)) == true, "first voter recorded while active");

        Voter lastVoter = new Voter();
        lastVoter.doVote(proposal, 2); // reaches total_vote_to_end -> auto-close

        ProposalContract.Proposal memory closed = proposal.getCurrentProposal();
        require(closed.is_active == false, "auto-closed at the vote limit");
        require(closed.reject == 1, "last vote counted before closing");

        // `voted_addresses` was reset to [owner]: previous voters are gone, the owner remains.
        require(proposal.isVoted(address(firstVoter)) == false, "first voter cleared after reset");
        require(proposal.isVoted(address(lastVoter)) == false, "last voter cleared after reset");
        require(proposal.isVoted(address(this)) == true, "owner retained in voted_addresses");

        // After the reset a previous voter can take part in the next proposal.
        proposal.create("Next Round", "Fresh proposal", 5);
        firstVoter.doVote(proposal, 0);
        require(proposal.getCurrentProposal().pass == 1, "previous voter can vote on the next proposal");
    }

    /// (g) `terminateProposal` is owner-only and active-only; it sets `is_active` to false.
    function test_terminateProposal_ownerOnlyAndActiveOnly() public {
        proposal.create("Terminable", "Owner may terminate", 10);

        Caller nonOwner = new Caller();
        bool reverted;
        try nonOwner.callTerminate(proposal) {
            reverted = false;
        } catch {
            reverted = true;
        }
        require(reverted, "non-owner terminate must revert");

        proposal.terminateProposal(); // owner + active -> succeeds
        require(proposal.getCurrentProposal().is_active == false, "is_active false after terminate");

        reverted = false;
        try proposal.terminateProposal() {
            reverted = false;
        } catch {
            reverted = true;
        }
        require(reverted, "terminating an inactive proposal must revert");
    }

    /// (h) `isVoted` returns true for addresses that voted (and the owner) and false otherwise.
    function test_isVoted_returnsTrueForVotersAndFalseOtherwise() public {
        proposal.create("Voter Registry", "Tracking voters", 10);

        address stranger = address(0x1234);
        require(proposal.isVoted(address(this)) == true, "owner recorded in the constructor");
        require(proposal.isVoted(stranger) == false, "unknown address has not voted");

        Voter voter = new Voter();
        voter.doVote(proposal, 1);
        require(proposal.isVoted(address(voter)) == true, "voter recorded after voting");
        require(proposal.isVoted(stranger) == false, "stranger still has not voted");
    }

    /// (i) `getCurrentProposal` and `getProposal(id)` return the expected struct fields.
    function test_gettersReturnExpectedStructFields() public {
        proposal.create("Title X", "Description X", 4);

        ProposalContract.Proposal memory current = proposal.getCurrentProposal();
        ProposalContract.Proposal memory stored = proposal.getProposal(1);

        require(_sameProposal(current, stored), "getCurrentProposal == getProposal(1)");
        require(keccak256(bytes(current.title)) == keccak256(bytes("Title X")), "title");
        require(keccak256(bytes(current.description)) == keccak256(bytes("Description X")), "description");
        require(current.total_vote_to_end == 4, "total_vote_to_end");
        require(current.approve == 0 && current.reject == 0 && current.pass == 0, "zero vote counters");
        require(current.current_state == false, "current_state");
        require(current.is_active == true, "is_active");
    }

    /// (j) `calculateCurrentState` observed through `vote`: true on a strict majority...
    function test_customRule_trueWhenApproveIsStrictMajority() public {
        proposal.create("Majority", "One approve vote wins", 10);

        Voter voter = new Voter();
        voter.doVote(proposal, 1); // approve = 1, total = 1 -> 1*2 > 1 -> true
        require(proposal.getCurrentProposal().current_state == true, "strict majority passes");
    }

    /// (j) ...false when pass votes dilute the outcome...
    function test_customRule_falseWhenPassCountsAgainstApproval() public {
        proposal.create("Diluted", "Pass votes count against approval", 10);

        Voter voter = new Voter();
        voter.doVote(proposal, 0); // approve = 0, pass = 1 -> 0*2 > 1 is false
        require(proposal.getCurrentProposal().current_state == false, "pass dilutes the outcome");
    }

    /// (j) ...and false when total votes == 0 (no votes cast yet, so the stored state is false;
    /// the `total == 0` branch of `calculateCurrentState` yields the same result).
    function test_customRule_falseWhenTotalVotesIsZero() public {
        proposal.create("No Votes", "Total votes is zero", 10);
        require(proposal.getCurrentProposal().current_state == false, "total == 0 -> false");
    }

    /// Access control of `setOwner`, the other owner-only entry point.
    function test_setOwner_revertsForNonOwner() public {
        Caller nonOwner = new Caller();
        bool reverted;
        try nonOwner.callSetOwner(proposal, address(0xBEEF)) {
            reverted = false;
        } catch {
            reverted = true;
        }
        require(reverted, "non-owner setOwner must revert");
    }

    function _sameProposal(ProposalContract.Proposal memory a, ProposalContract.Proposal memory b)
        internal
        pure
        returns (bool)
    {
        return keccak256(bytes(a.title)) == keccak256(bytes(b.title))
            && keccak256(bytes(a.description)) == keccak256(bytes(b.description)) && a.approve == b.approve
            && a.reject == b.reject && a.pass == b.pass && a.total_vote_to_end == b.total_vote_to_end
            && a.current_state == b.current_state && a.is_active == b.is_active;
    }

    /// (k) Fuzz test for the custom voting rule: a proposal passes if and only if
    ///     `approve * 2 > approve + reject + pass`, and returns false when no votes were cast
    ///     (approve, reject and pass all zero). Reject and pass votes both count against approval.
    ///     Seeds are bounded to 0..3 per counter so a run casts at most nine votes, keeping the
    ///     suite deterministic and fast.
    function testFuzz_customRule_matchesStrictMajorityFormula(uint256 approveSeed, uint256 rejectSeed, uint256 passSeed)
        public
    {
        uint256 approve = approveSeed % 4;
        uint256 reject = rejectSeed % 4;
        uint256 pass = passSeed % 4;

        proposal.create("Fuzzed Rule", "Fuzzed vote counts", 100);
        _castVotes(proposal, 1, approve);
        _castVotes(proposal, 2, reject);
        _castVotes(proposal, 0, pass);

        uint256 total = approve + reject + pass;
        bool expected = total > 0 && approve * 2 > total;
        require(proposal.getCurrentProposal().current_state == expected, "custom rule violated");
    }

    // ---------------------------------------------------------------------
    // Event emission tests (Task 3)
    // ---------------------------------------------------------------------

    /// `create` emits ProposalCreated with the assigned id, the caller and the stored title.
    function test_emit_ProposalCreated() public {
        vm.expectEmit(true, true, false, true);
        emit ProposalCreated(1, address(this), "Eventful Proposal", 6);
        proposal.create("Eventful Proposal", "Created with an event", 6);
    }

    /// `vote` emits Voted with the proposal id, the voter, the choice and the running total.
    function test_emit_Voted() public {
        proposal.create("Voted Event", "Emits Voted", 10);

        Voter voter = new Voter();
        vm.expectEmit(true, true, false, true);
        emit Voted(1, address(voter), 1, 1);
        voter.doVote(proposal, 1);
    }

    /// `terminateProposal` emits ProposalTerminated with the proposal id and the owner.
    function test_emit_ProposalTerminated() public {
        proposal.create("Terminated Event", "Emits ProposalTerminated", 10);

        vm.expectEmit(true, true, false, false);
        emit ProposalTerminated(1, address(this));
        proposal.terminateProposal();
    }

    /// `setOwner` emits OwnershipTransferred with the previous and the new owner.
    function test_emit_OwnershipTransferred() public {
        vm.expectEmit(true, true, false, false);
        emit OwnershipTransferred(address(this), address(0xBEEF));
        proposal.setOwner(address(0xBEEF));
    }

    /// Consolidated access-control check: no owner-only entry point is reachable by a non-owner.
    /// (`create`, `setOwner` and `terminateProposal` are also asserted individually elsewhere.)
    function test_nonOwner_cannotCallAnyOwnerOnlyFunction() public {
        Caller nonOwner = new Caller();

        bool createReverted;
        try nonOwner.callCreate(proposal, "Intruder", "Should fail", 3) {
            createReverted = false;
        } catch {
            createReverted = true;
        }
        require(createReverted, "non-owner create must revert");

        bool setOwnerReverted;
        try nonOwner.callSetOwner(proposal, address(0xBEEF)) {
            setOwnerReverted = false;
        } catch {
            setOwnerReverted = true;
        }
        require(setOwnerReverted, "non-owner setOwner must revert");

        proposal.create("Owner Only Path", "Needed to reach terminate", 10);
        bool terminateReverted;
        try nonOwner.callTerminate(proposal) {
            terminateReverted = false;
        } catch {
            terminateReverted = true;
        }
        require(terminateReverted, "non-owner terminateProposal must revert");
    }

    // ---------------------------------------------------------------------
    // Voting edge cases (Task 3)
    // ---------------------------------------------------------------------

    /// An invalid choice reverts before anything is recorded, so it can never burn a voter's
    /// single allowed vote, and the same address can still vote validly afterwards.
    function test_vote_revertsOnInvalidChoice() public {
        proposal.create("Invalid Choice", "Choice must be 0, 1 or 2", 10);

        Voter voter = new Voter();
        bool reverted;
        try voter.doVote(proposal, 3) {
            reverted = false;
        } catch {
            reverted = true;
        }
        require(reverted, "invalid choice must revert");

        ProposalContract.Proposal memory current = proposal.getCurrentProposal();
        require(current.approve == 0 && current.reject == 0 && current.pass == 0, "no counter incremented");
        require(current.current_state == false, "current_state unchanged");
        require(current.is_active == true, "proposal still active");
        require(proposal.isVoted(address(voter)) == false, "voter not recorded by a reverted vote");

        voter.doVote(proposal, 1);
        require(proposal.getCurrentProposal().approve == 1, "valid vote counted after the revert");
    }

    /// With `total_vote_to_end == 1` the very first vote deactivates the proposal and resets
    /// `voted_addresses` to `[owner]`.
    function test_vote_singleVoteLimitDeactivatesAndResetsImmediately() public {
        proposal.create("Single Allowed", "Closes after exactly one vote", 1);

        Voter voter = new Voter();
        voter.doVote(proposal, 2);

        ProposalContract.Proposal memory closed = proposal.getCurrentProposal();
        require(closed.is_active == false, "deactivated by the first vote");
        require(closed.reject == 1, "the first vote was counted");
        require(closed.current_state == false, "one reject vote does not pass");
        require(proposal.isVoted(address(voter)) == false, "voted_addresses reset to [owner]");
        require(proposal.isVoted(address(this)) == true, "owner retained in voted_addresses");
    }

    /// `vote` after `terminateProposal` reverts through the `active` modifier.
    function test_vote_revertsAfterTerminateProposal() public {
        proposal.create("Terminated Early", "Owner closes it", 10);
        proposal.terminateProposal();

        Voter voter = new Voter();
        bool reverted;
        try voter.doVote(proposal, 1) {
            reverted = false;
        } catch {
            reverted = true;
        }
        require(reverted, "vote after terminateProposal must revert");
        require(proposal.getCurrentProposal().approve == 0, "no vote counted");
    }

    /// Reading an id that was never created returns the zero-initialized struct (it does not
    /// revert): `proposal_history` is an unbounded mapping, so missing ids read as zero.
    function test_getProposal_nonExistentIdReturnsZeroedStruct() public {
        proposal.create("Only One", "The only proposal", 5);

        ProposalContract.Proposal memory missing = proposal.getProposal(42);
        require(bytes(missing.title).length == 0, "zeroed title");
        require(bytes(missing.description).length == 0, "zeroed description");
        require(missing.approve == 0 && missing.reject == 0 && missing.pass == 0, "zeroed vote counters");
        require(missing.total_vote_to_end == 0, "zeroed vote limit");
        require(missing.current_state == false && missing.is_active == false, "zeroed flags");

        // Existing ids are untouched by the read of a missing id.
        require(keccak256(bytes(proposal.getProposal(1).title)) == keccak256(bytes("Only One")), "id 1 intact");
    }

    /// Second fuzz test: the proposal must NEVER be marked passed while
    /// `approve * 2 <= approve + reject + pass` (the strict-majority requirement).
    function testFuzz_customRule_neverPassesWithoutStrictMajority(
        uint256 approveSeed,
        uint256 rejectSeed,
        uint256 passSeed
    ) public {
        uint256 approve = approveSeed % 4;
        uint256 reject = rejectSeed % 4;
        uint256 pass = passSeed % 4;

        proposal.create("Fuzzed Not Passed", "Never passes without a strict majority", 100);
        _castVotes(proposal, 1, approve);
        _castVotes(proposal, 2, reject);
        _castVotes(proposal, 0, pass);

        uint256 total = approve + reject + pass;
        if (approve * 2 <= total) {
            require(proposal.getCurrentProposal().current_state == false, "marked passed without a strict majority");
        }
    }

    /// Sequence invariant: across an arbitrary fuzzed sequence of votes, checked after EVERY
    /// single vote, the proposal may only ever be marked passed while
    /// `approve * 2 > approve + reject + pass` holds.
    ///
    /// The sequence is derived from one fuzz seed (length 1..6, choice = hash(seed, i) % 3), the
    /// vote limit equals the sequence length so the final vote exercises the auto-deactivation
    /// path, and every vote comes from a freshly deployed `Voter` because `newVoter` allows one
    /// vote per address per round.
    function testFuzz_invariant_neverPassedWithoutStrictMajorityAcrossVoteSequence(uint256 seed) public {
        uint256 length = (seed % 6) + 1;
        proposal.create("Sequence Invariant", "Re-checked after every counted vote", length);

        for (uint256 i = 0; i < length; i++) {
            uint8 choice = uint8(uint256(keccak256(abi.encode(seed, i))) % 3);
            Voter voter = new Voter();
            voter.doVote(proposal, choice);

            ProposalContract.Proposal memory current = proposal.getCurrentProposal();
            uint256 total = current.approve + current.reject + current.pass;

            // Every vote of the sequence is counted exactly once.
            require(total == i + 1, "vote not counted");
            // The cached state always equals the strict-majority rule...
            require(current.current_state == (current.approve * 2 > total), "state diverged from rule");
            // ...so a passed proposal can never coexist with `approve * 2 <= total`.
            require(!current.current_state || current.approve * 2 > total, "passed without strict majority");
            // The proposal closes exactly when the vote limit is reached, not before.
            require(current.is_active == (i + 1 < length), "unexpected activation state");
        }
    }

    function _castVotes(ProposalContract target, uint8 choice, uint256 times) internal {
        for (uint256 i = 0; i < times; i++) {
            Voter voter = new Voter();
            voter.doVote(target, choice);
        }
    }
}
