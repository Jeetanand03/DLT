# LandLedger — RWA tokenisation MVP

## Windows quick start
1. Extract ZIP. Start Docker Desktop (Linux containers).
2. Open PowerShell in this folder. Run `docker compose up --build` (internet required to download dependencies).
3. Open http://localhost:3000. No local Node or MetaMask needed. Keep terminal open.
4. Run tests in another terminal: `docker compose exec rwa npm test`.
5. Stop with Ctrl+C. Restart resets the in-memory blockchain and history. Do not use real money.

## Demo sequence
Use the operation console; actor is the signing account. Quantity is an integer; price is INRC per land unit.
1. Firm: Issue land, Land A, quantity 1000, price 100. Firm: Create listing, property ID 1, quantity 1000, price 100.
2. Investor A: Acquire listing 1, quantity 100. A: Create listing, property 1, quantity 40, price 120. B: Acquire listing 2, quantity 20. Verify firm 900, A 80, B 20.
3. Issuer: Free stablecoin mint, target A, quantity 10000; repeat for B. Firm: Enable paid market.
4. A: Acquire listing 1, quantity 10. Firm receives 1000 INRC. B: Acquire listing 2, quantity 5; A receives 600 INRC.
5. A: Redeem land, property 1, quantity 2; firm pays 200 INRC. Issuer: Freeze A; A attempts paid purchase and fails; issuer unfreezes A. A: Free stablecoin redemption, quantity 100.
6. Show receipt hashes and balances. Run tests. Record actual outcomes, not expected outcomes as if verified.

## Phase 3 — actual Fineract adapter (requires separately running Fineract)
Use official Apache Fineract deployment instructions: https://github.com/apache/fineract and https://fineract.apache.org/ . Set up an INR savings product and active savings accounts for firm, issuer, A and B. Deposit simulated fiat into investor accounts and issuer reserve as appropriate. This repository does not provision Fineract or accounts automatically.
Set `.env` (copy `.env.example` if missing):
```
FINERACT_URL=http://host.docker.internal:8080/fineract-provider/api/v1
BANK_USER=mifos
BANK_PASSWORD=your-local-password
BANK_TENANT=default
BANK_ACCOUNTS=1,2,3,4
```
Replace IDs with actual savings account IDs in role order. URL must match your deployment; use trusted TLS if HTTPS is required. Restart with `docker compose up --build --force-recreate`. Verify accounts via http://localhost:3000/api/bank/2 and /api/bank/1. Investor A: Buy stablecoins with fiat, quantity 1000; then Sell stablecoins for fiat, quantity 200. Verify Fineract account transactions and on-chain balances. Free mint/burn disabled in banking mode. Start a fresh chain for Phase 3; do not mix free supply with reserve-backed supply.
Bank transfers use Fineract accounttransfers API. API compatibility and actual banking execution are unverified. If an operation fails after a possible debit/burn, inspect `docker compose exec rwa cat bank-journal.jsonl` and both ledgers before any retry. Manual reconciliation required; no automatic recovery or request-level idempotency. Do not restart during settlement. Journal is container-local and may be lost on recreation.

## Limitations / security
Local-only demo with server-controlled Ganache accounts and role selector, no authentication, no persistence, no external wallet, no production key custody. Express and plain browser JS chosen to reduce setup. Listings are non-escrowed; stale listings fail atomically, and multiple listings can exceed seller holdings. No legal land title, real fiat or actual peg guarantee. Contract approvals are separate transactions; DvP settlement itself is atomic. No independent audit. Dependencies are pinned directly but no generated lockfile because network unavailable during authoring. Tests supplied but not executed in authoring environment. Do not deploy publicly.
