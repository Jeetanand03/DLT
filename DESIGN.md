# Design report — LandLedger
## Objective
Demonstrate fractional real estate issuance, primary/secondary trading, stablecoin management and simulated bank settlement.
## Architecture
Browser → Express API → ethers.js → Ganache Ethereum EVM → Solidity contracts. Express → Fineract REST API → savings account ledger. Blockchain is authoritative for token balances. No MongoDB required for this MVP. Four local signers represent firm, issuer and two investors.
## Contracts
Land: ERC-1155, one ID per property, firm-only issuance, fixed redemption price. Cash: ERC-20, issuer-only mint/freeze/burn with holder allowance and unique operation references. Market: listings, cancellation, one-way switch from free to paid mode, atomic purchases and redemptions. OpenZeppelin standard implementations, SafeERC20 and reentrancy protection.
## Sequences
Phase 1: Firm issues → approves marketplace → lists → investor claims → investor lists → second investor claims. No payment.
Phase 2: Issuer mints → investor approves payment → market validates listing and decrements remaining → stablecoin transfer → land transfer → receipt. Any failure reverts settlement. Redemption reverses asset and payment directions at fixed price, subject to treasury liquidity. Frozen accounts cannot send or receive stablecoins.
Phase 3: Investor request → Fineract transfer to issuer → mint → receipt. Reverse: holder approves burn → issuer burns → Fineract transfer to investor. Independent systems cannot share EVM atomicity. Journal records progress and uncertain outcomes for manual reconciliation. Production requires durable saga, unique request IDs, recovery worker, reserve reconciliation and secure signer custody.
## Testing
Provided automated test covers issuance, free primary/secondary trades, paid primary trade, freeze rollback and land redemption. Additional manual tests: paid secondary trade, insufficient balance, stale listing, unauthorised issuance, fiat transfer and failure reconciliation. No test results claimed until executed.
## Scope and limitations
See README. This is a simulation, not legal ownership or a regulated stablecoin. Fineract requires external deployment and active accounts. No production readiness claim.
