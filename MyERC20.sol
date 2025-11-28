// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract MyERC20 is IERC20, ReentrancyGuard, Ownable{

    mapping (address => uint256) balances;

    mapping (address => mapping (address => uint256)) approveInfo;

    constructor() Ownable(msg.sender){
        balances[msg.sender] = 0;
    }

    function mint(address account, uint256 value) external onlyOwner {
        require(account != address(0), "ERC20: mint to the zero address");
        balances[account] += value;
        emit Transfer(address(0), account, value);
    }

    function totalSupply() external view returns (uint256){}

    function balanceOf(address account) external view returns (uint256){
        return balances[account];
    }

    function transfer(address to, uint256 value) nonReentrant  external returns (bool){
        address from = msg.sender;

        require(to != address(0), "ERC20: transfer to the zero address");
        require(balances[from] >= value, "ERC20: transfer amount exceeds balance");

        balances[from] -= value;
        uint256 toValue = balances[to];
        toValue += value;
        balances[to] = toValue;

        emit Transfer(from, to, value);
        return true;
    }

    function allowance(address owner, address spender) external view returns (uint256){
        return approveInfo[owner][spender];
    }

    function approve(address spender, uint256 value) external returns (bool){
        approveInfo[msg.sender][spender] = value;
        emit Approval(msg.sender, spender, value);
        return true;
    }

    function transferFrom(address from, address to, uint256 value) nonReentrant  external returns (bool){
        require(from != address(0), "ERC20: transfer to the zero address");
        require(to != address(0), "ERC20: transfer to the zero address");
        
        uint256 quota = approveInfo[from][msg.sender];
        if(quota >= value){
            approveInfo[from][msg.sender] -= value;
            
            if(balances[from] > value){
                balances[from] -= value;
                uint256 toValue = balances[to];
                toValue += value;
                balances[to] = toValue;

                emit Transfer(from, to, value);
                return true;
            }

            return false;

        }else{
            return false;
        }
    }
}