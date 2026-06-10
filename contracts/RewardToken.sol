// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title RewardToken
/// @author Omkar Sai Sunku
/// @notice A minimal ERC-20 token used as the deposit asset for the TokenVault demo.
/// @dev Built on OpenZeppelin's audited ERC20 + Ownable. The owner can mint supply;
///      anyone can burn their own balance.
contract RewardToken is ERC20, Ownable {
    /// @param initialOwner address that receives mint rights
    constructor(address initialOwner)
        ERC20("Reward Token", "RWD")
        Ownable(initialOwner)
    {}

    /// @notice Mint new tokens to an address. Owner-only.
    /// @param to recipient address
    /// @param amount amount to mint (18 decimals)
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    /// @notice Burn tokens from the caller's own balance.
    /// @param amount amount to burn (18 decimals)
    function burn(uint256 amount) external {
        _burn(msg.sender, amount);
    }
}
