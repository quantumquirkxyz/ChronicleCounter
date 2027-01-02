# Chronicle execution roadmap

## Current state

PRs #9, #10, and #11 are open, clean, and based on `main`. They are not treated as integrated. The current baseline has no workflow-core implementation.

## Dependency order

```text
scope approval
  -> product requirements
  -> domain and lifecycle approval
  -> ADR set
  -> technical interfaces
  -> core contracts
  -> extensions + async protocol
  -> off-chain indexer/coordinator
  -> persistence + SDK
  -> security/reliability
  -> CI/release
```

## Next actionable work

1. Review and integrate the Phase 0-2 documentation PRs according to repository policy.
2. Create and review ADRs for workflow-core seams, extension immutability, async confirmation trust, and off-chain authority.
3. Specify the Solidity interfaces and event schemas before implementation.
4. Bootstrap issue tracking with one issue per coherent implementation unit.
5. Implement the registry and engine through focused PRs with tests.
6. Add extension and async protocol tests.
7. Build off-chain infrastructure only against canonical event and confirmation contracts.
8. Add SDK examples and release tooling after interfaces stabilize.
9. Run independent security and reliability reviews.
10. Publish only after all global Definition of Done gates pass.

## Protected work

ProposalContract, Quant modules, legacy code, gas snapshots, and established CI behavior remain protected until an approved migration exists.
