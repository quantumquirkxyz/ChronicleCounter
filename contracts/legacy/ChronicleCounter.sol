// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract ChronicleCounter {
    address public owner;

    struct Counter {
        uint number;
        string description;
    }

    Counter public counter;

    modifier onlyOwner() {
        require(msg.sender == owner, "Only the owner can call this function");
        _;
    }

    constructor(uint initial_value, string memory description) {
        owner = msg.sender;
        counter = Counter(initial_value, description);
    }

    function increment_counter() public onlyOwner {
        counter.number += 1;
    }

    function decrement_counter() public onlyOwner {
        counter.number -= 1;
    }

    function get_counter_value() public view returns (uint) {
        return counter.number;
    }

    // Query function (view) that returns the description of the counter.
    // It does not modify state, so it does not consume gas when called externally.
    function get_description() external view returns(string memory) {
        return counter.description;
    }
}
