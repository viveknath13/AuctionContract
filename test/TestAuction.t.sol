// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {Auction} from "../src/Auction.sol";

contract TestAuction is Test {
    Auction public testAuction;
    address public Vivek = makeAddr("Vivek");
    address public alice = makeAddr("alice");
    address public Bobby = makeAddr("Bobby");
    address public Bob = makeAddr("Bob");

    string auctionItem_name = "car Defender";
    uint256 startingPrice = 1 ether;
    uint256 minIncrement = 0.02 ether;
    uint256 auctionStartingTime = 1 hours;

    function setUp() external {
        testAuction = new Auction();
        vm.deal(Vivek, 1000 ether);
        vm.deal(Bobby, 100 ether);
        vm.deal(alice, 500 ether);
        vm.deal(Bob, 200 ether);
    }

    function testSetAuction() external {
        vm.prank(Vivek);
        testAuction.createAuction(auctionItem_name, startingPrice, minIncrement, auctionStartingTime);

        (
            string memory name,
            uint256 startPrice,
            uint256 minIncrementValue,
            uint256 auctionEndTimes,
            address highestBidder,
            uint256 highestBid,
            uint256 count,
            bool auctionEnded
        ) = testAuction.auctionItems(0);

        assertEq(name, auctionItem_name);
        assertEq(startPrice, startingPrice);
        assertEq(minIncrementValue, minIncrement);
        assertEq(auctionEndTimes, block.timestamp + auctionStartingTime);
        assertEq(highestBidder, address(0));
        assertEq(highestBid, 0);
        assertEq(count, 0);
        assertEq(auctionEnded, false);
    }

    function testBid() public {
        vm.prank(Bobby); //Bobby create an auction
        testAuction.createAuction(auctionItem_name, startingPrice, minIncrement, auctionStartingTime);
        uint256 bidAmount = startingPrice + minIncrement;
        //place a bid for vivek
        vm.prank(Vivek);
        testAuction.bid{value: bidAmount}(0);

        (
            string memory name,
            uint256 startPrice,
            uint256 minIncrementValue,
            uint256 auctionEndTimes,
            address highestBidder,
            uint256 highestBid,
            uint256 count,
            bool auctionEnded
        ) = testAuction.auctionItems(0);

        assertEq(name, auctionItem_name);
        assertEq(startPrice, startingPrice);
        assertEq(minIncrementValue, minIncrement);
        assertEq(auctionEndTimes, block.timestamp + auctionStartingTime);
        assertEq(highestBidder, Vivek);
        assertEq(highestBid, bidAmount);
        assertEq(count, 1);
        assertEq(auctionEnded, false);
    }

    function testWhoBidHigher() public {
        vm.prank(Bobby); //Bobby create auction
        testAuction.createAuction(auctionItem_name, startingPrice, minIncrement, auctionStartingTime);
        uint256 bidAmount = startingPrice + minIncrement;
        vm.prank(Vivek);
        testAuction.bid{value: bidAmount}(0);
        (,,,, address highestBidder1, uint256 highestBid1, uint256 count,) = testAuction.auctionItems(0);

        assertEq(highestBidder1, Vivek);
        assertEq(highestBid1, bidAmount);
        assertEq(count, 1);

        vm.prank(alice);
        uint256 aliceBid = bidAmount + minIncrement;
        testAuction.bid{value: aliceBid}(0);
        (,,,, address highestBidder2, uint256 HighestBid2, uint256 count2,) = testAuction.auctionItems(0);

        assertEq(highestBidder2, alice);
        assertEq(HighestBid2, aliceBid);
        assertEq(count2, 2);
        vm.prank(Bob);
        uint256 BobBid = aliceBid + minIncrement;
        testAuction.bid{value: BobBid}(0);
        (,,,, address HighestBidder3, uint256 HighestBid3, uint256 Count3,) = testAuction.auctionItems(0);
        assertEq(HighestBidder3, Bob);
        assertEq(HighestBid3, BobBid);
        assertEq(Count3, 3);

        console.log("Vivek Bid", highestBid1);
        console.log("alice Bid", HighestBid2);
        console.log("Bob Bid", HighestBid3);
        console.log("Winner of auction is", HighestBidder3);
    }
}
