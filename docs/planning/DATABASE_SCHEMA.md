# Database Schema

## 1. Design summary

SQLite through Drift is the source of truth. The MVP has one active business in its UI, while every business-owned row carries `business_id`; this permits adding a business switcher later without duplicating tables. UUID text primary keys support stable backup/restore references. Store money in integer paise and quantities as integer thousandths. Never store or compute money as SQLite `REAL` or Dart `double`.

Use ISO `YYYY-MM-DD` text for business dates and UTC epoch milliseconds (`INTEGER`) for timestamps. All tables use foreign keys; enable `PRAGMA foreign_keys = ON` per connection. Soft-archive editable master data. Hard deletion is allowed only for drafts and never for issued invoices or referenced customers/services. Issue/cancel/payment mutations run in SQLite transactions.

`NOT NULL`, defaults, and constraints below are normative. “PK” means primary key; “FK” means foreign key. UUIDs are generated in Dart. Each table also has indexes listed below; the primary key indexes are implicit.

## 2. Tables

### `business_profile`

One row for the initial active business; ownership table for all business data.

| Column | SQLite type | Null/default | Constraints / notes |
|---|---|---|---|
| `id` | TEXT | NOT NULL | PK; UUID |
| `business_name` | TEXT | NOT NULL DEFAULT `''` | Trimmed; required to issue an invoice |
| `phone` | TEXT | NULL | Display/contact text |
| `email` | TEXT | NULL | Validate when nonempty |
| `address_line1` | TEXT | NULL | |
| `address_line2` | TEXT | NULL | |
| `city` | TEXT | NULL | |
| `state_region` | TEXT | NULL | Free-text MVP; later use reviewed state code |
| `postal_code` | TEXT | NULL | |
| `country_code` | TEXT | NOT NULL DEFAULT `'IN'` | ISO-style code; not a tax conclusion |
| `currency_code` | TEXT | NOT NULL DEFAULT `'INR'` | MVP fixed to INR and paise scale 2 |
| `invoice_prefix` | TEXT | NOT NULL DEFAULT `'INV'` | Applies to future numbers; 1–12 printable characters |
| `default_terms` | TEXT | NULL | Snapshot onto future invoice if used |
| `logo_relative_path` | TEXT | NULL | Optional app-managed file path; missing file falls back to text |
| `created_at` | INTEGER | NOT NULL | UTC epoch ms |
| `updated_at` | INTEGER | NOT NULL | UTC epoch ms |

Indexes: none beyond PK. Do not store GST registration as an active MVP field; add versioned tax profile data when GST scope is approved.

### `invoice_sequences`

One monotonically increasing sequence per business. Created alongside the business profile. Keeping it separate makes numbering scope explicit and matches the issue transaction boundary.

| Column | SQLite type | Null/default | Constraints / notes |
|---|---|---|---|
| `business_id` | TEXT | NOT NULL | PK and FK → `business_profile.id` ON DELETE RESTRICT |
| `next_value` | INTEGER | NOT NULL DEFAULT `1` | CHECK `> 0`; incremented in the same transaction as invoice issuance |
| `updated_at` | INTEGER | NOT NULL | UTC epoch ms |

No additional indexes beyond PK.

### `customers`

| Column | SQLite type | Null/default | Constraints / notes |
|---|---|---|---|
| `id` | TEXT | NOT NULL | PK; UUID |
| `business_id` | TEXT | NOT NULL | FK → `business_profile.id` ON DELETE RESTRICT |
| `display_name` | TEXT | NOT NULL | Trimmed, length 1–200 |
| `phone` | TEXT | NULL | Plain text; not unique |
| `email` | TEXT | NULL | Optional; syntax validation in application |
| `address_line1` | TEXT | NULL | |
| `address_line2` | TEXT | NULL | |
| `city` | TEXT | NULL | |
| `state_region` | TEXT | NULL | |
| `postal_code` | TEXT | NULL | |
| `country_code` | TEXT | NULL | Defaults for display from business, not a tax rule |
| `notes` | TEXT | NULL | Not printed unless deliberately selected |
| `is_archived` | INTEGER | NOT NULL DEFAULT `0` | CHECK in (0,1) |
| `created_at` | INTEGER | NOT NULL | UTC epoch ms |
| `updated_at` | INTEGER | NOT NULL | UTC epoch ms |

