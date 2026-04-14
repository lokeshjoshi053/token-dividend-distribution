# Solidity Interview Task

This project implements the `Token.sol` smart contract for the interview exercise and verifies the behavior with the provided Hardhat test suite.

## What Was Solved

The required logic in `contracts/Token.sol` was completed so the contract now supports:

- minting ERC-20 style tokens by depositing ETH
- burning the caller's full token balance in exchange for ETH
- direct transfers and allowance-based transfers
- recording ETH dividends for current token holders
- preserving previously earned dividends even after a holder transfers or burns tokens
- efficient tracking of active token holders with non-zero balances

## How It Works

### 1. Minting

Users call `mint()` and send ETH with the transaction.

- The deposited ETH amount is added to the caller's token balance.
- `totalSupply` increases by the same amount.
- The holder is added to the active holder list if their balance becomes non-zero.

This behaves similarly to a wrapped ETH token.

### 2. Burning

Users call `burn(address payable dest)`.

- The contract burns the caller's entire token balance.
- `totalSupply` is reduced by that amount.
- The same amount of ETH is sent to `dest`.
- If the holder's balance becomes zero, they are removed from the active holder list.

### 3. Transfers

The token supports standard ERC-20 style movement:

- `transfer(address to, uint256 value)`
- `approve(address spender, uint256 value)`
- `transferFrom(address from, address to, uint256 value)`

Whenever balances change, the contract updates the active holder list so only non-zero holders remain tracked.

### 4. Dividend Recording

Anyone can call `recordDividend()` and send ETH to the contract.

- The contract loops over the current active token holders.
- Each holder receives a proportional dividend allocation based on:

`holderBalance / totalSupply`

- The payout is stored in `withdrawableDividends[holder]`.

Dividend amounts are assigned at the time the dividend is recorded.

### 5. Dividend Withdrawal

Holders can later call `withdrawDividend(address payable dest)`.

- Their accumulated dividend amount is read
- Their withdrawable balance is reset to zero
- The ETH is transferred to `dest`

If a holder earned dividends earlier, those dividends remain withdrawable even if they no longer hold tokens later.

## Holder Tracking Design

To keep holder management efficient, the contract uses:

- `address[] private tokenHolders`
- `mapping(address => uint256) private holderIndexPlusOne`

This makes it possible to:

- add a holder only when their balance becomes non-zero
- remove a holder in constant time by swapping with the last array element
- avoid expensive full-array shifts

Only active holders are included in:

- `getNumTokenHolders()`
- `getTokenHolder(uint256 index)`

The holder lookup is implemented with a 1-based index because that is what the tests expect.

## Files

- Main implementation: [`contracts/Token.sol`](/Users/lokeshjoshi/Documents/Code%20Bases/Test/SolidityTest/contracts/Token.sol)
- Test suite: [`test/token.test.js`](/Users/lokeshjoshi/Documents/Code%20Bases/Test/SolidityTest/test/token.test.js)
- Submission notes: [`SUBMISSION.md`](/Users/lokeshjoshi/Documents/Code%20Bases/Test/SolidityTest/SUBMISSION.md)

## How To Run

From the project directory:

```bash
npm install
npm run test
```

## Verification

The project was verified by running:

```bash
npm run test
```

Result:

```text
11 passing
```

## Notes

- Required Node version in the project: `v20+`
- Hardhat is included as a dev dependency
- In this workspace, the tests passed even though Hardhat warned about using Node `v25.8.1`

## Loom Submission

If you are submitting this task, add your Loom recording link below:

`<insert Loom link here>`
