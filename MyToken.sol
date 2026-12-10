// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts@5.4.0/token/ERC20/ERC20.sol";

contract MyToken is ERC20 {

    uint8 private immutable _customDecimals;

    constructor(
        string memory tokenName,
        string memory tokenSymbol,
        uint8 tokenDecimals,
        uint256 initialSupply,
        address initialRecipient
    ) ERC20(tokenName, tokenSymbol) {

        require(tokenDecimals <= 18, "Decimals exceed limit");
        require(initialSupply > 0, "Supply must be positive");
        require(initialRecipient != address(0), "Invalid recipient");

        _customDecimals = tokenDecimals;

        uint256 multiplier = 10 ** uint256(tokenDecimals);

        require(
            initialSupply <= type(uint256).max / multiplier,
            "Supply overflow"
        );

        uint256 totalAmount = initialSupply * multiplier;

        _mint(initialRecipient, totalAmount);
    }

    function decimals()
        public
        view
        override
        returns (uint8)
    {
        return _customDecimals;
    }
}
