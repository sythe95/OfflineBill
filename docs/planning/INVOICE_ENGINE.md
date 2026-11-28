# Invoice Calculation Engine

## 1. Purpose and scope

This document defines the single source of truth for financial calculations. The engine is a pure Dart domain service: it accepts validated integer-based inputs and returns immutable calculation results. UI previews, stored draft totals, issued snapshots, dashboard balance, and PDF output must use these results; none may independently recalculate with floating point.

MVP targets INR with two fractional currency digits, represented as integer paise. GST is disabled in MVP. Tax sections below specify extension rules that require separate legal/product validation; they do not claim GST compliance.

## 2. Numeric representation and rounding

- `Money`: signed 64-bit integer paise. User input is parsed from a decimal string; reject more than two fractional digits rather than silently round input.
- `Quantity`: positive integer thousandths (`quantity_milli`); user input supports up to three fractional digits. Example: `1.250` → 1250.
- `Rate`: nonnegative integer paise per quantity unit.
- `Rate basis points`: integer where 10,000 means 100.00%; 1,800 means 18.00%.
- Intermediate products use checked integer arithmetic (`BigInt` or explicit overflow-safe routines), then verify the result fits signed 64-bit paise before persistence.
- For nonnegative amount division, round to the nearest paise, ties upward (half-up): `roundHalfUp(n / d) = floor((2*n + d) / (2*d))`. No binary floating point or locale formatted value is accepted as calculation input.
- No automatic nearest-rupee rounding in MVP. `roundingAdjustmentPaise` is zero unless a future reviewed rule explicitly adds it. Store it separately and display it whenever nonzero.

## 3. MVP order of operations

For each line, in stable line order:

1. Compute gross line amount: `roundHalfUp(quantityMilli × unitPricePaise / 1000)`.
2. Compute item discount. Fixed discount is in paise; percentage discount is `roundHalfUp(gross × discountRateBps / 10000)`. Clamp is not allowed: validation rejects discount above gross. `none` gives zero.
3. Compute `lineNet = gross - itemDiscount`.

Across invoice:

4. `subtotal = sum(gross)`; `itemDiscountTotal = sum(itemDiscount)`; `netBeforeInvoiceDiscount = sum(lineNet)`.
5. Compute invoice discount from `netBeforeInvoiceDiscount`: fixed amount, or `roundHalfUp(net × invoiceDiscountRateBps / 10000)`. Reject discount above net.
6. Allocate invoice discount across lines proportionally to `lineNet`, using largest remainder in paise so allocations sum exactly to invoice discount. Ties use line order then stable line ID. A zero net base can only have zero invoice discount.
7. `taxableBase[line] = lineNet - allocatedInvoiceDiscount`. MVP has no tax, so `tax[line] = 0`.
8. Sum labeled additional charges. Each is a nonnegative paise amount, has a required label, and is not taxable in MVP.
9. `grandTotal = subtotal - itemDiscountTotal - invoiceDiscount + chargesTotal + taxTotal + roundingAdjustment`.
10. Reject arithmetic overflow or a negative total. A zero total is valid.
11. Payments are not part of invoice total: `amountPaid = sum(active payment allocations)` and `balanceDue = grandTotal - amountPaid`. Reject payment allocation above balance; balance cannot be negative.

Formula summary:

```text
gross_i       = round_half_up(quantity_i × unit_price_i)
line_net_i    = gross_i − item_discount_i
invoice_disc  = discount(net_before_invoice_discount)
base_i        = line_net_i − proportional_share(invoice_disc, line_net_i)
grand_total   = Σ(gross_i − item_discount_i) − invoice_disc + charges + tax + rounding
amount_paid   = Σ(allocated payment amounts)
balance_due   = grand_total − amount_paid
```

## 4. Deterministic allocation of invoice discounts

Given eligible nonnegative line weights `w_i` and invoice discount `D`:

