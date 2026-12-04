# Architecture and integrations

## Deployment

- **Network:** BNB Smart Chain mainnet (chain ID **56**)
- **Application contract and token:** [Concord (CNC)](https://bscscan.com/address/0x012f972198152a495602800aDEB7e6445dAcf692#code)
- **External asset used for the reserve:** [USDT (BEP-20)](https://bscscan.com/token/0x55d398326f99059fF775485246999027B3197955)
- **Application:** https://concordcnc.com
- **Trade interface:** https://concordcnc.com/trade

Concord's application and CNC token logic reside in the **same deployed smart contract**. The reserve token contract is a dependency and is **not owned or maintained by Concord**.

## User interaction

1. The user connects an EVM-compatible non-custodial wallet on BNB Smart Chain.
2. For a buy transaction, the user authorizes an amount of USDT using the token's allowance/approval mechanism.
3. The user submits the buy operation separately, or submits a sell operation for held CNC.
4. The smart contract executes predefined calculations on-chain, with the wallet approving each transaction.

Users need BNB to pay network transaction fees. Quotes displayed in the interface are estimates until a transaction is executed.

## Web application

The project website uses React, TypeScript, Vite, Wagmi and Viem and is hosted on Cloudflare Pages. The frontend is a user interface for the deployed contract; it is **not** a separate mainnet contract.

## Repository scope

This repository publishes protocol documentation and references the verified mainnet contract. It does **not** currently publish the full website source or a complete buildable version of the deployed Solidity source. Do not treat this documentation as a standalone audit.

## Verification

- Verified deployed source: https://bscscan.com/address/0x012f972198152a495602800aDEB7e6445dAcf692#code
- Project documentation: https://concordcnc.com
