// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts@5.4.0/token/ERC20/ERC20.sol";

contract MyToken is ERC20 {
    address public owner;

    constructor(string memory tokenName, string memory tokenSymbol, address tokenOwner, uint256 initialSupply)
        ERC20(tokenName, tokenSymbol)
    {
        owner = tokenOwner;
        _mint(owner, initialSupply * 10 ** decimals());
    }

    function mint(uint256 amount) public {
        require(msg.sender == owner, "Only owner");
        _mint(msg.sender, amount * 10 ** decimals());
    }
}
