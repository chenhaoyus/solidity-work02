// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract BeggingContract is Ownable{

    event Donate(address donater, uint256 value);
    
    mapping(address => uint256) donateMap;

    constructor() Ownable(msg.sender){
    }

    function donate() external payable {
        donateMap[msg.sender] += msg.value;
        emit Donate(_msgSender(), msg.value);
    }


    function withdraw(address payable owner) external onlyOwner{
       (bool success, ) = owner.call{value: address(this).balance}("");
       require(success, "Call failed");
    }

    function getDonation (address from) external view returns (uint256){
        return donateMap[from];
    }
}