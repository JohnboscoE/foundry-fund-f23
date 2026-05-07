// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";  

contract FundMeTest is Test {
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

    function testMinimumDollarIsFive() public { 
        // Skip the fund call that requires Chainlink price feed
        // Just test that minimumUsd is set correctly
        uint256 minimumUsd = fundMe.minimumUsd();
        assertEq(minimumUsd, 5e18);  
    }
    function testOwnerIsMsgSender() public{
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testFundUpdatesFundedDataStructure() public {
        // Arrange
        vm.prank(User);
        // Act
        fundMe.fund{value: sendValue}();

        // Assert
        uint256 amountFunded = fundMe.getAddressToAmountFunded(User);
        assertEq(amountFunded, sendValue);
    }

    function testFundFailsWithoutEnoughEth() public {
        vm.expectRevert("Didn't send enough ETH");
        fundMe.fund{value: 1 wei}();
    }

    function testAddsFunderToArrayOfFunders() public {
        // Arrange
        vm.prank(User);
        // Act
        fundMe.fund{value: sendValue}();

        // Assert
        address funder = fundMe.getFunder(0);
        assertEq(funder, User);
    }

    modifier funded() {
        vm.prank(User);
        fundMe.fund{value: sendValue}();
        _;
    }

    function testOnlyOwnerCanWithdraw() public funded{
        // Arrange
        vm.prank(User);
        // Act
        vm.expectRevert();
        fundMe.withdraw();
    }

    function testWithdrawAsSingleFunder() public funded {
        // Arrange
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        vm.txGasPrice(GAS_PRICE);
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        // Assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(startingOwnerBalance + sendValue, endingOwnerBalance);
    }

    function testWithdrawFromMultipleFunders() public {
        // Arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1; // Start from 1 to avoid the owner at index 0
        for (uint160 i = startingFunderIndex; i < startingFunderIndex + numberOfFunders; i++) {
            address funder = address(i);
            vm.deal(funder, STARTING_BALANCE);
            vm.prank(funder);
            fundMe.fund{value: sendValue}();
        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        
        

        hoax(address(1), sendValue); // Give the last funder some ether to cover the gas cost of the transaction

        vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();

        assert(address(fundMe).balance == 0);
        assert(fundMe.getOwner().balance == startingOwnerBalance + startingFundMeBalance);
    }

        function testWithdrawFromMultipleFundersCheaper() public {
        // Arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1; // Start from 1 to avoid the owner at index 0
        for (uint160 i = startingFunderIndex; i < startingFunderIndex + numberOfFunders; i++) {
            address funder = address(i);
            vm.deal(funder, STARTING_BALANCE);
            vm.prank(funder);
            fundMe.fund{value: sendValue}();
        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        
        

        hoax(address(1), sendValue); // Give the last funder some ether to cover the gas cost of the transaction

        vm.startPrank(fundMe.getOwner());
        fundMe.cheapWithdraw();
        vm.stopPrank();

        assert(address(fundMe).balance == 0);
        assert(fundMe.getOwner().balance == startingOwnerBalance + startingFundMeBalance);
    }
}