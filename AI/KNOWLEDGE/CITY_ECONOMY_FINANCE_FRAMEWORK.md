# Hustle City — Personal Finance, Business Accounting & City Economy Framework

**Document ID:** HC-ECON-FIN-001  
**Status:** Planned / documented. This is an architecture contract, not an implemented database or running economy.  
**Scope:** Reusable financial infrastructure for NPCs, players, households, businesses, banks, financial institutions, districts and city-level funds.

## 1. Design objective

Hustle City needs one connected economy. People earn, receive, hold, move, save, borrow and spend money. Businesses earn revenue, pay expenses and employees, hold cash, deposit money, acquire assets and change ownership. Banks and currency exchanges provide services. District funds receive and spend money. These flows must reconcile through one auditable financial ledger.

Do not create a separate table for every activity. A grocery purchase, rent payment, payroll deposit, business purchase, bank deposit and district grant are different transaction types that reuse shared account, transaction and ledger structures.

## 2. Existing foundations to preserve and extend

The current schema already contains:
- `wallet_accounts`, `wallet_transactions`, and `wallet_entries`: player/crew currency accounts and an append-only money movement ledger.
- `businesses` and `business_ownership`: business identity and player ownership.
- `npc_profiles`, `npc_households`, and `npc_household_members`: NPC and household identity.
- `npc_employment_assignments`: NPC employment history foundation.
- `npc_shopping_transactions` and `npc_shopping_transaction_items`: shopping activity records.
- `cities` and `districts`: city and district geography.

Important limitations discovered:
- Existing wallet accounts support only a player OR a crew, not NPCs, households, businesses, districts or financial institutions.
- The deployed wallet currency constraint supports HUSTLE_MONEY, POKER_CHIPS, WINGS and DIAMONDS.
- Existing `business_ownership` requires a player owner, so autonomous NPC ownership is not supported.
- There are no dedicated banking institutions/branches, personal checking/savings account types, bill schedules, budgets, payroll runs, acquisition contracts or cash-custody transfers.
- Shopping transaction records do not yet constitute a complete accounting ledger for the buyer and seller.

Do not replace or fork the existing wallet ledger. Prefer a backward-compatible extension after dependency and constraint review. Existing player and crew wallet behavior must remain valid. Deployed RLS policies currently allow authenticated users to read their own player wallet accounts/entries/transactions and business catalog records; do not assume deny-all policies on these tables. New NPC/business/district account access must remain server-authorized and must not broaden existing client visibility.

## 3. Currency and value rules

Canonical game value types:
- HUSTLE_MONEY
- POKER_CHIPS
- WINGS
- DIAMONDS

City Keys remain a separate access/entitlement item, not spendable cash and not part of ordinary bank balances.

Do not silently exchange one currency for another. Every exchange requires an explicit exchange transaction, a published/authorized rate, fees where applicable, and balanced source/destination ledger entries. Use integer minor units or a clearly defined integer denomination per currency; never use floating-point values for balances.

## 4. Shared accounting model

### Existing ledger, generalized
Extend the current wallet account model so an account can belong to exactly one supported owner: player, crew, NPC, household, business, district/city fund, or financial institution. Add account purpose/type and optional institution/branch association. Preserve the current player/crew constraints and indexes through a deliberate migration.

Reuse `wallet_transactions` as the transaction header and `wallet_entries` as the append-only ledger, subject to a reviewed extension. Avoid a second competing transaction ledger.

Each posted transaction must:
1. Be idempotent so retries cannot duplicate money.
2. Have a valid transaction type, source and destination context.
3. Create balanced debit/credit entries for each currency involved.
4. Reject insufficient funds unless the account has an explicitly authorized overdraft/credit facility.
5. Be atomic: either all entries post or none do.
6. Never permit a client to set an account balance directly.
7. Preserve reversal/correction history; never silently edit or delete posted financial history.

A transfer between two accounts is one transaction with two or more ledger entries. A purchase is not complete merely because an NPC shopping record exists; the financial settlement must also post, and both sides must reconcile.

### Account purposes
Use account types/configuration rather than one table per account kind:
- cash_on_hand
- checking
- savings
- business_operating
- business_reserve
- payroll
- escrow
- district_fund
- institution_reserve
- loan/credit control accounts where approved

Personal checking and savings are account purposes on the same account structure, not separate tables.

## 5. Small set of specialized supporting records

The following is the proposed additive set. Final DDL comes only after schema/constraint review and isolated migration tests.

