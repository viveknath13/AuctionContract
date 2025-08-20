// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {Auction} from "../src/Auction.sol";

contract DeployScript is Script {
    function run() external returns (Auction) {
        vm.startBroadcast();
        Auction auction = new Auction();
        vm.stopBroadcast();
        console.log("Deployed Auction contract is ", address(auction));
        return auction;
    }
}
