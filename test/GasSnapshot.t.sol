// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {ProposalContract} from "../contracts/core/ProposalContract.sol";

/// @dev Distinct address used as the voting account in the gas snapshot tests: the owner is
///      already recorded in `voted_addresses` by the constructor, so the owner cannot vote.
contract GasVoter {
    function doVote(ProposalContract target, uint8 choice) external {
        target.vote(choice);
    }
}

/// @notice Gas snapshots for the state-changing functions that need no prior proposal state.
/// @dev `forge snapshot` records one number per test function, so each test performs exactly one
///      state-changing call and nothing else. `setUp` gas is not part of the recorded value.
contract GasSnapshotTest {
    ProposalContract internal proposal;

    function setUp() public {
        proposal = new ProposalContract();
    }

    /// @notice Gas cost of opening the first proposal (`create`).
    function test_gas_create() public {
        proposal.create("Gas Snapshot", "Measured create call", 10);
    }

    /// @notice Gas cost of transferring ownership (`setOwner`).
    function test_gas_setOwner() public {
        proposal.setOwner(address(0xB0B));
    }
}

/// @notice Gas snapshots for the functions that require an already-open proposal. The
///         prerequisite `create` runs in `setUp`, which is excluded from the snapshot, so the
///         recorded value belongs to the function under measurement alone.
contract GasSnapshotProposalTest {
    ProposalContract internal proposal;
    GasVoter internal voter;

    function setUp() public {
        proposal = new ProposalContract();
        proposal.create("Gas Snapshot", "Open proposal for vote and terminate", 10);
        voter = new GasVoter();
    }

    /// @notice Gas cost of counting one approve vote from a fresh address (`vote`).
    function test_gas_vote() public {
        voter.doVote(proposal, 1);
    }

    /// @notice Gas cost of closing the active proposal as the owner (`terminateProposal`).
    function test_gas_terminateProposal() public {
        proposal.terminateProposal();
    }
}
