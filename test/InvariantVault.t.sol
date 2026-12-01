// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test} from "forge-std/Test.sol";
import {StdInvariant} from "forge-std/StdInvariant.sol";
import {InvariantVault} from "../src/InvariantVault.sol";

contract VaultHandler is Test {
    InvariantVault public immutable vault;

    receive() external payable {}

    constructor(InvariantVault vault_) {
        vault = vault_;
    }

    function deposit(uint96 rawAmount) external {
        uint256 amount = bound(uint256(rawAmount), 1, 1 ether);
        vm.deal(address(this), amount);
        vault.deposit{value: amount}();
    }

    function withdraw(uint96 rawAmount) external {
        uint256 available = vault.shares(address(this));
        if (available == 0) return;
        uint256 amount = bound(uint256(rawAmount), 1, available);
        vault.withdraw(amount);
    }
}

contract InvariantVaultTest is Test, StdInvariant {
    InvariantVault private vault;
    VaultHandler private handler;

    receive() external payable {}

    function setUp() public {
        vault = new InvariantVault();
        handler = new VaultHandler(vault);
        targetContract(address(handler));
    }

    function testFuzz_DepositAndWithdraw(uint96 rawAmount) public {
        uint256 amount = bound(uint256(rawAmount), 1, 1 ether);
        vm.deal(address(this), amount);

        vault.deposit{value: amount}();
        assertEq(vault.shares(address(this)), amount);
        assertEq(vault.totalAssets(), amount);

        vault.withdraw(amount);
        assertEq(vault.shares(address(this)), 0);
        assertEq(vault.totalAssets(), 0);
        assertEq(address(vault).balance, 0);
    }

    function test_RevertWhen_DepositingZero() public {
        vm.expectRevert(InvariantVault.ZeroDeposit.selector);
        vault.deposit();
    }

    function test_RevertWhen_Overdrawing() public {
        vm.deal(address(this), 1 ether);
        vault.deposit{value: 1 ether}();
        vm.expectRevert(InvariantVault.InvalidWithdrawal.selector);
        vault.withdraw(1 ether + 1);
    }

    function invariant_AssetsEqualVaultBalance() public view {
        assertEq(vault.totalAssets(), address(vault).balance);
    }

    function invariant_SharesEqualAssetsForThisSyntheticVault() public view {
        assertEq(vault.totalShares(), vault.totalAssets());
    }

    function invariant_HandlerSharesNeverExceedTotalAssets() public view {
        assertLe(vault.shares(address(handler)), vault.totalAssets());
    }
}
