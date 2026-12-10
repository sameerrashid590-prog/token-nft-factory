// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./MyToken.sol";
import "./MyNFT.sol";
import "./TokenToNFT.sol";

contract TokenNFTFactory {

    struct ProjectConfig {
        string tokenName;
        string tokenSymbol;
        uint8 tokenDecimals;
        uint256 initialSupply;
        string nftName;
        string nftSymbol;
        uint256 startingTokenId;
        uint256 maxNFTSupply;
        uint256 tokensPerNFT;
    }

    struct Project {
        address creator;
        address tokenAddress;
        address nftAddress;
        address marketplaceAddress;
    }

    Project[] private projects;

    mapping(address => uint256[]) private userProjectIds;

    event ProjectCreated(
        uint256 indexed projectId,
        address indexed creator,
        address tokenAddress,
        address nftAddress,
        address marketplaceAddress
    );

    function createProject(
        ProjectConfig calldata config
    )
        external
        returns (
            address tokenAddress,
            address nftAddress,
            address marketplaceAddress
        )
    {
        require(
            bytes(config.tokenName).length > 0,
            "Empty token name"
        );

        require(
            bytes(config.tokenSymbol).length > 0,
            "Empty token symbol"
        );

        require(
            bytes(config.nftName).length > 0,
            "Empty NFT name"
        );

        require(
            bytes(config.nftSymbol).length > 0,
            "Empty NFT symbol"
        );

        require(
            config.tokenDecimals <= 18,
            "Invalid decimals"
        );

        require(
            config.initialSupply > 0,
            "Invalid token supply"
        );

        require(
            config.maxNFTSupply > 0,
            "Invalid NFT supply"
        );

        require(
            config.tokensPerNFT > 0,
            "Invalid NFT price"
        );

        uint256 multiplier =
            10 ** uint256(config.tokenDecimals);

        require(
            config.initialSupply <=
                type(uint256).max / multiplier,
            "Token supply overflow"
        );

        require(
            config.tokensPerNFT <=
                type(uint256).max / multiplier,
            "NFT price overflow"
        );

        require(
            config.startingTokenId <=
                type(uint256).max - config.maxNFTSupply,
            "NFT ID overflow"
        );

        MyToken token = new MyToken(
            config.tokenName,
            config.tokenSymbol,
            config.tokenDecimals,
            config.initialSupply,
            msg.sender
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
            config.tokensPerNFT,
            msg.sender
        );

        nft.transferOwnership(address(marketplace));

        require(
            nft.owner() == address(marketplace),
            "NFT ownership setup failed"
        );

        require(
            address(marketplace.paymentToken()) ==
                address(token),
            "Token connection failed"
        );

        require(
            address(marketplace.nftContract()) ==
                address(nft),
            "NFT connection failed"
        );

        require(
            marketplace.owner() == msg.sender,
            "Marketplace owner mismatch"
        );

        require(
            marketplace.mintPrice() ==
                config.tokensPerNFT * multiplier,
            "Price configuration failed"
        );

        tokenAddress = address(token);
        nftAddress = address(nft);
        marketplaceAddress = address(marketplace);

        uint256 projectId = projects.length;

        projects.push(
            Project({
                creator: msg.sender,
                tokenAddress: tokenAddress,
                nftAddress: nftAddress,
                marketplaceAddress: marketplaceAddress
            })
        );

        userProjectIds[msg.sender].push(projectId);

        emit ProjectCreated(
            projectId,
            msg.sender,
            tokenAddress,
            nftAddress,
            marketplaceAddress
        );

        return (
            tokenAddress,
            nftAddress,
            marketplaceAddress
        );
    }

    function getProjectCount()
        external
        view
        returns (uint256)
    {
        return projects.length;
    }

    function getProject(uint256 projectId)
        external
        view
        returns (Project memory)
    {
        require(
            projectId < projects.length,
            "Project does not exist"
        );

        return projects[projectId];
    }

    function getProjectsByCreator(address creator)
        external
        view
        returns (uint256[] memory)
    {
        return userProjectIds[creator];
    }
}
