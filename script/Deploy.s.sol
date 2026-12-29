// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {ProposalContract} from "../contracts/core/ProposalContract.sol";

/// @notice Minimal subset of Foundry's cheatcode interface used by this script, so the deployment
///         script works without vendoring forge-std (or any other third-party dependency) into
///         this repository.
interface Vm {
    /// @notice Reads a string environment variable, returning `defaultValue` if it is not set.
    /// @param name The name of the environment variable.
    /// @param defaultValue The value to use when the variable is absent.
    /// @return value The environment variable, or `defaultValue`.
    function envOr(string calldata name, string calldata defaultValue) external returns (string memory value);

    /// @notice Reads a uint256 environment variable, returning `defaultValue` if it is not set.
    /// @param name The name of the environment variable.
    /// @param defaultValue The value to use when the variable is absent.
    /// @return value The environment variable, or `defaultValue`.
    function envOr(string calldata name, uint256 defaultValue) external returns (uint256 value);

    /// @notice Starts recording transactions, signing them with the supplied private key.
    /// @param privateKey The key used to sign the broadcast transactions.
    function startBroadcast(uint256 privateKey) external;

    /// @notice Stops recording transactions for broadcasting.
    function stopBroadcast() external;
}

/// @title Deploy
/// @notice Minimal Foundry deployment script that deploys `ProposalContract`.
/// @dev Run with:
///      `RPC_URL=<rpc endpoint> PRIVATE_KEY=<signing key> forge script script/Deploy.s.sol:Deploy --rpc-url $RPC_URL --broadcast`
///
///      Both `RPC_URL` and `PRIVATE_KEY` are read **by name only**; no value is stored in this
///      repository. The script reverts with an explicit message when either variable is missing
///      instead of failing later with an opaque error. Never commit secrets to this repository.
///      No block-explorer API key is required or stored here.
contract Deploy {
    /// @dev Foundry cheatcode contract address, `keccak256("hevm cheat code")`.
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    /// @notice Deploys a fresh `ProposalContract` instance from the broadcaster account.
    /// @dev Requires the `RPC_URL` and `PRIVATE_KEY` environment variables to be set; both are
    ///      validated before any transaction is created.
    /// @return proposal The address of the newly deployed contract.
    function run() external returns (ProposalContract proposal) {
        string memory rpc_url = vm.envOr("RPC_URL", "");
        require(bytes(rpc_url).length > 0, "Deploy: RPC_URL environment variable is not set");

        uint256 private_key = vm.envOr("PRIVATE_KEY", uint256(0));
        require(private_key != 0, "Deploy: PRIVATE_KEY environment variable is not set");

        vm.startBroadcast(private_key);
        proposal = new ProposalContract();
        vm.stopBroadcast();
    }
}