1. `baseShare_i = floor(D × w_i / Σw)` and `remainder_i = (D × w_i) mod Σw` using integer/BigInt operations.
2. Compute leftover paise `D - ΣbaseShare_i`.
3. Give one paise at a time to lines sorted by descending remainder, then ascending `lineOrder`, then ascending stable ID.
4. The resulting allocations sum to `D`, and no allocation exceeds a line's eligible weight if `D ≤ Σw`.

This rule avoids order-dependent repeated rounding and makes PDF/restore results deterministic.

## 5. Discounts and additional charges

- Line and invoice discounts can each be `none`, fixed paise, or percentage basis points.
- Percentages are in `[0, 10000]`; fixed discounts are in `[0, eligible base]`.
- Item discounts apply before invoice discount. Invoice discount is applied once to the sum after item discounts.
- Additional charges are applied after both discounts and before future tax only if a later tax rule marks them taxable. In MVP all charges are tax-free and added after discount.
- Each charge has a user-defined label and explicit amount. No hidden delivery/round-off charges.
- Store both user input type/value and applied rounded paise in snapshots to make calculation intent auditable.

## 6. Future tax extension (not active in MVP)

The engine contract should accept tax policy only through a versioned `TaxContext` and return per-line tax components. No tax is inferred from customer state or a text label. The product must separately define jurisdiction rules, tax registration, place of supply, HSN/SAC, rounding, exemptions, and output before enabling this path.

Proposed exclusive pricing: after discounts, apply each component rate to its allocated taxable base: `componentTax = roundHalfUp(taxableBase × rateBps / 10000)`. Sum component taxes deterministically, then add to base. For a validated intra-state case there may be CGST and SGST; for a validated inter-state case IGST; the engine must not choose between them without a validated policy decision.

Proposed inclusive pricing for a single combined rate: `taxableBase = roundHalfUp(inclusiveAmount × 10000 / (10000 + combinedRateBps))`; `taxTotal = inclusiveAmount - taxableBase`. For multiple tax components, calculate the combined base once and allocate resulting tax among components proportionally by rate using largest remainder. Preserve the entered inclusive price as the customer-facing total. These equations are generic design proposals and require legal/tax review before use.

Tax must be computed on a clearly defined base after discounts. Future policy must state whether additional charges are taxable and how invoice-level discounts are apportioned across tax rates. Tax-engine version and all rate/base/component amounts must be snapshotted per invoice line. Old invoice snapshots are never recalculated when tax rules change.

## 7. Worked examples

All values below are INR; internal totals are paise.

### Example A — standard single service line

`2.000 hours × ₹500.00` → `2000 × 50000 / 1000 = 100000 paise` = ₹1,000.00. No discount, charge, or tax. Total ₹1,000.00.

### Example B — decimal quantity and paise rounding

`1.500 visits × ₹10.00` → `1500 × 1000 / 1000 = 1500 paise` = ₹15.00, exact. For a boundary example, `0.500 × ₹1.01` → 50.5 paise, half-up to 51 paise = ₹0.51.

### Example C — multiple items

Line 1: `2 × ₹12.50 = ₹25.00`; line 2: `1 × ₹30.00 = ₹30.00`. Subtotal ₹55.00; no discounts/charges/tax; grand total ₹55.00.

### Example D — item percentage discount

Line gross ₹15.00 and 10% item discount: `1500 × 1000 / 10000 = 150` paise. Line net ₹13.50. With no other lines/adjustments, total ₹13.50.

### Example E — fixed invoice discount across lines

Line nets are ₹6.00 and ₹4.00. Fixed invoice discount ₹2.00. Shares are ₹1.20 and ₹0.80; bases become ₹4.80 and ₹3.20. Sum after invoice discount = ₹8.00.

### Example F — additional charge

Subtotal ₹1,000.00, item discount ₹100.00, labeled travel charge ₹50.00. No invoice discount/tax. Total = `1000 - 100 + 50 = ₹950.00`.

### Example G — zero-value invoice

One service line, quantity 1, unit price zero. Grand total ₹0.00, paid ₹0.00, balance ₹0.00. It may be issued; payment entry is disabled and displayed state is “No amount due” or Paid with zero balance, not Overdue.

