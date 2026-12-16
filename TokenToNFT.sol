// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./MyToken.sol";
import "./MyNFT.sol";
import "@openzeppelin/contracts@5.4.0/utils/ReentrancyGuard.sol";

contract TokenToNFT is ReentrancyGuard {
    MyToken public paymentToken;
    MyNFT public nftContract;
    uint256 public mintPrice;
    uint256 public totalMinted;

    constructor(address tokenAddress, address nftAddress, uint256 tokensPerNFT) {
        require(tokensPerNFT > 0, "Invalid price");
        paymentToken = MyToken(tokenAddress);
        nftContract = MyNFT(nftAddress);
        mintPrice = tokensPerNFT * 10 ** 18;
    }

    function mintWithTokens() external nonReentrant {
        require(paymentToken.transferFrom(msg.sender, address(this), mintPrice), "Payment failed");
        nftContract.mintNFT(msg.sender);
        totalMinted++;
    }
}
