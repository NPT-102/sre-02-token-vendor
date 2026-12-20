pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT
import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";
contract Vendor is Ownable {
    YourToken public immutable yourToken;
    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    uint256 public constant tokensPerEth = 100;
    event BuyTokens(address indexed buyer, uint256 amountOfETH, uint256 amountOfTokens);
    event SellTokens(address indexed seller, uint256 amountOfTokens, uint256 amountOfETH);
    error InvalidEthAmount();
    error InvalidTokenAmount();
    error InsufficientVendorTokenBalance(uint256 available, uint256 required);
    error InsufficientVendorEthBalance(uint256 available, uint256 required);
    error EthTransferFailed(address to, uint256 amount);

    function buyTokens() external payable {
        if (msg.value == 0) revert InvalidEthAmount();
        uint256 amount = msg.value * tokensPerEth;
        uint256 stock = yourToken.balanceOf(address(this));
        if (stock < amount) revert InsufficientVendorTokenBalance(stock, amount);
        require(yourToken.transfer(msg.sender, amount));
        emit BuyTokens(msg.sender, msg.value, amount);
    }
    function _send(address to, uint256 amount) private {
        (bool ok,) = payable(to).call{value: amount}("");
        if (!ok) revert EthTransferFailed(to, amount);
    }
    function withdraw() public onlyOwner {
        _send(msg.sender, address(this).balance);
    }
    function sellTokens(uint256 amount) public {
        if (amount == 0) revert InvalidTokenAmount();
        uint256 value = amount / tokensPerEth;
        uint256 cash = address(this).balance;
        if (cash < value) revert InsufficientVendorEthBalance(cash, value);
        require(yourToken.transferFrom(msg.sender, address(this), amount));
        _send(msg.sender, value);
        emit SellTokens(msg.sender, amount, value);
    }
}