### Example H — partial and full payments

Invoice total ₹1,000.00. Allocation ₹300.00 → paid ₹300.00, balance ₹700.00, Partially paid. Later allocation ₹700.00 → paid ₹1,000.00, balance ₹0.00, Paid. Attempts to allocate ₹700.01 in the first state are rejected.

### Example I — invoice discount allocation rounding

Two eligible line nets are 1 paise and 2 paise; invoice discount is 1 paise. Floors allocate 0 each. Remainders are 1 and 2; the second line receives the leftover 1 paise. Allocations sum to exactly 1 paise and line order is a deterministic tie-breaker if remainders match.

## 8. Calculation test cases

These cases are acceptance fixtures for automated Dart unit tests. Tests are required by the user task and belong in the roadmap; they are not being run as part of this documentation task.

| Case | Input | Expected result / assertion |
|---|---|---|
| Basic invoice | 1 × ₹100.00 | Subtotal/total ₹100.00, no tax |
| Decimal quantity | 1.250 × ₹80.00 | Line total ₹100.00 |
| Fractional paise boundary | 0.500 × ₹1.01 | 51 paise using half-up |
| Multiple items | 2 × ₹12.50; 1 × ₹30.00 | Subtotal ₹55.00 |
| Item fixed discount | ₹10.00 line, ₹2.50 discount | Net ₹7.50 |
| Item percent discount | ₹15.00 line, 10% | Discount ₹1.50, net ₹13.50 |
| Invoice fixed discount | ₹6 + ₹4 lines, ₹2 discount | line shares ₹1.20/₹0.80; total ₹8 |
| Invoice percent discount | ₹100, 12.5% (1250 bps) | Discount ₹12.50, total ₹87.50 |
| Excess discount | ₹10 base, ₹10.01 fixed discount | Validation failure, no persisted change |
| Additional charge | ₹1,000 − ₹100 discount + ₹50 charge | Total ₹950 |
| Zero-value invoice | One line, zero price | Total/paid/balance zero; no payment allowed |
| Partial payment | Total ₹1,000, allocation ₹300 | Paid ₹300, balance ₹700, partial state |
| Full payment | Total ₹1,000, allocation ₹1,000 | Paid ₹1,000, balance zero |
| Overpayment | Total ₹1,000, allocation ₹1,000.01 | Reject atomically |
| Duplicate submit | Same idempotency key twice | One payment/allocation only |
| Void payment | Total ₹1,000, recorded payment ₹300; void with reason | Retain payment/allocation; active paid ₹0, balance ₹1,000; missing reason rejected |
| Invoice discount remainders | Eligible weights 1 and 2 paise; discount 1 paise | One paise allocated to second line deterministically |
| Quantity rounding | 0.500 × ₹1.01 | 51 paise; same across locale/restart |
| Overflow | Inputs whose product exceeds supported amount | Explicit validation failure, never wrap/negative total |
| Cancelled invoice | Positive allocations exist | Cancellation denied in MVP |
| Future tax exclusive | Base ₹100, hypothetical 18% | 1800 paise tax, ₹118 total only in tax-engine tests after feature approval |
| Future tax inclusive | Gross ₹118, hypothetical 18% | Base ₹100, tax ₹18 only in tax-engine tests after feature approval |

## 9. Invariants

1. Every persisted amount and discount is integer paise; every persisted quantity is integer thousandths.
2. Each line total and invoice total are nonnegative and fit signed 64-bit range.
3. Sum of item discounts ≤ subtotal; invoice discount ≤ net after item discounts.
4. Sum of per-line invoice discount allocations equals invoice discount exactly.
5. `grandTotal = subtotal - itemDiscountTotal - invoiceDiscount + charges + tax + roundingAdjustment`.
6. Sum of allocations ≤ payment amount and sum allocated to an invoice ≤ invoice grand total.
7. `balanceDue = grandTotal - amountPaid`, never negative.
8. Tax in P0 equals zero; nonzero GST is impossible through the MVP UI.
9. The same normalized input always yields identical output regardless of device locale, screen, or database query order.