Indexes: `(business_id, is_archived, display_name COLLATE NOCASE)`; `(business_id, phone)` (non-unique, optional query index).

### `products_services`

MVP labels this screen **Services**; table name remains broad enough for future non-stock product entries. There is no stock quantity in P0.

| Column | SQLite type | Null/default | Constraints / notes |
|---|---|---|---|
| `id` | TEXT | NOT NULL | PK; UUID |
| `business_id` | TEXT | NOT NULL | FK → `business_profile.id` ON DELETE RESTRICT |
| `name` | TEXT | NOT NULL | Trimmed, length 1–200 |
| `description` | TEXT | NULL | |
| `unit_label` | TEXT | NOT NULL DEFAULT `'service'` | Free text, e.g. hour, visit |
| `default_unit_price_paise` | INTEGER | NOT NULL DEFAULT `0` | CHECK `>= 0`; signed 64-bit safe range |
| `kind` | TEXT | NOT NULL DEFAULT `'service'` | CHECK `kind IN ('service','product')`; MVP permits service only in UI |
| `is_archived` | INTEGER | NOT NULL DEFAULT `0` | CHECK in (0,1) |
| `created_at` | INTEGER | NOT NULL | UTC epoch ms |
| `updated_at` | INTEGER | NOT NULL | UTC epoch ms |

Indexes: `(business_id, is_archived, name COLLATE NOCASE)`.

### `invoices`

Base `status` is only `draft`, `issued`, or `cancelled`. Paid, partial, and overdue are derived from payment allocations, due date, and current date. Financial fields are persisted snapshots so later changes to services/profile cannot change history.

