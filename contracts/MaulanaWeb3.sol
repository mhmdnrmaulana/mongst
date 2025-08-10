// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract MaulanaWeb3 is ERC721, Ownable {
    uint256 public nextTokenId;
    mapping(uint256 => uint256) public tokenIdToPrice;

    constructor() ERC721("MaulanaWeb3 Token", "MNFT") Ownable(msg.sender) {}

    function mintAndList(uint256 price) public onlyOwner {
        uint256 tokenId = nextTokenId;
        _safeMint(msg.sender, tokenId);
        tokenIdToPrice[tokenId] = price;
        nextTokenId++;
    }

    function purchase(uint256 tokenId) public payable {
        try this.ownerOf(tokenId) {
            uint256 price = tokenIdToPrice[tokenId];
            require(price > 0, "This token is not for sale");
            require(msg.value >= price, "Insufficient ETH amount sent");

            address owner = ownerOf(tokenId);

            payable(owner).transfer(price);

            if (msg.value > price) {
                payable(msg.sender).transfer(msg.value - price);
            }

            _transfer(owner, msg.sender, tokenId);
        } catch {
            revert("Token does not exist");
        }
    }
}