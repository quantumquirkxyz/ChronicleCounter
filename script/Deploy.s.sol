// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {Script, console2} from "forge-std/Script.sol";
import {ProposalContract} from "../contracts/core/ProposalContract.sol";

contract Deploy is Script {
    function run() external returns (ProposalContract proposal) {
        uint256 key = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(key);
        proposal = new ProposalContract();
        vm.stopBroadcast();
        console2.log("ProposalContract", address(proposal));
    }
}