| Column | SQLite type | Null/default | Constraints / notes |
|---|---|---|---|
| `id` | TEXT | NOT NULL | PK; UUID |
| `business_id` | TEXT | NOT NULL | FK → `business_profile.id` ON DELETE RESTRICT |
| `customer_id` | TEXT | NULL | FK → `customers.id` ON DELETE SET NULL; null for one-time customer or retained after master deletion |
| `corrects_invoice_id` | TEXT | NULL | FK → `invoices.id` ON DELETE RESTRICT; replacement link, same business enforced by use case |
| `invoice_number` | TEXT | NULL | NULL while draft; required when issued/cancelled; unique per business when non-null |
| `sequence_number` | INTEGER | NULL | Internal allocated sequence; unique per business when non-null |
| `status` | TEXT | NOT NULL DEFAULT `'draft'` | CHECK in (`draft`,`issued`,`cancelled`) |
| `invoice_date` | TEXT | NOT NULL | ISO calendar date |
| `due_date` | TEXT | NULL | ISO calendar date; may precede invoice date only with explicit confirmation/validation policy |
| `currency_code` | TEXT | NOT NULL DEFAULT `'INR'` | Snapshot; MVP INR |
| `seller_name_snapshot` | TEXT | NOT NULL DEFAULT `''` | Frozen at issue |
| `seller_phone_snapshot` | TEXT | NULL | |
| `seller_email_snapshot` | TEXT | NULL | |
| `seller_address_snapshot` | TEXT | NULL | Formatted address snapshot |
| `customer_name_snapshot` | TEXT | NOT NULL | Required to issue, including one-time customer |
| `customer_phone_snapshot` | TEXT | NULL | |
| `customer_email_snapshot` | TEXT | NULL | |
| `customer_address_snapshot` | TEXT | NULL | |
| `terms_snapshot` | TEXT | NULL | Frozen at issue |
| `subtotal_paise` | INTEGER | NOT NULL DEFAULT `0` | Sum of line gross amounts before discounts; CHECK `>= 0` |
| `item_discount_total_paise` | INTEGER | NOT NULL DEFAULT `0` | CHECK `>= 0` |
| `invoice_discount_type` | TEXT | NOT NULL DEFAULT `'none'` | CHECK in (`none`,`fixed`,`percent`) |
| `invoice_discount_input_paise` | INTEGER | NULL | Fixed input; null otherwise |
| `invoice_discount_rate_bps` | INTEGER | NULL | Percentage in basis points, 10000 = 100%; null otherwise |
| `invoice_discount_paise` | INTEGER | NOT NULL DEFAULT `0` | Applied discount after rounding; CHECK `>= 0` |
| `charges_total_paise` | INTEGER | NOT NULL DEFAULT `0` | Sum of adjustments; CHECK `>= 0` |
| `tax_total_paise` | INTEGER | NOT NULL DEFAULT `0` | Zero in MVP; tax detail future extension; CHECK `>= 0` |
| `rounding_adjustment_paise` | INTEGER | NOT NULL DEFAULT `0` | Signed, bounded to ±1 rupee in MVP; explicit display |
| `grand_total_paise` | INTEGER | NOT NULL DEFAULT `0` | CHECK `>= 0`; exact stored total |
| `tax_mode` | TEXT | NOT NULL DEFAULT `'none'` | CHECK in (`none`,`exclusive`,`inclusive`); MVP `none` only |
| `place_of_supply_code` | TEXT | NULL | Future extension only; no MVP tax meaning |
| `cancelled_at` | INTEGER | NULL | UTC epoch ms |
| `cancellation_reason` | TEXT | NULL | Required if cancelled |
| `issued_at` | INTEGER | NULL | UTC epoch ms; required if issued/cancelled |
| `created_at` | INTEGER | NOT NULL | UTC epoch ms |
| `updated_at` | INTEGER | NOT NULL | UTC epoch ms |

Table checks: issued/cancelled requires `invoice_number`, `sequence_number`, `issued_at`; draft has no sequence; cancelled requires `cancelled_at` and nonblank reason. Application/use case additionally prevents issuing without lines/customer/business name and prevents cancelling invoices with payments in MVP.

Indexes/constraints: unique partial index `(business_id, invoice_number) WHERE invoice_number IS NOT NULL`; unique partial `(business_id, sequence_number) WHERE sequence_number IS NOT NULL`; `(business_id, status, invoice_date)`; `(business_id, due_date)`; `(business_id, customer_name_snapshot COLLATE NOCASE)`; `(business_id, customer_id)`.

### `invoice_items`

Each row is an immutable issued line snapshot. Draft rows are mutable. `product_service_id` is nullable so a one-off custom line remains valid if the source catalogue record is archived/deleted.

