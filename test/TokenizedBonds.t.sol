// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {TokenizedBonds} from "../src/TokenizedBonds.sol";

contract TokenizedBondsTest is Test {
    TokenizedBonds public bonds;
    address public issuer = address(0x123);
    address public buyer = address(0x456);
    
    function setUp() public {
        bonds = new TokenizedBonds();
        bonds.addIssuer(issuer);
        vm.deal(buyer, 10 ether);
        vm.deal(address(bonds), 10 ether);
    }
    
    function testCreateBond() public {
        vm.prank(issuer);
        bonds.createBond("Solar Project", 1 ether, 365, 1.1 ether, 100);
        
        TokenizedBonds.Bond memory bond = bonds.getBondInfo(1);
        assertEq(bond.price, 1 ether);
        assertEq(bond.payoutAmount, 1.1 ether);
    }
    
    function testBuyBond() public {
        vm.prank(issuer);
        bonds.createBond("Wind Farm", 0.5 ether, 180, 0.6 ether, 50);
        
        vm.prank(buyer);
        bonds.buyBond{value: 1 ether}(1, 2);
        
        assertEq(bonds.getUserBonds(buyer, 1), 2);
    }
    
    function testRedeemBond() public {
        vm.prank(issuer);
        bonds.createBond("Green Energy", 1 ether, 1, 1.2 ether, 10);
        
        vm.prank(buyer);
        bonds.buyBond{value: 1 ether}(1, 1);
        
        vm.warp(block.timestamp + 2 days);
        
        uint256 balanceBefore = buyer.balance;
        vm.prank(buyer);
        bonds.redeemBond(1);
        
        assertEq(buyer.balance, balanceBefore + 1.2 ether);
    }
}
