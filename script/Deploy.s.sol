// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {ProposalContract} from "../contracts/ProposalContract.sol";

/// @notice Minimal subset of Foundry's cheatcode interface, so the deployment script works without
///         vendoring forge-std (or any other third-party dependency) into this repository.
interface Vm {
    /// @notice Starts recording transactions for broadcasting by `forge script`.
    function startBroadcast() external;

    /// @notice Stops recording transactions for broadcasting by `forge script`.
    function stopBroadcast() external;
}

/// @title Deploy
/// @notice Minimal Foundry deployment script that deploys `ProposalContract`.
/// @dev Run with:
///      `forge script script/Deploy.s.sol:Deploy --rpc-url $RPC_URL --broadcast`
///      Supply the RPC endpoint and the signing credential (for example `$PRIVATE_KEY` or a
///      Foundry keystore) through environment variables only. Never commit secrets to this
///      repository. No RPC URL, private key, or block-explorer API key is stored here.
contract Deploy {
    /// @dev Foundry cheatcode contract address, `keccak256("hevm cheat code")`.
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    /// @notice Deploys a fresh `ProposalContract` instance from the broadcaster account.
    /// @return proposal The address of the newly deployed contract.
    function run() external returns (ProposalContract proposal) {
        vm.startBroadcast();
        proposal = new ProposalContract();
        vm.stopBroadcast();
    }
}
