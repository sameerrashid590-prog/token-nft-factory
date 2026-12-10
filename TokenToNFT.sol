// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts@5.4.0/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts@5.4.0/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts@5.4.0/token/ERC20/extensions/IERC20Metadata.sol";
import "@openzeppelin/contracts@5.4.0/access/Ownable.sol";
import "@openzeppelin/contracts@5.4.0/utils/ReentrancyGuard.sol";

interface IMarketplaceNFT {
    function mintNFT(address to) external returns (uint256);
}

contract TokenToNFT is Ownable, ReentrancyGuard {

    using SafeERC20 for IERC20;

    IERC20 public immutable paymentToken;
    IMarketplaceNFT public immutable nftContract;

    uint256 public immutable mintPrice;
    uint256 public totalMinted;

    event NFTPurchased(
        address indexed buyer,
        uint256 indexed tokenId,
        uint256 price
    );

    constructor(
        address tokenAddress,
        address nftAddress,
        uint256 tokensPerNFT,
        address projectCreator
    )
        Ownable(projectCreator)
    {
        require(tokenAddress != address(0), "Invalid token");
        require(nftAddress != address(0), "Invalid NFT");
        require(projectCreator != address(0), "Invalid creator");
        require(tokensPerNFT > 0, "Price must be positive");

        paymentToken = IERC20(tokenAddress);
        nftContract = IMarketplaceNFT(nftAddress);

        uint8 tokenDecimals =
            IERC20Metadata(tokenAddress).decimals();

        require(tokenDecimals <= 18, "Unsupported decimals");

        uint256 multiplier = 10 ** uint256(tokenDecimals);

        require(
            tokensPerNFT <= type(uint256).max / multiplier,
            "Price overflow"
        );

        mintPrice = tokensPerNFT * multiplier;
    }

    function mintWithTokens() external nonReentrant {

        paymentToken.safeTransferFrom(
            msg.sender,
            address(this),
            mintPrice
        );

        uint256 tokenId = nftContract.mintNFT(msg.sender);

        totalMinted++;

        emit NFTPurchased(
            msg.sender,
            tokenId,
            mintPrice
        );
    }
}
