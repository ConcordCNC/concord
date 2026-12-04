# Concord (CNC)

**A reserve-based token and decentralized application on BNB Smart Chain.**

Concord is a blockchain application built around a transparent, contract-defined relationship between an internal USDT reserve and the outstanding supply of CNC tokens. Users interact with the deployed smart contract through a non-custodial web interface.

> **Status:** Live on BNB Smart Chain mainnet. The contract is source-verified on BscScan. An independent security audit has not been completed.

## Official links

- Website: https://concordcnc.com
- Token contract on BscScan: https://bscscan.com/address/0x012f972198152a495602800aDEB7e6445dAcf692#code
- Token page: https://bscscan.com/token/0x012f972198152a495602800aDEB7e6445dAcf692
- Tokenomics: https://concordcnc.com/tokenomics
- Trade interface: https://concordcnc.com/trade
- About: https://concordcnc.com/about
- Official Telegram: https://t.me/ConcordCNC
- Founder on X: https://x.com/ConcordFounder
- Support: https://t.me/ConcordCNC_SupportBot
- Contact: contact@concordcnc.com

## Mainnet contracts

| Component | Network | Address |
| --- | --- | --- |
| Concord (CNC) token and application contract | BNB Smart Chain (chain ID 56) | [0x012f972198152a495602800aDEB7e6445dAcf692](https://bscscan.com/address/0x012f972198152a495602800aDEB7e6445dAcf692#code) |
| External USDT (BEP-20) reserve token | BNB Smart Chain | [0x55d398326f99059fF775485246999027B3197955](https://bscscan.com/token/0x55d398326f99059fF775485246999027B3197955) |

The USDT contract is **an external dependency, not a Concord-owned contract**. Concord's CNC token contract also implements the application's reserve accounting and trading operations.

## How Concord works

- The contract maintains an internal USDT reserve.
- The displayed **internal reserve price** is derived from reserve assets divided by outstanding CNC supply (with token decimals accounted for).
- Users can buy and sell CNC directly via the deployed contract.
- Token issuance, retained reserve amounts, token burning and owner allocations follow predefined on-chain rules.
- The contract has an owner-triggered, irreversible wind-down and redemption lifecycle.

The internal reserve price is **not** a guaranteed external market price, a guaranteed redemption amount, or a promise of return.

## Documentation

- [Concord Solidity source](contracts/Concord.sol)
- [Protocol mechanics and tokenomics](docs/tokenomics.md)
- [Contract lifecycle and closing rules](docs/lifecycle.md)
- [Architecture and integration details](docs/architecture.md)
- [Security and verification notes](SECURITY.md)

## Repository scope

This repository publishes project information and protocol documentation. The Solidity contract source supplied by the project is included in [`contracts/Concord.sol`](contracts/Concord.sol). The BscScan verified source remains the authoritative reference for the deployed implementation.

**The repository includes project-supplied Solidity source and documentation, but not the complete web application source.** The GitHub copy has not been independently bytecode-matched against the deployed contract. Verify deployed contract code and behavior on BscScan before relying on this copy.

## Important notice

Concord involves smart-contract, reserve-asset, market and owner-discretion risks. Buying or selling CNC may incur deductions under contract rules. The owner can initiate a closing process; after its defined windows, unredeemed CNC cannot be redeemed through the contract. Read the [lifecycle](docs/lifecycle.md), [tokenomics](docs/tokenomics.md), and published project documentation before interacting.
