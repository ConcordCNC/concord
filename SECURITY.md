# Security and verification

## Verified deployment

The mainnet Concord (CNC) contract is publicly verified on [BscScan](https://bscscan.com/address/0x012f972198152a495602800aDEB7e6445dAcf692#code).

**Source verification does not constitute a security audit.** Concord has not published an independent third-party audit report, and this repository must not be interpreted as one.

## Risks to review

- Smart-contract implementation and integration risks
- Risks associated with the external USDT reserve asset
- The difference between internal reserve price and any external trading price
- Buy/sell allocations and deductions, as defined in the verified contract
- The owner's ability to trigger the irreversible closing lifecycle
- The possibility that holders who do not redeem during the prescribed windows lose the ability to redeem through the contract

See [Tokenomics](docs/tokenomics.md) and [Lifecycle](docs/lifecycle.md).

## Reporting an issue

Please report suspected issues privately through the [official support bot](https://t.me/ConcordCNC_SupportBot) or by email to **contact@concordcnc.com**.

Do not post exploit details publicly before contacting project support. No bug bounty, compensation, or response-time guarantee is implied by this notice.
