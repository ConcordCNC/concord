# Concord contract lifecycle

Concord's deployed contract has explicit lifecycle phases. The owner has the authority to initiate closing; the code **does not require proof of an emergency or particular cause**.

## CIRCULATION

- Buy and sell functions are available under the contract's ordinary rules.
- The owner can initiate closing through the designated contract method.

## WIND_DOWN — first 90 days after closing begins

- New token purchases stop.
- Selling remains available under the normal deductions.

## REDEMPTION — days 90 to 180

- New token purchases remain unavailable.
- Sellers may redeem their proportional reserve value without the usual sale deductions.

## CLOSED — from day 180

- Contract buy/sell and redemption operations cease.
- The owner can withdraw reserve assets remaining unclaimed after the redemption windows expire.
- Ordinary CNC transfers and voluntary burns can remain possible, but they do not reopen redemption.

Closing begins **when the owner triggers it**, not at contract deployment or the project's public launch. Starting closing is irreversible under the published design.

These windows **do not automatically redeem** tokens held in a wallet. Holders must take permitted actions within the available timeframes.

See https://concordcnc.com/about and the published documentation and verified [contract source](https://bscscan.com/address/0x012f972198152a495602800aDEB7e6445dAcf692#code).

> This document is a plain-language overview; it does not supersede the deployed smart contract.
