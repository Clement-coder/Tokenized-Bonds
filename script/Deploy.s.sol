// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {TokenizedBonds} from "../src/TokenizedBonds.sol";

contract DeployTokenizedBonds is Script {
    function run() external returns (TokenizedBonds) {
        vm.startBroadcast();
        
        TokenizedBonds bonds = new TokenizedBonds();
        console.log("TokenizedBonds deployed to:", address(bonds));
        
        vm.stopBroadcast();
        return bonds;
    }
}
