# ChronicleCounter & ProposalContract

A Solidity (`^0.8.18`) repository containing two smart contracts:

- **`ProposalContract.sol`** — A proposal-based voting contract featuring proposals with a short `title` and `description`, vote limits (`total_vote_to_end`), owner-controlled lifecycle management (`terminateProposal`, `setOwner`), double-voting prevention, and read-only query functions (`getCurrentProposal`, `getProposal`, `isVoted`). A proposal's `current_state` is computed using a custom rule: it passes only when approve votes form a strict majority of all cast votes (`approve * 2 > approve + reject + pass`), returning `false` when no votes have been cast (reject and pass votes both count against approval).
- **`ChronicleCounter.sol`** — A minimal counter contract storing a numeric counter with a description, with owner-restricted increment/decrement functions and read-only getters.

## Deployment

Deploy manually using [Remix IDE](https://remix.ethereum.org) and MetaMask. (These steps deploy `ProposalContract`; `ChronicleCounter` can be deployed the same way if desired.)

1. **Open Remix IDE:** Go to https://remix.ethereum.org in your browser.
2. **Create the contract file:** In the Remix **File Explorer**, create a new file named `ProposalContract.sol` (under `contracts/` if using Remix workspaces) and paste the full contents of `ProposalContract.sol` from this repository.
3. **Compile with Solidity 0.8.18:** Open the **Solidity Compiler** tab, set the compiler version to **`0.8.18`** (`0.8.18+commit.87f61d96`), and click **Compile ProposalContract.sol**. Confirm compilation succeeds with no errors.
4. **Select Injected Provider - MetaMask:** Open the **Deploy & Run Transactions** tab and set the environment to **Injected Provider - MetaMask**.
5. **Switch MetaMask to a compatible EVM testnet:** In MetaMask, switch to a compatible EVM testnet (e.g., **Ethereum Sepolia**, **BNB Chain Testnet**, or any EVM-compatible testnet) and ensure the account you select in MetaMask has testnet funds for gas. Approve Remix's connection to your MetaMask account when prompted.
6. **Deploy and copy the deployed contract address:** In Remix, select **`ProposalContract`** from the Contract dropdown (it takes no constructor parameters), click **Deploy**, and confirm the transaction in MetaMask. Once confirmed, copy the contract address from the **Deployed Contracts** section in Remix (or from the transaction details on the testnet block explorer).

## Deployed Contract Address

Deployed Contract Address: `<TO_BE_FILLED_BY_USER>`

The user must paste the deployed contract address here after deploying manually via Remix IDE and MetaMask.

## Testing

Test the contract in Remix using the **Deploy & Run Transactions** panel after deploying as described above. Use the **Account** dropdown to switch between different test accounts.

1. **Deploy:** Click **Deploy** (no constructor arguments) to deploy a fresh `ProposalContract` instance.
2. **Call `create`:** Call `create` with a title, description, and vote limit, for example:
   - `_title`: `"Community Grant"`
   - `_description`: `"Proposal to fund a community grant"`
   - `_total_vote_to_end`: `10`
3. **Call `vote` with `0` / `1` / `2`:** From different non-owner test accounts (switch the **Account** dropdown in Remix for each voter), call `vote` with:
   - `1` = approve (e.g., Account #1 votes `1`)
   - `2` = reject (e.g., Account #2 votes `2`)
   - `0` = pass / abstain (e.g., Account #3 votes `0`)

   *Notes:*
   - The deployer (`owner`) is added to `voted_addresses` in the constructor, so the owner is already marked as having voted and cannot vote until the vote limit is reached and `voted_addresses` resets. Use non-owner accounts for test votes.
   - With the custom rule (`approve * 2 > approve + reject + pass`), 1 approve, 1 reject, and 1 pass gives `approve = 1` and `total = 3`, so `current_state` is `false` (both reject and pass votes count against approval).
4. **Call `getCurrentProposal`:** Call `getCurrentProposal()` to inspect the active proposal and verify its `title`, `description`, `approve`/`reject`/`pass` counts, `total_vote_to_end`, `current_state`, and `is_active` (`true`). You can also call `getProposal(1)` to look it up by its ID.
5. **Call `isVoted`:** Call `isVoted` with one of the voter addresses from steps 3 and confirm it returns `true` (and `false` for an address that has not voted).
6. **Call `terminateProposal`:** Switch back to the **owner (deployer) account** in Remix (since `terminateProposal` is restricted by `onlyOwner`) and call `terminateProposal()`. Confirm via `getCurrentProposal()` that `is_active` is now `false`.
7. **Call `vote` again and confirm it reverts:** Call `vote` (e.g., `vote(1)`) from any account and confirm the transaction **reverts** (fails with a revert from the `active` modifier) because the proposal is no longer active (`is_active == false`).
