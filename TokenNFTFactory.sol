// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./MyToken.sol";
import "./MyNFT.sol";
import "./TokenToNFT.sol";

contract TokenNFTFactory {
    struct ProjectConfig {
        string tokenName;
        string tokenSymbol;
        uint256 initialSupply;
        string nftName;
        string nftSymbol;
        uint256 startingTokenId;
        uint256 maxNFTSupply;
        uint256 tokensPerNFT;
    }

    struct Project {
        address tokenAddress;
        address nftAddress;
        address marketplaceAddress;
    }

    mapping(address => Project[]) public userProjects;

    event ProjectCreated(
        address indexed creator,
        address tokenAddress,
        address nftAddress,
        address marketplaceAddress
    );

    function createProject(ProjectConfig calldata config)
        external
        returns (address, address, address)
    {
        MyToken token = new MyToken(
            config.tokenName,
            config.tokenSymbol,
            msg.sender,
            config.initialSupply
        );

        MyNFT nft = new MyNFT(
            config.nftName,
            config.nftSymbol,
            config.startingTokenId,
            config.maxNFTSupply
        );

        TokenToNFT marketplace = new TokenToNFT(
            address(token),
            address(nft),
            config.tokensPerNFT
        );

        nft.transferOwnership(address(marketplace));

        userProjects[msg.sender].push(
            Project(address(token), address(nft), address(marketplace))
        );

        emit ProjectCreated(msg.sender, address(token), address(nft), address(marketplace));

        return (address(token), address(nft), address(marketplace));
    }

    function getProjectCount(address user) public view returns (uint256) {
        return userProjects[user].length;
    }
}
