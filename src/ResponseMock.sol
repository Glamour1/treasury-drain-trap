// SPDX-License-Identifier: MIT
pragma solidity ^0.8.12;

contract ResponseMock {
    event IncidentAlert(address indexed trap, uint256 balance, uint256 dropPercent);

    function handleDrain(uint256 newBalance, uint256 dropPercent) external {
        emit IncidentAlert(msg.sender, newBalance, dropPercent);
    }
}