| Column | SQLite type | Null/default | Constraints / notes |
|---|---|---|---|
| `id` | TEXT | NOT NULL | PK; UUID |
| `invoice_id` | TEXT | NOT NULL | FK → `invoices.id` ON DELETE CASCADE; only draft invoice may be hard-deleted |
| `product_service_id` | TEXT | NULL | FK → `products_services.id` ON DELETE SET NULL |
| `line_order` | INTEGER | NOT NULL | CHECK `>= 0`; unique `(invoice_id,line_order)` |
| `name_snapshot` | TEXT | NOT NULL | Required, 1–200 chars |
| `description_snapshot` | TEXT | NULL | |
| `unit_label_snapshot` | TEXT | NOT NULL DEFAULT `'service'` | |
| `quantity_milli` | INTEGER | NOT NULL | Quantity ×1000; CHECK `> 0` |
| `unit_price_paise` | INTEGER | NOT NULL | CHECK `>= 0` |
| `gross_amount_paise` | INTEGER | NOT NULL DEFAULT `0` | Rounded quantity × unit price; CHECK `>= 0` |
| `discount_type` | TEXT | NOT NULL DEFAULT `'none'` | CHECK in (`none`,`fixed`,`percent`) |
| `discount_input_paise` | INTEGER | NULL | Fixed input, else null |
| `discount_rate_bps` | INTEGER | NULL | 10000 = 100%; else null |
| `discount_paise` | INTEGER | NOT NULL DEFAULT `0` | Applied line discount; CHECK 0..gross |
| `net_before_invoice_discount_paise` | INTEGER | NOT NULL DEFAULT `0` | Gross less line discount; CHECK `>= 0` |
| `invoice_discount_share_paise` | INTEGER | NOT NULL DEFAULT `0` | Pro rata allocated invoice discount; CHECK `>= 0` |
| `taxable_amount_paise` | INTEGER | NOT NULL DEFAULT `0` | Net after discounts; equals net in tax-free MVP |
| `tax_amount_paise` | INTEGER | NOT NULL DEFAULT `0` | Zero in MVP; future detailed components in tax table |
| `line_total_paise` | INTEGER | NOT NULL DEFAULT `0` | Taxable amount + tax; CHECK `>= 0` |
| `created_at` | INTEGER | NOT NULL | |
| `updated_at` | INTEGER | NOT NULL | |

Indexes: unique `(invoice_id,line_order)`; `(product_service_id)`.

### `invoice_adjustments`

P0 uses this for labeled additional charges. It can later represent a credit or tax-classified charge only after explicit product and tax rule design.

| Column | SQLite type | Null/default | Constraints / notes |
|---|---|---|---|
| `id` | TEXT | NOT NULL | PK; UUID |
| `invoice_id` | TEXT | NOT NULL | FK → `invoices.id` ON DELETE CASCADE |
| `kind` | TEXT | NOT NULL DEFAULT `'additional_charge'` | MVP check only `additional_charge` |
| `label_snapshot` | TEXT | NOT NULL | Required, 1–100 chars |
| `amount_paise` | INTEGER | NOT NULL | CHECK `>= 0` |
| `taxable_flag` | INTEGER | NOT NULL DEFAULT `0` | CHECK in (0,1); informational extension, MVP false |
| `created_at` | INTEGER | NOT NULL | |

Index: `(invoice_id)`.

### `payments`

P0 payment means a manually recorded receipt, not a payment processor transaction. Amount/date/method are immutable. A mistaken receipt can be voided with reason and timestamp; the record and allocation remain for history. Voiding reopens the invoice balance. A corrected receipt is entered as a new payment.

| Column | SQLite type | Null/default | Constraints / notes |
|---|---|---|---|
| `id` | TEXT | NOT NULL | PK; UUID |
| `business_id` | TEXT | NOT NULL | FK → `business_profile.id` ON DELETE RESTRICT |
| `customer_id` | TEXT | NULL | FK → `customers.id` ON DELETE SET NULL |
| `payment_date` | TEXT | NOT NULL | ISO calendar date |
| `amount_paise` | INTEGER | NOT NULL | CHECK `> 0` |
| `currency_code` | TEXT | NOT NULL DEFAULT `'INR'` | |
| `method` | TEXT | NOT NULL | CHECK in (`cash`,`bank_transfer`,`upi`,`other`) |
| `reference` | TEXT | NULL | User-entered reference; treat as sensitive PII |
| `note` | TEXT | NULL | |
| `status` | TEXT | NOT NULL DEFAULT `'recorded'` | CHECK in (`recorded`,`voided`); void is an append-preserving correction |
| `voided_at` | INTEGER | NULL | UTC epoch ms; required when `status='voided'` |
| `void_reason` | TEXT | NULL | Required and nonblank when voided |
| `idempotency_key` | TEXT | NOT NULL | UUID unique per business to prevent double-submit |
| `created_at` | INTEGER | NOT NULL | UTC epoch ms |
| `updated_at` | INTEGER | NOT NULL | UTC epoch ms |

