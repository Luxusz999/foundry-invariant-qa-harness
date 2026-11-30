// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @notice Small synthetic 1:1 vault used only to demonstrate test design.
/// @dev This is not an ERC-4626 implementation and is not intended for deployment.
contract InvariantVault {
    mapping(address account => uint256 amount) public shares;
    uint256 public totalShares;
    uint256 public totalAssets;

    error ZeroDeposit();
    error InvalidWithdrawal();
    error TransferFailed();

    function deposit() external payable {
        if (msg.value == 0) revert ZeroDeposit();
        shares[msg.sender] += msg.value;
        totalShares += msg.value;
        totalAssets += msg.value;
    }

    function withdraw(uint256 amount) external {
        if (amount == 0 || amount > shares[msg.sender]) revert InvalidWithdrawal();

        shares[msg.sender] -= amount;
        totalShares -= amount;
        totalAssets -= amount;

        (bool sent, ) = payable(msg.sender).call{value: amount}("");
        if (!sent) revert TransferFailed();
    }
}