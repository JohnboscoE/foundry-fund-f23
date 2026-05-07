// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundFundMe, WithdrawFundMe} from "../../script/Interactions.s.sol";   

contract InteractionTest is Test {
    FundMe fundMe;
    address User = makeAddr("User");
    uint256 constant sendValue = 0.1 ether; // 0.1 ETH
    uint256 constant STARTING_BALANCE = 10 ether;
    uint256 constant GAS_PRICE = 1 gwei;

    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(User, STARTING_BALANCE);
    }

    function testUserCanFundInteractions() external {
       FundFundMe fundFundMe = new FundFundMe();
       vm.deal(address(fundFundMe), sendValue);
       fundFundMe.fundFundMe(address(fundMe));

       vm.prank(fundMe.getOwner());
       fundMe.withdraw();

       assert(address(fundMe).balance == 0);
    }
}