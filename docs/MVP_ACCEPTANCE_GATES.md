# Chronicle MVP Acceptance Gates

A release candidate must satisfy every gate below:

1. Existing ProposalContract tests and gas snapshots remain green.
2. Chronicle contracts compile with the pinned Solidity and Foundry versions.
3. Definitions are append-only and instances select explicit definition versions.
4. Extension registrations are administrator-controlled and code-hash verified.
5. A workflow instance cannot be mutated by an unauthorized caller.
6. Action replay is rejected per instance and failed actions are not consumed.
7. State graph edges are explicit and version-scoped.
8. Active modules do not import contracts/legacy.
9. Unit, fuzz, invariant, static-analysis, ABI, storage, and gas checks produce traceable artifacts.
10. No extension execution is enabled until call isolation, failure semantics, reentrancy, and verification policy are implemented and independently reviewed.

The draft PR must not be marked ready or merged while any gate is unknown or failing.
