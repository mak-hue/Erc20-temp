// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {DeployOurToken} from "../script/DeployOurToken.s.sol";
import {OurToken} from "../src/OurToken.sol";

contract OurTokenTest is Test {
    OurToken public ourToken;
    DeployOurToken public deployer;

    address echo = makeAddr("echo");
    address mak = makeAddr("mak");

    uint256 constant STARTING_BALANCE = 100 ether;

    function setUp() public {
        ourToken = new OurToken(1000 ether);

        ourToken.transfer(echo, STARTING_BALANCE);
        ourToken.transfer(mak, STARTING_BALANCE);
    }

    function testEchoBalance() public {
        assertEq(STARTING_BALANCE, ourToken.balanceOf(echo));
    }

    function testAllowanceWorks() public {
        uint256 initialAllowance = 1000;
        uint256 transferAmount = 500;

        uint256 startingMakBalance = ourToken.balanceOf(mak);
        uint256 startingEchoBalance = ourToken.balanceOf(echo);

        // Echo approves Mak
        vm.prank(echo);
        ourToken.approve(mak, initialAllowance);

        // Mak transfers from Echo
        vm.prank(mak);
        ourToken.transferFrom(echo, mak, transferAmount);

        // ✅ Correct assertions
        assertEq(ourToken.balanceOf(mak), startingMakBalance + transferAmount);

        assertEq(ourToken.balanceOf(echo), startingEchoBalance - transferAmount);
    }

    function testTransfer() public {
        uint256 transferAmount = 10 ether;

        vm.prank(mak);
        ourToken.transfer(echo, transferAmount);

        assertEq(ourToken.balanceOf(echo), STARTING_BALANCE + transferAmount);
        assertEq(ourToken.balanceOf(mak), STARTING_BALANCE - transferAmount);
    }

    function testBalanceAfterTransfer() public {
        uint256 transferAmount = 25 ether;

        uint256 startingMakBalance = ourToken.balanceOf(mak);
        uint256 startingEchoBalance = ourToken.balanceOf(echo);

        vm.prank(mak);
        ourToken.transfer(echo, transferAmount);

        uint256 endingMakBalance = ourToken.balanceOf(mak);
        uint256 endingEchoBalance = ourToken.balanceOf(echo);

        assertEq(endingMakBalance, startingMakBalance - transferAmount);
        assertEq(endingEchoBalance, startingEchoBalance + transferAmount);
    }

    function testTransferFrom() public {
        uint256 allowanceAmount = 50 ether;
        uint256 transferAmount = 20 ether;

        vm.prank(mak);
        ourToken.approve(echo, allowanceAmount);

        vm.prank(echo);
        ourToken.transferFrom(mak, echo, transferAmount);

        assertEq(ourToken.balanceOf(echo), STARTING_BALANCE + transferAmount);
        assertEq(ourToken.balanceOf(mak), STARTING_BALANCE - transferAmount);
        assertEq(ourToken.allowance(mak, echo), allowanceAmount - transferAmount);
    }
}