Indexes: `(business_id, payment_date)`; `(customer_id, payment_date)`; unique `(business_id,idempotency_key)`.

Table check: `status='recorded'` requires `voided_at` and `void_reason` to be NULL; `status='voided'` requires non-NULL `voided_at` and a trimmed nonblank `void_reason`. Once voided, status/reason are immutable.

### `payment_allocations`

Separate allocations allow a future advance/unapplied receipt or a single receipt split across invoices without changing the payment record shape. P0 UI allocates each payment to exactly one invoice immediately.

| Column | SQLite type | Null/default | Constraints / notes |
|---|---|---|---|
| `id` | TEXT | NOT NULL | PK; UUID |
| `payment_id` | TEXT | NOT NULL | FK → `payments.id` ON DELETE RESTRICT |
| `invoice_id` | TEXT | NOT NULL | FK → `invoices.id` ON DELETE RESTRICT |
| `amount_paise` | INTEGER | NOT NULL | CHECK `> 0` |
| `created_at` | INTEGER | NOT NULL | UTC epoch ms |

Constraints/indexes: unique `(payment_id,invoice_id)`; `(invoice_id)`; application transaction enforces sum of allocations ≤ payment amount, invoice is issued and not cancelled, same business/customer, and allocated invoice total ≤ grand total. SQLite row-level CHECK cannot enforce those aggregate conditions alone. Allocations remain when a payment is voided but are excluded from active paid/balance totals by joining only `payments.status='recorded'`.

### `app_settings`

Business-scoped settings. Keep only non-secret preference values; never store backup keys/passphrases.

| Column | SQLite type | Null/default | Constraints / notes |
|---|---|---|---|
| `business_id` | TEXT | NOT NULL | FK → `business_profile.id` ON DELETE CASCADE |
| `setting_key` | TEXT | NOT NULL | Part of composite PK; allowlisted keys only |
| `value_json` | TEXT | NOT NULL | Versioned small JSON scalar/object |
| `created_at` | INTEGER | NOT NULL | UTC epoch ms |
| `updated_at` | INTEGER | NOT NULL | UTC epoch ms |

PK `(business_id,setting_key)`. P0 keys: `theme_mode`, `sort_preferences`, `onboarding_complete`. Invoice prefix and currency remain in `business_profile`.

## 3. Relationships

```mermaid
erDiagram
  BUSINESS_PROFILE ||--o{ CUSTOMERS : owns
  BUSINESS_PROFILE ||--o{ PRODUCTS_SERVICES : owns
  BUSINESS_PROFILE ||--o{ INVOICES : owns
  BUSINESS_PROFILE ||--|| INVOICE_SEQUENCES : numbers
  BUSINESS_PROFILE ||--o{ PAYMENTS : owns
  BUSINESS_PROFILE ||--o{ APP_SETTINGS : configures
  CUSTOMERS o|--o{ INVOICES : referenced_by
  PRODUCTS_SERVICES o|--o{ INVOICE_ITEMS : source_for
  INVOICES ||--|{ INVOICE_ITEMS : contains
  INVOICES ||--o{ INVOICE_ADJUSTMENTS : includes
  PAYMENTS ||--|{ PAYMENT_ALLOCATIONS : allocated_by
  INVOICES ||--o{ PAYMENT_ALLOCATIONS : receives
  INVOICES o|--o{ INVOICES : corrects
```

## 4. Integrity, deletion, and transaction rules

