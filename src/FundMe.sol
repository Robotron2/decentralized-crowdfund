// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract FundMe {
    /*ERRORS*/
    error FundMe__InvalidGoal(uint256 goal);
    error FundMe__InvalidDuration(uint256 duration);
    error FundMe__InvalidCampaign();
    error FundMe__InvalidAmount();

    address public immutable I_OWNER;
    uint256 public immutable I_GOAL;
    uint256 public immutable I_DEADLINE;

    uint256 public totalRaised;
    bool public withdrawn;

    mapping(address => uint256) public contributions;

    event Funded(address indexed funder, uint256 amount);
    event Withdrawn(uint256 amount);

    constructor(uint256 _goal, uint256 _duration) {
        if (_goal == 0) {
            revert FundMe__InvalidGoal(_goal);
        }
        if (_duration == 0) {
            revert FundMe__InvalidDuration(_duration);
        }

        I_OWNER = msg.sender;
        I_GOAL = _goal;
        I_DEADLINE = block.timestamp + _duration;
    }

    function fund() external payable {
        if (block.timestamp < I_DEADLINE) {
            revert FundMe__InvalidCampaign();
        }
        require(msg.value > 0, "Must send ETH");

        contributions[msg.sender] += msg.value;
        totalRaised += msg.value;

        emit Funded(msg.sender, msg.value);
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
