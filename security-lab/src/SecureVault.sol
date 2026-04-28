// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title SecureVaultCEI
/// @notice Secure vault using Checks-Effects-Interactions pattern
contract SecureVaultCEI {
    mapping(address => uint256) public balances;

    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }

    /// @notice SECURE: Updates state BEFORE external call
    function withdraw() public {
        // 1. CHECKS
        uint256 balance = balances[msg.sender];
        require(balance > 0, "No balance");

        // 2. EFFECTS - Update BEFORE interacting
        balances[msg.sender] = 0;

        // 3. INTERACTIONS - Call external AT THE END
        (bool success, ) = msg.sender.call{value: balance}("");
        require(success, "Transfer failed");
    }

    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }
}

/// @title SecureVaultGuard
/// @notice Secure vault using ReentrancyGuard from OpenZeppelin
contract SecureVaultGuard is ReentrancyGuard {
    mapping(address => uint256) public balances;

    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }

    /// @notice SECURE: nonReentrant prevents calling twice
    function withdraw() public nonReentrant {
        uint256 balance = balances[msg.sender];
        require(balance > 0, "No balance");

        balances[msg.sender] = 0;

        (bool success, ) = msg.sender.call{value: balance}("");
        require(success, "Transfer failed");
    }

    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
