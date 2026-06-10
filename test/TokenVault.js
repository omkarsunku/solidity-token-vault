const { expect } = require("chai");
const { ethers } = require("hardhat");
const { time } = require("@nomicfoundation/hardhat-network-helpers");

describe("TokenVault", function () {
  let token, vault, owner, user;
  const AMOUNT = ethers.parseEther("100");
  const ONE_HOUR = 3600;

  beforeEach(async function () {
    [owner, user] = await ethers.getSigners();

    const Token = await ethers.getContractFactory("RewardToken");
    token = await Token.deploy(owner.address);

    const Vault = await ethers.getContractFactory("TokenVault");
    vault = await Vault.deploy(await token.getAddress());

    // Fund the user and approve the vault to pull tokens
    await token.mint(user.address, ethers.parseEther("1000"));
    await token.connect(user).approve(await vault.getAddress(), ethers.parseEther("1000"));
  });

  it("blocks withdrawal while still locked", async function () {
    await vault.connect(user).deposit(AMOUNT, ONE_HOUR);
    await expect(vault.connect(user).withdraw())
      .to.be.revertedWithCustomError(vault, "StillLocked");
  });

  it("allows withdrawal after the lock period and returns full balance", async function () {
    await vault.connect(user).deposit(AMOUNT, ONE_HOUR);
    await time.increase(ONE_HOUR + 1);

    await expect(vault.connect(user).withdraw())
      .to.emit(vault, "Withdrawn")
      .withArgs(user.address, AMOUNT);

    expect(await token.balanceOf(user.address)).to.equal(ethers.parseEther("1000"));
  });

  it("rejects a zero-amount deposit", async function () {
    await expect(vault.connect(user).deposit(0, ONE_HOUR))
      .to.be.revertedWithCustomError(vault, "ZeroAmount");
  });

  it("rejects a second deposit while one is active", async function () {
    await vault.connect(user).deposit(AMOUNT, ONE_HOUR);
    await expect(vault.connect(user).deposit(AMOUNT, ONE_HOUR))
      .to.be.revertedWithCustomError(vault, "DepositExists");
  });
});