| Proposed table | Responsibility |
|---|---|
| `financial_institutions` | Banks, credit unions, currency exchanges, and a citywide central-reserve institution |
| `financial_branches` | Physical branches/kiosks/exchange counters tied to a district and location |
| `financial_bills` | Recurring and one-time obligations for people, households and businesses; due dates, amounts, status and payment history references |
| `financial_budgets` | Period budgets and category limits for people, households, businesses and district funds |
| `payroll_runs` | A business payroll period, approval/status and totals |
| `payroll_items` | Per-employee gross pay, deductions, net pay and settlement reference |
| `business_acquisition_deals` | Listings, offers, counteroffers, due diligence, escrow, closing and failed/cancelled deals |
| `cash_custody_transfers` | Physical cash pickup, carrier/custodian, origin, destination, amount, custody state and bank deposit confirmation |
| `financial_documents` | References and metadata for invoices, receipts, statements, tax records, payroll documents, loan agreements and business records |

This is a target architecture, not a commitment to create all nine tables in one migration. Some may be reduced or folded into existing structures after detailed review. Do not add a generic event table if the existing activity, audit and ledger records already cover the need.

## 6. NPC personal finance

Every adult NPC should have a financial profile through accounts and financial records, regardless of wealth or employment status. Children and dependents can have age-appropriate household/dependent arrangements; do not assume every child independently controls an account.

NPC financial behavior should account for:
- Income: wages, tips, contract/gig work, business distributions, benefits, gifts and other authored sources.
- Accounts: cash on hand, checking and savings; optional credit/loan accounts only when rules permit.
- Obligations: rent/mortgage, utilities, phone, transport, food, insurance, education, debt payments and other life-stage expenses.
- Budgets: weekly/monthly planning, spending categories, savings goals and emergency reserves.
- History: income, spending, deposits, withdrawals, transfers, late payments, debt, account changes and major purchases.
- Life stage: child, student, working adult, caregiver, unemployed, retired and other authored situations.

An NPC's purchase decision checks available funds, upcoming bills, budget, savings goal, urgency, preferences and risk tolerance. Financial hardship can affect choices, but must not reduce every struggling NPC to the same behavior.

## 7. Business finance and workforce

Every operating business needs a financial identity and traceable history:
- Revenue by sales/service type and source district.
- Operating expenses, rent, utilities, suppliers, inventory, maintenance, taxes/fees and insurance.
- Cash on hand, bank deposits, checking/operating and reserve balances.
- Payroll periods, employee pay, deductions, net pay, payment status and employment history.
- Loans/credit only when explicitly modeled and authorized.
- Business documents: receipts, invoices, statements, contracts, tax filings, licenses and payroll records.
- Ownership history, acquisition/sale records, changes in management and closure/insolvency events.

Existing NPC employment assignments remain the employment-history source. Payroll references those assignments; do not create a duplicate employee-history system.

## 8. Autonomous NPC business acquisition

NPCs may independently buy, sell, invest in or start businesses without the player being present. This is a framework capability, not permission to make arbitrary purchases.

A server-side acquisition workflow must:
1. Discover a valid listing or negotiated sale opportunity.
2. Evaluate the business's asking price, financial records, liabilities, lease/property status, staff, operating history and district conditions.
3. Check the NPC's available funds, bills, savings goals, risk tolerance, experience and legal/age eligibility.
4. Support cash purchase, approved financing, partnership or rejection; never invent a loan or partner.
5. Record offer/counteroffer and seller acceptance.
6. Reserve funds or escrow only after validation.
7. Atomically settle the purchase and transfer ownership shares at closing.
8. Preserve previous owners, deal documents, transaction references and acquisition history.
9. Transfer only those debts, contracts, leases and obligations explicitly included in the deal.
10. Trigger post-acquisition setup: management choices, staffing, payroll, operating budget and business strategy.

If funds or approvals are insufficient, the deal fails safely with a reason and no ownership or balance changes. NPC autonomy chooses whether to pursue an opportunity; trusted finance services validate and execute it.

## 9. Banks, currency exchanges and physical cash

Banks and credit unions are physical city institutions with branches distributed across districts. Currency exchanges can operate at designated storefronts, kiosks or financial branches. Each institution and branch has hours, services, fees, cash capacity and operational status.

The city should also have a large central-reserve institution in Downtown, analogous in function to a Federal Reserve-level institution. Its final fictional name, ownership and precise powers remain open for creator approval. It is not an ordinary retail bank and must not be treated as a limitless source of money.

Physical cash is different from an account balance. When a person collects cash from a business or bank, the system records who has custody, the amount, where it came from, where it is going and whether it has been deposited. A cash pickup or delivery must not become a deposit until the receiving institution confirms it.

