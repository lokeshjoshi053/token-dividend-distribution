# Solidity Interview Task Submission

## Candidate Task

Implement the required logic in `contracts/Token.sol` so that the provided Hardhat test suite passes.

The contract behavior required by the prompt and tests is:

- Users can mint ERC-20 tokens by depositing ETH.
- Users can burn their full token balance and receive the equivalent ETH back.
- Token balances can be transferred directly and indirectly via allowances.
- ETH dividends can be recorded and distributed proportionally to current token holders.
- Dividend entitlements remain attached to the holder address that earned them, even if that holder later transfers or burns tokens.
- The contract must efficiently track the active token holders with non-zero balances.

## What Was Implemented

All required code was implemented in `contracts/Token.sol`.

### ERC-20 functionality

- `allowance`
- `approve`
- `transfer`
- `transferFrom`

### Mint / Burn functionality

- `mint()` mints tokens equal to the ETH deposited.
- `burn(address payable dest)` burns the caller's full balance and sends the equivalent ETH to `dest`.

### Dividend functionality

- `recordDividend()` records an ETH dividend and assigns payouts proportionally across current holders.
- `getWithdrawableDividend(address)` returns the accrued dividend balance for an address.
- `withdrawDividend(address payable dest)` withdraws the caller's accrued dividend to `dest`.

### Token holder tracking

To keep holder tracking gas-efficient, the implementation uses:

- An `address[]` array of current non-zero-balance holders
- A mapping of holder address to array index plus one

This allows efficient add/remove operations when balances change due to:

- minting
- transferring
- burning

## Design Notes

### Holder list behavior

Only addresses with a non-zero token balance are included in the holder list returned by:

- `getNumTokenHolders()`
- `getTokenHolder(uint256 index)`

The holder index is implemented as **1-based**, matching the test expectations.

### Dividend accounting behavior

Dividend payouts are assigned at the time `recordDividend()` is called.

This means:

- If a holder later transfers tokens away, they still keep previously accrued dividends.
- If a holder later burns tokens, they still keep previously accrued dividends.
- Future dividends are only based on balances at the time of each new `recordDividend()` call.

### ETH transfers

ETH payouts for burns and dividend withdrawals are sent using low-level `call`, with success checks.

## Files Changed

- `contracts/Token.sol`

## Test Verification

The provided test suite was executed with:

```bash
npm run test
```

Result:

```text
11 passing (335ms)
```

Covered test behaviors include:

- default token metadata
- minting
- burning
- direct transfers
- allowance-based transfers
- empty dividend rejection
- correct holder tracking after mint / burn / transfer
- proportional dividend assignment
- compounding dividend rounds
- dividend withdrawal before later payouts
- dividend withdrawal after a holder no longer owns tokens

## Environment Notes

- Project path: `SolidityTest/`
- Package manager: `npm`
- Test framework: `Hardhat`
- Local Node version used during verification: `v25.8.1`

Hardhat emitted a warning that Node `v25.8.1` is not an officially supported version for this project, but the full test suite still passed successfully in this environment.

## How To Reproduce

From the project root:

```bash
cd SolidityTest
npm install
npm run test
```

## Loom Video

The prompt asks for a short Loom recording demonstrating:

- how the solution works
- expected behavior
- actual behavior during testing

This markdown file documents the implementation and the verified test result. A Loom link can be added here before submission:

`<insert Loom link here>`
