// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts@5.4.0/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts@5.4.0/access/Ownable.sol";

contract MyNFT is ERC721, Ownable {

    uint256 public nextTokenId;
    uint256 public immutable maxSupply;
    uint256 public totalMinted;

    constructor(
        string memory nftName,
        string memory nftSymbol,
        uint256 startingTokenId,
        uint256 maxNFTSupply
    )
        ERC721(nftName, nftSymbol)
        Ownable(msg.sender)
    {
        require(maxNFTSupply > 0, "Supply must be positive");

        require(
            startingTokenId <= type(uint256).max - maxNFTSupply,
            "Token ID range overflow"
        );

        nextTokenId = startingTokenId;
        maxSupply = maxNFTSupply;
    }

    function mintNFT(address to)
        external
        onlyOwner
        returns (uint256)
    {
        require(
            totalMinted < maxSupply,
            "Maximum NFT supply reached"
        );

        uint256 tokenId = nextTokenId;

        nextTokenId++;
        totalMinted++;

        _safeMint(to, tokenId);

        return tokenId;
    }
}
