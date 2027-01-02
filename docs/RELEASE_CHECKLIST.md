# Chronicle Release Checklist

- [ ] ProposalContract ABI and storage layout remain unchanged.
- [ ] Chronicle contracts compile with pinned Foundry and Solidity versions.
- [ ] Unit, fuzz, invariant, differential, and regression tests pass.
- [ ] Gas snapshot is reviewed for legacy and Chronicle surfaces.
- [ ] Slither and dependency scans pass without blocking findings.
- [ ] Provenance manifest identifies source, compiler, toolchain, dependencies, and artifact hashes.
- [ ] SBOM and checksums are attached to the release.
- [ ] Security review covers extension code hash, bounded calls, reentrancy, callbacks, and terminal states.
- [ ] Deployment metadata identifies chain ID, addresses, and verification links.
- [ ] Manual release approval is recorded.

No release may claim production readiness without an independent security review.
