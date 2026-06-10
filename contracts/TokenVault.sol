// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title TokenVault
/// @author Omkar Sai Sunku
/// @notice A time-locked vault: deposit an ERC-20 and withdraw it only after a chosen lock period.
/// @dev Demonstrates the security fundamentals reviewers look for:
///      - SafeERC20 for non-standard token compatibility
///      - ReentrancyGuard on state-changing external calls
///      - Checks-Effects-Interactions ordering
///      - Custom errors (cheaper + clearer than require strings)
///      - Indexed events for off-chain indexing
contract TokenVault is ReentrancyGuard {
    using SafeERC20 for IERC20;

    struct Deposit {
        uint256 amount;
        uint256 unlockTime;
    }

    /// @notice The ERC-20 token this vault accepts. Immutable for gas + safety.
    IERC20 public immutable token;

    /// @notice Active deposit per user (one open deposit at a time in this demo).
    mapping(address => Deposit) public deposits;

    event Deposited(address indexed user, uint256 amount, uint256 unlockTime);
    event Withdrawn(address indexed user, uint256 amount);

    error ZeroAmount();
    error DepositExists();
    error NoDeposit();
    error StillLocked(uint256 unlockTime);

    /// @param _token the ERC-20 token accepted by this vault
    constructor(IERC20 _token) {
        token = _token;
    }

    /// @notice Deposit `amount` of `token`, locked for `lockSeconds`.
    /// @dev Caller must `approve` this contract for `amount` beforehand.
    /// @param amount amount to lock (must be > 0)
    /// @param lockSeconds lock duration in seconds from now
    function deposit(uint256 amount, uint256 lockSeconds) external nonReentrant {
        if (amount == 0) revert ZeroAmount();
        if (deposits[msg.sender].amount != 0) revert DepositExists();

        uint256 unlockTime = block.timestamp + lockSeconds;

        // Effects
        deposits[msg.sender] = Deposit({amount: amount, unlockTime: unlockTime});

        // Interactions (after effects — CEI pattern)
        token.safeTransferFrom(msg.sender, address(this), amount);

        emit Deposited(msg.sender, amount, unlockTime);
    }

    /// @notice Withdraw your deposit once the lock period has elapsed.
    function withdraw() external nonReentrant {
        Deposit memory d = deposits[msg.sender];
        if (d.amount == 0) revert NoDeposit();
        if (block.timestamp < d.unlockTime) revert StillLocked(d.unlockTime);

        // Effects before interactions
        delete deposits[msg.sender];

        token.safeTransfer(msg.sender, d.amount);

        emit Withdrawn(msg.sender, d.amount);
    }

    /// @notice Seconds remaining until `user` can withdraw (0 if already unlocked / no deposit).
    function timeUntilUnlock(address user) external view returns (uint256) {
        uint256 unlockTime = deposits[user].unlockTime;
        if (block.timestamp >= unlockTime) return 0;
        return unlockTime - block.timestamp;
    }
}
