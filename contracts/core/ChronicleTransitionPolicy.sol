// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {IChronicleTransitionPolicy} from "../interfaces/IChronicleTransitionPolicy.sol";

contract ChronicleTransitionPolicy is IChronicleTransitionPolicy {
    error Unauthorized();
    error InvalidRule();
    error DefinitionAlreadyRegistered();

    struct Rule { bool allowed; bool terminal; }
    mapping(bytes32 => mapping(uint64 => address)) private _owners;
    mapping(bytes32 => mapping(uint64 => mapping(bytes32 => mapping(bytes32 => Rule)))) private _rules;
    mapping(bytes32 => mapping(uint64 => mapping(bytes32 => bool))) private _terminal;

    event TransitionDefined(bytes32 indexed definitionId, uint64 indexed version, bytes32 fromState, bytes32 toState, bool terminal);

    function registerDefinition(bytes32 definitionId, uint64 version, address owner) external {
        if (definitionId == bytes32(0) || version == 0 || owner == address(0)) revert InvalidRule();
        if (_owners[definitionId][version] != address(0)) revert DefinitionAlreadyRegistered();
        _owners[definitionId][version] = owner;
    }

    function defineTransition(bytes32 definitionId, uint64 version, bytes32 fromState, bytes32 toState, bool terminal) external {
        if (_owners[definitionId][version] != msg.sender) revert Unauthorized();
        if (fromState == bytes32(0) || toState == bytes32(0) || fromState == toState) revert InvalidRule();
        if (_terminal[definitionId][version][fromState]) revert InvalidRule();
        _rules[definitionId][version][fromState][toState] = Rule(true, terminal);
        if (terminal) _terminal[definitionId][version][toState] = true;
        emit TransitionDefined(definitionId, version, fromState, toState, terminal);
    }

    function isAllowed(bytes32 definitionId, uint64 version, bytes32 fromState, bytes32 toState) external view returns (bool) {
        return _rules[definitionId][version][fromState][toState].allowed && !_terminal[definitionId][version][fromState];
    }

    function isTerminal(bytes32 definitionId, uint64 version, bytes32 state) external view returns (bool) {
        return _terminal[definitionId][version][state];
    }
}
