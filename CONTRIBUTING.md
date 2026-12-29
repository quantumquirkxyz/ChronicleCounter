# Contributing to ChronicleCounter

Thank you for your interest in improving this project. This document explains how to set up a
development environment, the standards we hold contributions to, and how to get your work reviewed
and merged.

## Development setup

The project uses [Foundry](https://getfoundry.sh) for building, testing, formatting and static
analysis.

1. Install Foundry:

   ```bash
   curl -L https://foundry.paradigm.xyz | bash
   foundryup
   ```

2. Clone the repository and enter it:

   ```bash
   git clone https://github.com/quantumquirkxyz/ChronicleCounter.git
   cd ChronicleCounter
   ```

3. Build and test:

   ```bash
   forge build
   forge test -vv
   ```

No third-party Solidity runtime dependencies are required. The `lib/forge-std` submodule is used only by development, tests, and scripts.

## Formatting

All Solidity sources must satisfy `forge fmt` with the settings in `foundry.toml`
(`line_length = 120`, `tab_width = 4`).

```bash
forge fmt          # rewrite files in place
forge fmt --check  # verify without writing (this is what CI runs)
```

Run `forge fmt --check` before pushing; CI fails the build if it does not pass.

## Tests

```bash
forge test -vv              # full suite
forge coverage --report summary   # coverage summary (informational)
make test                   # same as forge test -vv, via the Makefile
```

**Every change to contract behavior must come with tests.** Add or extend cases in
`test/ProposalContract.t.sol` covering the new logic, including at least one negative (revert)
case where a failure path exists. Keep the suite deterministic and fast — bound fuzz inputs so a
run stays in the low hundreds of milliseconds.

## Static analysis

Slither runs in CI on every push and pull request and fails only on high-severity findings.
Run it locally if you have Slither installed:

```bash
slither . --solc-version 0.8.18
```

Please do not open a pull request that introduces new high or critical findings.

## Commit messages

- Written in **English**, in the **imperative mood** (imperative: "add", "fix", "document").
- **One concern per commit.** Do not bundle unrelated changes.
- Be small and meaningful. Avoid messages such as `update`, `fix`, `wip`, or `final`.

Good examples:

```
feat: add events for proposal lifecycle and ownership changes
test: add edge case tests for voting and proposal deactivation
docs: add security policy
```

## Opening a pull request

1. Branch from `main` using a descriptive name (`feat/...`, `fix/...`, `docs/...`, `chore/...`).
2. Make your changes with tests and documentation.
3. Run `forge fmt --check`, `forge build` and `forge test -vv` locally.
4. Open a pull request against `main` with:
   - what the change does and why,
   - how it was verified (commands run and their results),
   - any behavior changes called out explicitly.
5. Keep the pull request focused on a single concern.

## Reporting bugs and security issues

- **Bugs:** open a GitHub issue with reproduction steps and the expected versus actual behavior.
- **Security vulnerabilities:** do **not** open a public issue. Follow [SECURITY.md](SECURITY.md)
  and report privately through GitHub Security Advisories.

## Code of conduct

Participation in this community is governed by the
[Code of Conduct](CODE_OF_CONDUCT.md). By contributing, you agree to uphold it.

## License

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE).
