pragma solidity 0.7.0;

import "./IERC20.sol";
import "./IMintableToken.sol";
import "./IDividends.sol";
import "./SafeMath.sol";

contract Token is IERC20, IMintableToken, IDividends {
  // ------------------------------------------ //
  // ----- BEGIN: DO NOT EDIT THIS SECTION ---- //
  // ------------------------------------------ //
  using SafeMath for uint256;
  uint256 public totalSupply;
  uint256 public decimals = 18;
  string public name = "Test token";
  string public symbol = "TEST";
  mapping (address => uint256) public balanceOf;
  // ------------------------------------------ //
  // ----- END: DO NOT EDIT THIS SECTION ------ //  
  // ------------------------------------------ //

  mapping(address => mapping(address => uint256)) private allowances;
  mapping(address => uint256) private withdrawableDividends;
  address[] private tokenHolders;
  mapping(address => uint256) private holderIndexPlusOne;

  function _addHolder(address holder) private {
    if (balanceOf[holder] > 0 && holderIndexPlusOne[holder] == 0) {
      tokenHolders.push(holder);
      holderIndexPlusOne[holder] = tokenHolders.length;
    }
  }

  function _removeHolder(address holder) private {
    uint256 indexPlusOne = holderIndexPlusOne[holder];
    if (balanceOf[holder] == 0 && indexPlusOne != 0) {
      uint256 index = indexPlusOne.sub(1);
      uint256 lastIndex = tokenHolders.length.sub(1);

      if (index != lastIndex) {
        address lastHolder = tokenHolders[lastIndex];
        tokenHolders[index] = lastHolder;
        holderIndexPlusOne[lastHolder] = index.add(1);
      }

      tokenHolders.pop();
      holderIndexPlusOne[holder] = 0;
    }
  }

  function _syncHolder(address holder) private {
    if (balanceOf[holder] > 0) {
      _addHolder(holder);
    } else {
      _removeHolder(holder);
    }
  }

  function _transferTokens(address from, address to, uint256 value) private {
    require(to != address(0), "invalid recipient");

    balanceOf[from] = balanceOf[from].sub(value, "insufficient balance");
    balanceOf[to] = balanceOf[to].add(value);

    _syncHolder(from);
    _syncHolder(to);
  }

  // IERC20

  function allowance(address owner, address spender) external view override returns (uint256) {
    return allowances[owner][spender];
  }

  function transfer(address to, uint256 value) external override returns (bool) {
    _transferTokens(msg.sender, to, value);
    return true;
  }

  function approve(address spender, uint256 value) external override returns (bool) {
    allowances[msg.sender][spender] = value;
    return true;
  }

  function transferFrom(address from, address to, uint256 value) external override returns (bool) {
    allowances[from][msg.sender] = allowances[from][msg.sender].sub(value, "insufficient allowance");
    _transferTokens(from, to, value);
    return true;
  }

  // IMintableToken

  function mint() external payable override {
    require(msg.value > 0, "missing deposit");

    balanceOf[msg.sender] = balanceOf[msg.sender].add(msg.value);
    totalSupply = totalSupply.add(msg.value);

    _syncHolder(msg.sender);
  }

  function burn(address payable dest) external override {
    uint256 amount = balanceOf[msg.sender];
    require(amount > 0, "nothing to burn");

    balanceOf[msg.sender] = 0;
    totalSupply = totalSupply.sub(amount);

    _syncHolder(msg.sender);

    (bool success, ) = dest.call{ value: amount }("");
    require(success, "eth transfer failed");
  }

  // IDividends

  function getNumTokenHolders() external view override returns (uint256) {
    return tokenHolders.length;
  }

  function getTokenHolder(uint256 index) external view override returns (address) {
    if (index == 0 || index > tokenHolders.length) {
      return address(0);
    }

    return tokenHolders[index.sub(1)];
  }

  function recordDividend() external payable override {
    require(msg.value > 0, "missing dividend");
    require(totalSupply > 0, "no holders");

    uint256 currentSupply = totalSupply;
    uint256 numHolders = tokenHolders.length;

    for (uint256 i = 0; i < numHolders; i = i.add(1)) {
      address holder = tokenHolders[i];
      uint256 payout = msg.value.mul(balanceOf[holder]).div(currentSupply);
      withdrawableDividends[holder] = withdrawableDividends[holder].add(payout);
    }
  }

  function getWithdrawableDividend(address payee) external view override returns (uint256) {
    return withdrawableDividends[payee];
  }

  function withdrawDividend(address payable dest) external override {
    uint256 amount = withdrawableDividends[msg.sender];
    withdrawableDividends[msg.sender] = 0;

    if (amount == 0) {
      return;
    }

    (bool success, ) = dest.call{ value: amount }("");
    require(success, "eth transfer failed");
  }
}
