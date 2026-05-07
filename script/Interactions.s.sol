// SPDX-License-Identifier: MIT


pragma solidity ^0.8.0;

import {FundMe} from "../src/FundMe.sol";
import {Script, console} from "forge-std/Script.sol";
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";

contract FundFundMe is Script {
    uint256 constant SEND_VALUE = 0.01 ether; // 0.1 ETH

    function fundFundMe(address mostRecentlyDeployed) public {
        FundMe(payable(mostRecentlyDeployed)).fund{value: SEND_VALUE}();
        console.log("Funded FundMe with %s ETH", SEND_VALUE);
    }
    function run() external {
        address mostRecentDeployedFundMe = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        console.log("Most recent deployed FundMe is at:", mostRecentDeployedFundMe);


        vm.startBroadcast();

        fundFundMe(mostRecentDeployedFundMe);

        vm.stopBroadcast();
    }
}

contract WithdrawFundMe is Script {

    function withdrawFundMe(address mostRecentlyDeployed) public {
        FundMe fundMe = FundMe(payable(mostRecentlyDeployed));
        address owner = fundMe.getOwner();
        vm.prank(owner);
        fundMe.withdraw();
    }

    function run() external {
        address mostRecentDeployedFundMe = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        console.log("Most recent deployed FundMe is at:", mostRecentDeployedFundMe);

        vm.startBroadcast();

        withdrawFundMe(mostRecentDeployedFundMe);

        vm.stopBroadcast();
    }
}