Cash-in-transit behavior may include authorized employees, couriers or armored transport. Custody transfers require identity, authorization, route/status and handoff records. Theft/loss scenarios, if later approved, must create auditable incidents rather than silently deleting funds.

## 10. District and city economy

All 12 districts participate in the same city economy. District finances are represented by district-owned ledger accounts and tagged transactions, not twelve separate financial schemas.

District-level reporting should calculate:
- Money earned and spent in the district.
- Business revenue/expense totals.
- Payroll paid to district workers.
- Household income and spending where simulation scope allows.
- Deposits, withdrawals and currency exchange volume.
- District-funded services, projects, grants and operating costs.
- Business openings, closures, ownership transfers and vacancies.

A district's money is not an unrelated currency. District funds are accounts in the same ledger, with permissions and spending rules. Citywide reports aggregate district records without double-counting transfers as new economic output.

## 11. Business history and documents

The financial ledger records money events; ownership records and acquisition deals record who owned what and when; employment assignments and payroll records show who worked and what they were paid; financial documents retain references to supporting files.

Documents should be stored as files in an approved storage location, with database metadata/version/reference records. Do not store large document binaries in ordinary JSON fields. Access must be role- and ownership-aware.

## 12. Security, correctness and scale

- All exposed tables require RLS; trusted financial operations are server-side only.
- Never expose service-role credentials to clients.
- Clients submit intent; the server validates, calculates and posts.
- Use idempotency keys and atomic transactions.
- Enforce nonnegative balances unless an explicit credit/overdraft rule exists.
- Use append-only ledger entries and explicit reversals.
- Add indexes for account/time, business/time, NPC/time, district/time, due date/status, payroll period/status and active deal lookup.
- Keep financial amounts as integers in defined currency units.
- Avoid storing computed balances as the sole authority; derive from ledger or maintain a verifiable cached balance.
- Keep simulation history and immutable financial records separate from transient NPC activity state.
- Do not seed production NPCs, bank branches, payroll, businesses or financial accounts until the population and economic balancing plan is approved.

## 13. Framework build order

1. **Schema audit and contract:** inspect all existing constraints, indexes, RLS and transaction behavior. Confirm the shared-ledger extension design.
2. **Account and ledger extension:** add supported owner types, account purposes, currency support and balanced posting/reversal rules; preserve player/crew compatibility.
3. **Personal finance:** bills, budgets, recurring obligations, account lifecycle and NPC spending eligibility.
4. **Business accounting:** operating accounts, revenue/expense classification, business documents and financial reporting.
5. **Payroll:** payroll runs/items linked to employment assignments and settled through the ledger.
6. **Banks and physical cash:** institutions, branches, deposits, withdrawals, currency exchanges and custody handoffs.
7. **Ownership and acquisitions:** NPC-capable business ownership, deal workflow, escrow and atomic closing.
8. **District economy:** district fund accounts, transaction attribution and non-duplicative reporting.
9. **Autonomous decision integration:** NPC routines/goals can propose economic actions; finance services validate and execute them.
10. **Isolated QA:** deterministic fixtures and rollback-only tests; no production population and no playable-game tests.

## 14. Acceptance test groups

- Ledger: balanced entries, idempotency, atomic failure, reversal, currency separation and insufficient-funds rejection.
- Personal: paycheck, checking/savings transfer, cash deposit, rent, recurring bill, late bill, budget limit, emergency savings and age/dependent controls.
- Business: sale revenue, supplier invoice, operating expense, cash collection, bank deposit, payroll expense, tax/fee record and monthly close.
- Payroll: active employee, day off, leave, ended employment, overtime authorization, deductions, failed payment and retry idempotency.
- Banking: multiple branches, branch hours, fees, deposit/withdrawal, exchange rate, exchange fee, unavailable branch and cash capacity.
- Physical cash: pickup authorization, custody handoff, route interruption, failed deposit and confirmed deposit.
- Acquisition: NPC qualifies, cannot afford, offer rejected, counteroffer, financing unavailable, due diligence failure, escrow failure, successful closing, partial ownership and seller history.
- District: district-tagged sales, cross-district purchases, payroll, transfers and city aggregate without double-counting.
- Security: anon/authenticated denied from private financial data and posting functions; service role limited to trusted operations.

## 15. Completion status

This document defines the architecture and intended acceptance criteria. No finance/banking/payroll/acquisition tables or financial posting services are claimed implemented by this document. The current database still has only the earlier player/crew wallet ledger and the existing business/NPC foundations described above.
