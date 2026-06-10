# 🔐 TokenVault — Time-Locked ERC-20 Vault

A small, security-focused Solidity project: deposit an ERC-20 token and withdraw it only **after a lock period you choose**. Built to demonstrate the secure-coding fundamentals that auditors and clients look for.

> Project #1 in a build-in-public series taking Solidity + smart-contract security from basics to advanced. Built by a senior blockchain engineer (9+ yrs).

## What it does

- **`RewardToken.sol`** — a clean ERC-20 (OpenZeppelin `ERC20` + `Ownable`) used as the deposit asset.
- **`TokenVault.sol`** — lock tokens for a duration, withdraw after unlock. Anyone can integrate it.

## Security practices demonstrated

| Practice | Where |
| --- | --- |
| **SafeERC20** transfers (handles non-standard tokens) | `TokenVault` |
| **ReentrancyGuard** on state-changing entry points | `deposit()`, `withdraw()` |
| **Checks-Effects-Interactions** ordering | `withdraw()` deletes state before transfer |
| **Custom errors** (cheaper + clearer than `require` strings) | both contracts |
| **Immutable** token address (gas + tamper-resistance) | `TokenVault` |
| **Indexed events** for off-chain indexing | `Deposited`, `Withdrawn` |

## Try it in 2 minutes (no install)

1. Open [Remix IDE](https://remix.ethereum.org) in your browser.
2. Create the two files under `contracts/`, paste in `RewardToken.sol` and `TokenVault.sol`.
3. Compile (Remix auto-resolves the `@openzeppelin` imports), deploy `RewardToken`, then `TokenVault`, and call `mint` → `approve` → `deposit` → `withdraw`.

## Run the test suite locally (Hardhat)

```bash
npm init -y
npm install --save-dev hardhat @nomicfoundation/hardhat-toolbox @openzeppelin/contracts
npx hardhat init        # choose "JavaScript project"
npx hardhat test
```

The tests in [`test/TokenVault.js`](test/TokenVault.js) cover the lock, the unlock, and the revert paths.

## Roadmap (this series)

- [x] **01 — TokenVault**: ERC-20 + time-locked vault, security basics
- [ ] **02 — Staking rewards**: `rewardPerToken` accrual, claim logic
- [ ] **03 — Upgradeable proxy**: UUPS pattern + storage-layout safety
- [ ] **04 — On-chain AI agent**: an autonomous agent that reads chain state and acts (AI × Web3)

## License

MIT © Omkar Sai Sunku
