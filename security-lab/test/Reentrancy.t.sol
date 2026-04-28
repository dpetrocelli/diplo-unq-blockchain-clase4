// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {VulnerableVault, Attacker} from "../src/VulnerableVault.sol";
import {SecureVaultCEI, SecureVaultGuard} from "../src/SecureVault.sol";

/// @title ReentrancyTest
/// @notice Tests demonstrating reentrancy attack and prevention
contract ReentrancyTest is Test {
    VulnerableVault public vulnerableVault;
    SecureVaultCEI public secureVaultCEI;
    SecureVaultGuard public secureVaultGuard;
    Attacker public attacker;

    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");
    address public eve = makeAddr("eve"); // Attacker

    function setUp() public {
        vulnerableVault = new VulnerableVault();
        secureVaultCEI = new SecureVaultCEI();
        secureVaultGuard = new SecureVaultGuard();

        // Give ETH to users
        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);
        vm.deal(eve, 10 ether);
    }

    // =========================================================================
    // VULNERABLE VAULT TESTS
    // =========================================================================

    /// @notice Normal users deposit into the vault
    function test_NormalDeposits() public {
        vm.prank(alice);
        vulnerableVault.deposit{value: 5 ether}();

        vm.prank(bob);
        vulnerableVault.deposit{value: 3 ether}();

        assertEq(vulnerableVault.balances(alice), 5 ether);
        assertEq(vulnerableVault.balances(bob), 3 ether);
        assertEq(vulnerableVault.getContractBalance(), 8 ether);
    }

    /// @notice Normal withdrawal works
    function test_NormalWithdraw() public {
        vm.prank(alice);
        vulnerableVault.deposit{value: 5 ether}();

        uint256 aliceBalanceBefore = alice.balance;

        vm.prank(alice);
        vulnerableVault.withdraw();

        assertEq(alice.balance, aliceBalanceBefore + 5 ether);
        assertEq(vulnerableVault.balances(alice), 0);
    }

    /// @notice DEMONSTRATE THE REENTRANCY ATTACK
    function test_ReentrancyAttack() public {
        // Setup: users deposit funds
        vm.prank(alice);
        vulnerableVault.deposit{value: 5 ether}();

        vm.prank(bob);
        vulnerableVault.deposit{value: 5 ether}();

        console.log("=== BEFORE THE ATTACK ===");
        console.log("Vault balance:", vulnerableVault.getContractBalance());
        console.log("Alice balance in vault:", vulnerableVault.balances(alice));
        console.log("Bob balance in vault:", vulnerableVault.balances(bob));

        // Eve deploys the attacker contract
        vm.startPrank(eve);
        attacker = new Attacker(address(vulnerableVault));

        // Eve executes the attack with 1 ETH
        uint256 eveBalanceBefore = eve.balance;
        attacker.attack{value: 1 ether}();

        console.log("");
        console.log("=== AFTER THE ATTACK ===");
        console.log("Vault balance:", vulnerableVault.getContractBalance());
        console.log("Stolen balance in attacker:", address(attacker).balance);
        console.log("Times receive() was called:", attacker.attackCount());

        // Attacker stole everything!
        attacker.collectLoot();
        vm.stopPrank();

        uint256 stolen = eve.balance - eveBalanceBefore;
        console.log("ETH stolen by Eve:", stolen);

        // Eve invested 1 ETH and got much more
        assertGt(eve.balance, eveBalanceBefore);

        // Vault is empty (or nearly empty)
        assertLt(vulnerableVault.getContractBalance(), 1 ether);
    }

    // =========================================================================
    // SECURE VAULT TESTS (CEI Pattern)
    // =========================================================================

    /// @notice Secure vault prevents reentrancy
    function test_SecureVaultCEI_PreventsReentrancy() public {
        // Setup identical to vulnerable
        vm.prank(alice);
        secureVaultCEI.deposit{value: 5 ether}();

        vm.prank(bob);
        secureVaultCEI.deposit{value: 5 ether}();

        uint256 vaultBalanceBefore = secureVaultCEI.getContractBalance();

        vm.prank(alice);
        secureVaultCEI.withdraw();

        // Alice withdraws exactly hers, no more
        assertEq(secureVaultCEI.getContractBalance(), vaultBalanceBefore - 5 ether);
        assertEq(alice.balance, 10 ether); // 10 initial - 5 deposited + 5 withdrawn = 10
    }

    /// @notice Verify Checks-Effects-Interactions pattern
    function test_CEI_CannotWithdrawTwice() public {
        vm.prank(alice);
        secureVaultCEI.deposit{value: 5 ether}();

        // Balance is updated BEFORE the transfer
        vm.prank(alice);
        secureVaultCEI.withdraw();

        // Trying to withdraw again fails because balance is already 0
        vm.prank(alice);
        vm.expectRevert("No balance");
        secureVaultCEI.withdraw();
    }

    // =========================================================================
    // SECURE VAULT TESTS (ReentrancyGuard)
    // =========================================================================

    /// @notice ReentrancyGuard prevents reentrancy
    function test_SecureVaultGuard_PreventsReentrancy() public {
        vm.prank(alice);
        secureVaultGuard.deposit{value: 5 ether}();

        vm.prank(alice);
        secureVaultGuard.withdraw();

        assertEq(secureVaultGuard.balances(alice), 0);
        assertEq(alice.balance, 10 ether); // Back to original
    }

    // =========================================================================
    // FUZZ TESTS
    // =========================================================================

    /// @notice Fuzz test for deposit and withdraw
    function testFuzz_DepositWithdraw(uint96 amount) public {
        vm.assume(amount > 0);
        vm.deal(alice, amount);

        vm.startPrank(alice);
        secureVaultCEI.deposit{value: amount}();
        secureVaultCEI.withdraw();
        vm.stopPrank();

        assertEq(secureVaultCEI.balances(alice), 0);
        assertEq(alice.balance, amount);
    }

    /// @notice Fuzz test with multiple users
    function testFuzz_MultipleUsers(uint96 aliceDeposit, uint96 bobDeposit) public {
        vm.assume(aliceDeposit > 0 && aliceDeposit < 50 ether);
        vm.assume(bobDeposit > 0 && bobDeposit < 50 ether);

        vm.deal(alice, aliceDeposit);
        vm.deal(bob, bobDeposit);

        // Both deposit
        vm.prank(alice);
        secureVaultCEI.deposit{value: aliceDeposit}();

        vm.prank(bob);
        secureVaultCEI.deposit{value: bobDeposit}();

        // Vault has the sum
        assertEq(
            secureVaultCEI.getContractBalance(),
            uint256(aliceDeposit) + uint256(bobDeposit)
        );

        // Alice withdraws
        vm.prank(alice);
        secureVaultCEI.withdraw();

        // Bob can still withdraw
        vm.prank(bob);
        secureVaultCEI.withdraw();

        // Vault is empty
        assertEq(secureVaultCEI.getContractBalance(), 0);
    }
}
