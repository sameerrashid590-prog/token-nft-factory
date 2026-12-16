# Token NFT Factory

Deploy an ERC-20 token, ERC-721 NFT and token-funded NFT marketplace in one transaction. Each creator can deploy and track multiple projects.

## Contracts

- MyToken.sol: 18-decimal ERC-20 with configurable initial supply and owner-only additional minting.
- MyNFT.sol: ERC-721 with configurable starting ID and maximum supply.
- TokenToNFT.sol: Configurable token price per NFT and reentrancy protection.
- TokenNFTFactory.sol: Deploys and connects the contracts, transfers NFT ownership to the marketplace, and records project addresses.

## Usage

Deploy TokenNFTFactory in Remix using Solidity 0.8.20 or compatible and OpenZeppelin 5.4.0. Enable optimization and check compiled deployment size.

Call createProject with a configuration tuple, for example:

```
["Sameer Token","SAM",1000,"Sameer NFT","SNFT",100,50,5]
```

Read the ProjectCreated event or userProjects(creator, index) for the deployed addresses. Use getProjectCount(creator) to count projects. Approve the marketplace to spend 5000000000000000000 token base units for this example, then call mintWithTokens on the marketplace.

## Limitations

Educational implementation. Collected marketplace payments cannot be withdrawn. Extreme starting NFT IDs may cause arithmetic overflow during minting. Compilation, deployment size and runtime behavior of this revision have not been verified.
