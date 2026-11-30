# Foundry Invariant QA Harness

A compact, reproducible Foundry example demonstrating unit tests, fuzz tests, stateful handler-driven invariants, and failure reproduction for a synthetic native-asset vault.

## What it demonstrates

- Deposit and withdrawal boundary tests.
- Fuzzed deposit/withdraw round trips.
- Stateful invariants across sequences of deposits and withdrawals.
- Accounting checks that compare internal totals with actual contract balance.
- A local-only test workflow with no wallet keys or hosted RPC configuration.

## Quick start

Requirements: Foundry (Forge and Anvil) and Git.

```bash
git clone https://github.com/Luxusz999/foundry-invariant-qa-harness.git
cd foundry-invariant-qa-harness
forge install foundry-rs/forge-std --no-git
forge fmt --check
forge test -vvv
```

No remote RPC endpoint is needed. The tests run against the local EVM test runner.

## Scope and limitations

The vault is intentionally small and synthetic. It is **not** ERC-4626 compliant, has not been audited, and must not be deployed. The invariants are tailored to this example and are not a substitute for protocol-specific threat modeling, fork testing, economic analysis, or an independent audit.

## License

MIT. See [LICENSE](LICENSE).