- Hard-delete only a draft invoice and its child lines/adjustments in one transaction. Do not reuse any number (drafts do not receive numbers).
- Issued/cancelled invoices are immutable and retained indefinitely unless a future explicit retention/export policy is approved. Never `ON DELETE CASCADE` from customer/service/business into issued invoices.
- Customers/services use `is_archived`; referenced source IDs may be set null only if a master is truly removed under a future migration. Snapshot fields remain complete.
- Issue transaction: verify draft and active business/customer, validate all child rows, calculate totals, read/increment business sequence, snapshot seller/customer/service data, set number/status/timestamp, persist line/charge snapshots, commit. Unique indexes protect against a race.
- Payment transaction: insert payment with unique idempotency key, verify issued invoice/current due, insert allocation, verify aggregate sums, commit. Any failure rolls back both rows.
- Cancellation transaction: verify invoice is issued and has zero allocated payments, store reason/time and status. Keep number and lines.
- Aggregate `amount_paid_paise` is derived from allocations belonging to `recorded` payments. It is intentionally not duplicated on `invoices`; dashboard balances should use one shared query/read model.
- DB-level checks enforce local bounds; use cases enforce cross-row and state conditions. Add triggers only if equivalent constraints are maintained and migration-tested.

## 5. Invoice totals storage and calculation alignment

`subtotal_paise = Σ gross_amount_paise`. `item_discount_total_paise = Σ discount_paise`. Invoice discount is applied after line discounts and allocated across eligible net lines; per-line `invoice_discount_share_paise` sums exactly to `invoice_discount_paise`. `charges_total_paise = Σ invoice_adjustments.amount_paise`. `tax_total_paise = 0` in P0. `grand_total_paise = subtotal - item_discount_total - invoice_discount + charges + tax + rounding_adjustment`.

Store final totals and per-line calculation outputs at issuance for auditability and consistent PDF output. Draft totals may be recomputed whenever lines change. The engine rules and worked values are normative in [INVOICE_ENGINE.md](INVOICE_ENGINE.md).

## 6. Future GST extension (not a compliance claim)

Schema extension should add versioned fields/tables through migration rather than reinterpret old invoices:

- Business tax profile: registration status, GSTIN, registered state/region code, legal/trade name, effective date.
- Invoice tax context: `place_of_supply_code`, supply type (intra/interstate/export/other after product/legal review), tax-inclusive/exclusive mode, registration snapshots, and tax calculation engine version.
- Catalogue/line identifiers: nullable HSN/SAC snapshot, tax category/rate snapshot, unit of measure code.
- `invoice_item_taxes`: `id`, `invoice_item_id`, component (`cgst`,`sgst`,`igst`,`cess`,`other`), rate in basis points, taxable base paise, tax paise, and jurisdiction metadata snapshot.
- Potential `invoice_adjustment_taxes` or tax attribution model for taxable charges.
- Preserve line `taxable_amount_paise`, `tax_amount_paise`, invoice tax total, and snapshots already available.

CGST+SGST versus IGST requires a validated jurisdiction/place-of-supply decision; HSN/SAC and tax-inclusive pricing require jurisdiction-specific rules and output review. The future schema extension alone does not establish correct tax calculation, statutory readiness, filing support, or compliance. No GST UI/calculation is in P0.

## 7. Migrations and backup compatibility

Start Drift `schemaVersion` at 1. Every schema change increments the version and defines forward migration steps. Tests create a DB at each supported prior version, migrate it, then check foreign keys, indexes, preserved snapshots, and representative queries. Never edit a migration already shipped. Backup manifest includes its own format version and originating DB schema version; restore migrations happen in a staging DB before replacement. Reject a newer unsupported backup without touching active data.

## 8. Multiple-business choice

The data model consistently includes `business_id`, sequence is stored per profile, and unique numbering is per business. This makes future multiple-business support a clean addition. P0 still creates/selects exactly one profile and does not expose a business switcher. Avoid cross-business foreign-key mistakes by validating ownership in use cases and by testing restore/index constraints. If implementation cost reveals composite foreign keys are needed for hard DB enforcement, add them before release rather than relaxing business isolation.
