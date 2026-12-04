# Concord tokenomics

Concord (CNC) is a BEP-20 token on BNB Smart Chain with an internal reserve denominated in USDT (BEP-20).

## Contract and units

- CNC contract: `0x012f972198152a495602800aDEB7e6445dAcf692`
- External USDT contract: `0x55d398326f99059fF775485246999027B3197955`
- CNC decimals: **6**
- USDT decimals: **18** on BNB Smart Chain

## Internal reserve price

The displayed **internal reserve price** is the reserve balance divided by outstanding CNC supply, with token decimal normalization. This is an internal accounting ratio and may differ from any external trading price.

## Purchase during CIRCULATION

- 100% of USDT paid enters the contract reserve.
- From the calculated theoretical CNC issuance: **97.5%** is minted to the buyer, **0.5%** to the owner, and **2%** is **not minted**.
- The unminted 2% is not a burn of already-existing CNC.
- For initial supply of zero, the published contract rules use a bootstrap theoretical amount of **10,000 CNC per 1 USDT**, before allocations.

## Sale during CIRCULATION and WIND_DOWN

For an ordinary holder:

- The seller receives **97.5%** of calculated proportional USDT reserve value.
- **2.5%** of that reserve value remains in the contract.
- Of the sold CNC, **99.5%** is burned and **0.5%** is transferred to the owner.

Owner sales follow distinct contract rules: **98%** of calculated reserve value is paid and **100%** of the sold owner's CNC is burned.

## REDEMPTION phase

During REDEMPTION, sellers receive **100%** of the calculated proportional reserve value and **100%** of sold CNC is burned, subject to the contract's actual on-chain execution and available reserve.

## Read the verified contract

The verified deployed Solidity source is available on [BscScan](https://bscscan.com/address/0x012f972198152a495602800aDEB7e6445dAcf692#code). For operational parameters and behavior, the deployed contract is authoritative.

Additional information: https://concordcnc.com/tokenomics

> **Risk notice:** The reserve ratio is not a guaranteed market price or guaranteed financial return. Transactions have network costs, and smart-contract and reserve-asset risks remain.
