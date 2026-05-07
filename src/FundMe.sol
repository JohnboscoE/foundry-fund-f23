// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {PriceConverter} from "./PriceConveter.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

contract FundMe {

    using PriceConverter for uint256;
    uint256 public minimumUsd = 5e18;
    address[] public s_funders;
    address private immutable i_owner;
    mapping (address funder => uint256 amountFunded) private s_AddressToAmountFunded;
    AggregatorV3Interface private s_priceFeed;
    constructor(address priceFeed){
        i_owner = msg.sender;
        s_priceFeed = AggregatorV3Interface(priceFeed);
    }

    function fund() public payable {
        require(msg.value.getConversionRate(s_priceFeed) >= minimumUsd, "Didn't send enough ETH");
        s_funders.push(msg.sender);
        s_AddressToAmountFunded[msg.sender] += msg.value;
    }

    function cheapWithdraw() public onlyOwner{
        uint256 fundersLength = s_funders.length;
        for(uint256 fundersIndex =0; fundersIndex < fundersLength; fundersIndex++){
            address funder = s_funders[fundersIndex];
            s_AddressToAmountFunded[funder] = 0;
        }
        s_funders = new address[](0);

        (bool callSuccess, ) = payable(msg.sender).call{value: address(this).balance}("");
        require(callSuccess, "Call Failed");
    }
    function withdraw() public onlyOwner {
        require(msg.sender == i_owner, "Not owner");
        for(uint256 fundersIndex =0; fundersIndex < s_funders.length; fundersIndex++){
            address funder = s_funders[fundersIndex];
            s_AddressToAmountFunded[funder] = 0;
        }
        s_funders = new address[](0);

        //transfer
        //payable(msg.sender).transfer(address(this).balance);

        //send
        //bool sendSuccess = payable(msg.sender).call{value:address(this).balance};
        //require(sendSuccess, "Send Failed");

        //call

        (bool callSuccess, ) = payable(msg.sender).call{value: address(this).balance}("");
        require(callSuccess, "Call Failed");

    }

    function getAddressToAmountFunded(address fundingAddress) external view returns (uint256) {
        return s_AddressToAmountFunded[fundingAddress];
    }

    function getOwner() external view returns (address) {
        return i_owner;
    }

    function getFunder(uint256 index) external view returns (address) {
        return s_funders[index];
    }
 
    function getVersion() public view returns (uint256) {
        return s_priceFeed.version();
    }

    modifier onlyOwner(){
        require(msg.sender == i_owner , "Only owner ");
        _;
    }
    receive() external payable { 
        fund();
    }
    fallback() external payable {
        fund();
     }

}