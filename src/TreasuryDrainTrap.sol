// SPDX-License-License: MIT
pragma solidity ^0.8.12;

import {Trap, EventFilter} from "lib/contracts/src/Trap.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract TreasuryDrainTrap is Trap {
    address public immutable TREASURY_ADDRESS;
    address public immutable TOKEN_ADDRESS;
    uint256 public constant DROP_THRESHOLD = 1000; // 10% (1000 basis points)
    uint256 private constant BASIS_POINTS = 10000;

    constructor(address _treasury, address _token) {
        TREASURY_ADDRESS = _treasury;
        TOKEN_ADDRESS = _token;
    }

    function collect() public view virtual override returns (bytes memory) {
        uint256 balance = IERC20(TOKEN_ADDRESS).balanceOf(TREASURY_ADDRESS);
        return abi.encode(balance);
    }

    function shouldRespond(bytes[] calldata data) external pure virtual override returns (bool trigger, bytes memory responseData) {
        if (data.length < 2) return (false, abi.encode("Insufficient data"));
        uint256 currentBalance = abi.decode(data[0], (uint256));
        uint256 prevBalance = abi.decode(data[1], (uint256));
        if (prevBalance == 0) return (false, abi.encode("No previous balance"));
        uint256 dropPercent = ((prevBalance - currentBalance) * BASIS_POINTS) / prevBalance;
        if (dropPercent > DROP_THRESHOLD) {
            return (true, abi.encode(currentBalance, dropPercent));
        }
        return (false, abi.encode("No drain detected"));
    }

    function eventLogFilters() public view virtual override returns (EventFilter[] memory) {
        EventFilter[] memory filterArray = new EventFilter[](0);
        return filterArray;
    }
}
