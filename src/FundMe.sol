// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {PriceConverter} from "./PriceConverter.sol";

/*ERRORS*/
error FundMe__InvalidGoal(uint256 goal);
error FundMe__InvalidDuration(uint256 duration);
error FundMe__CampaignEnded();
error FundMe__InvalidAmount();
error FundMe__NotOwner();
error FundMe__AlreadyWithdrawn();
error FundMe__CampaignStillActive();
error FundMe__TransferFailed();

contract FundMe {
    // Type declarations
    using PriceConverter for uint256;

    AggregatorV3Interface private immutable I_PRICEFEED;

    address private immutable I_OWNER;
    uint256 private immutable I_GOAL;
    uint256 private immutable I_DEADLINE;
    uint256 private constant MINIMUM_USD = 5 * 10 ** 18;

    uint256 private totalRaised;
    bool private withdrawn;

    mapping(address => uint256) private contributions;

    event Funded(address indexed funder, uint256 amount);
    event Withdrawn(uint256 amount);

    constructor(uint256 _goal, uint256 _duration, address _priceFeed) {
        if (_goal == 0) {
            revert FundMe__InvalidGoal(_goal);
        }
        if (_duration == 0) {
            revert FundMe__InvalidDuration(_duration);
        }

        I_OWNER = msg.sender;
        I_GOAL = _goal;
        I_DEADLINE = block.timestamp + _duration;
        I_PRICEFEED = AggregatorV3Interface(_priceFeed);
    }

    function fund() public payable {
        if (block.timestamp >= I_DEADLINE) revert FundMe__CampaignEnded();
        if (msg.value == 0) revert FundMe__InvalidAmount();

        uint256 usdAmount = msg.value.getConversionRate(I_PRICEFEED);
        if (usdAmount < MINIMUM_USD) revert FundMe__InvalidAmount();

        contributions[msg.sender] += msg.value; //{"0x012345":"$20", "0x234545":"$10"}
        totalRaised += msg.value; //$30

        emit Funded(msg.sender, msg.value);
    }

    function withdraw() external {
        if (msg.sender != I_OWNER) revert FundMe__NotOwner();
        if (block.timestamp < I_DEADLINE) revert FundMe__CampaignStillActive();
        if (withdrawn) revert FundMe__AlreadyWithdrawn();

        withdrawn = true;

        uint256 balance = address(this).balance;

        (bool success,) = I_OWNER.call{value: balance}("");
        if (!success) revert FundMe__TransferFailed();

        emit Withdrawn(balance);
    }

    receive() external payable {
        fund();
    }

    fallback() external payable {
        fund();
    }

    /* ================================================================ */
    /* GETTER FUNCTIONS                            */
    /* ================================================================ */

    function getContributionByAddress(address funder) external view returns (uint256) {
        return contributions[funder];
    }

    function getTotalRaised() external view returns (uint256) {
        return totalRaised;
    }

    function getGoal() external view returns (uint256) {
        return I_GOAL;
    }

    function getDeadline() external view returns (uint256) {
        return I_DEADLINE;
    }

    function getOwner() external view returns (address) {
        return I_OWNER;
    }
}

// Layout of Contract:
// version
// imports
// errors
// interfaces, libraries, contracts
// Type declarations
// State variables
// Events
// Modifiers
// Functions

// Layout of Functions:
// constructor
// receive function (if exists)
// fallback function (if exists)
// external
// public
// internal
// private
// view & pure functions
