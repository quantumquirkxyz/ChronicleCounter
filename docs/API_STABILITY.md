# API and compatibility policy

## Stable surface

Until an approved migration says otherwise, the following are stable:

- `contracts/interfaces/IProposalContract.sol`
- `contracts/core/ProposalContract.sol`
- Proposal events, custom errors, enums, struct fields, and public functions
- Proposal storage layout and lifecycle behavior
- Existing deployment/compiler assumptions
- Existing tests and committed gas snapshot

A change to any stable item requires a focused compatibility review and an explicit migration note.

## Experimental surface

The following are experimental and may change between versions:

- `contracts/quant/**`
- Quant-specific tests and research documentation
- New workflow specifications before their first released interface

Experimental code must not be imported by the stable proposal contract.

## Historical surface

`contracts/legacy/**` is retained for reference only. It is not part of the active deployment or compatibility promise and must not be imported by active modules.

## Change rules

- Additive documentation may land without ABI review.
- New independent modules require their own interface and tests.
- Public behavior changes require negative-path tests and updated documentation.
- ABI, storage, bytecode, or gas changes must be reported explicitly in a pull request.
- Renaming a path does not by itself justify changing runtime behavior.
- Compatibility claims must be supported by generated artifacts or deterministic checks, not by inspection alone.
