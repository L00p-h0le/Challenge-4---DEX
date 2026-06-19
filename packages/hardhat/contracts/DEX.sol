// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20; //Do not change the solidity version as it negatively impacts submission grading

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract DEX {
    /////////////////
    /// Errors //////
    /////////////////

    // Errors go here
    error DexAlreadyInitialized();
    error TokenTransferFailed();
    error InvalidEthAmount();
    error InvalidTokenAmount();
    error InsufficientTokenBalance(uint256 available, uint256 required);
    error InsufficientTokenAllowance(uint256 available, uint256 required);
    error EthTransferFailed(address to, uint256 amount);
    error InsufficientLiquidity(uint256 available, uint256 required);

    //////////////////////
    /// State Variables //
    //////////////////////

    IERC20 public immutable token;
    uint public totalLiquidity;
    mapping(address => uint) public liquidity;

    ////////////////
    /// Events /////
    ////////////////

    // Events go here...
    event EthToTokenSwap(address swapper, uint256 tokenOutput, uint256 ethInput);
    event TokenToEthSwap(address swapper, uint256 tokensInput, uint256 ethOutput);
    event LiquidityProvided(address liquidityProvider, uint256 liquidityMinted, uint256 ethInput, uint256 tokensInput);
    event LiquidityRemoved(address liquidityRemover, uint256 liquidityWithdrawn, uint256 tokensOutput, uint256 ethOutput);

    ///////////////////
    /// Constructor ///
    ///////////////////

    constructor(address tokenAddr) {
        token = IERC20(tokenAddr);
    }

    ///////////////////
    /// Functions /////
    ///////////////////

    function init(uint256 tokens) public payable returns (uint256 initialLiquidity) {
        // Your code here...
        if(totalLiquidity != 0) revert DexAlreadyInitialized();

        initialLiquidity = address(this).balance;
        totalLiquidity = initialLiquidity;
        liquidity[msg.sender] = initialLiquidity;

        if(!token.transferFrom(msg.sender , address(this) , tokens )) revert TokenTransferFailed();

        return initialLiquidity;
    }

    function price(uint256 xInput, uint256 xReserves, uint256 yReserves) public pure returns (uint256 yOutput) {
        // Your code here...

        uint xInputWithFee = xInput * 997;
        uint numerator = xInputWithFee * yReserves;
        uint denominator = (xReserves * 1000) + xInputWithFee;

        yOutput = numerator / denominator;

        return yOutput; 
    }

    function getLiquidity(address lp) public view returns (uint256 lpLiquidity) {
        // Your code here...
        return liquidity[lp];
    }

    function ethToToken() public payable returns (uint256 tokenOutput) {
        // Your code here...
        if(msg.value == 0) revert InvalidEthAmount();

        uint ethReserve = address(this).balance - msg.value;
        uint tokenReserve = token.balanceOf(address(this));

        tokenOutput = price(msg.value , ethReserve , tokenReserve);

        if(!token.transfer(msg.sender, tokenOutput)) revert TokenTransferFailed();
        emit EthToTokenSwap(msg.sender, tokenOutput , msg.value);
        return tokenOutput;
        
    }

    function tokenToEth(uint256 tokenInput) public returns (uint256 ethOutput) {
        // Your code here...
        if(tokenInput == 0) revert InvalidTokenAmount();

        uint ethReserve = address(this).balance;
        uint tokenReserve = token.balanceOf(address(this));
        
        if(token.balanceOf(msg.sender) < tokenInput) revert InsufficientTokenBalance(token.balanceOf(msg.sender) , tokenInput);
        ethOutput = price(tokenInput , tokenReserve , ethReserve);
        if(!token.transferFrom(msg.sender, address(this), tokenInput)) revert TokenTransferFailed();

        (bool success,) = msg.sender.call{value: ethOutput}("");
        if(!success) revert EthTransferFailed(msg.sender , ethOutput);
        emit TokenToEthSwap(msg.sender, tokenInput, ethOutput);
        return ethOutput;
    }

    function deposit() public payable returns (uint256 tokensDeposited) {
        // Your code here...
        if(msg.value == 0) revert InvalidEthAmount();

        uint ethReserve = address(this).balance - msg.value;
        uint tokenReserve= token.balanceOf(address(this));

        uint balance = token.balanceOf(msg.sender);

        tokensDeposited = (msg.value * tokenReserve / ethReserve) + 1;
        if(balance < tokensDeposited) revert InsufficientTokenBalance(balance , tokensDeposited);

        uint liquidityMinted = (msg.value * totalLiquidity) / ethReserve;
        liquidity[msg.sender] += liquidityMinted;
        totalLiquidity += liquidityMinted;

        if(!token.transferFrom(msg.sender, address(this) , tokensDeposited)) revert TokenTransferFailed();
        emit LiquidityProvided(msg.sender, liquidityMinted, msg.value, tokensDeposited);
        return tokensDeposited;

    }

    function withdraw(uint256 amount) public returns (uint256 ethAmount, uint256 tokenAmount) {
        // Your code here...
        uint256 availableLp = liquidity[msg.sender];
        if (availableLp < amount) revert InsufficientLiquidity(availableLp, amount);
        uint256 ethReserve = address(this).balance;
        uint256 tokenReserve = token.balanceOf(address(this));

        uint256 ethWithdrawn = amount * ethReserve / totalLiquidity;
        uint256 tokensWithdrawn = amount * tokenReserve / totalLiquidity;

        liquidity[msg.sender] -= amount;
        totalLiquidity -= amount;

        (bool sent, ) = payable(msg.sender).call{ value: ethWithdrawn }("");
        if (!sent) revert EthTransferFailed(msg.sender, ethWithdrawn);
        if (!token.transfer(msg.sender, tokensWithdrawn)) revert TokenTransferFailed();

        emit LiquidityRemoved(msg.sender, amount, tokensWithdrawn, ethWithdrawn);
        return (ethWithdrawn, tokensWithdrawn);
    }
}
