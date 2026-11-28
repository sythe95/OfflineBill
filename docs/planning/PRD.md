# Product Requirements Document

## 1. Product vision

### Problem

Small service businesses need to issue professional invoices, keep track of who has paid, and find customer and invoice details quickly. A paid bookkeeping app can be more than they need, while cloud registration and subscription gates make basic invoicing dependent on a vendor account and internet access.

### Product

Build a free, open-source Android application for a small business owner to keep one business's customer, service, invoice, and receipt records on the device. Core tasks must work in airplane mode. The app has no mandatory login, hosted backend, subscription, ads, or telemetry. It produces shareable invoices and portable backups without sending business data to an application server.

### Initial target user

An owner-operator of a small service business, initially in India, who uses an Android phone, bills clients for work or services, accepts cash/bank/UPI payments outside the app, and needs to know what remains unpaid. GST registration and filing are not required for the initial release.

### Core value proposition and distinction

- Create and share an invoice without creating an account or connecting to the internet.
- Track partial and completed payments against the amount due.
- Keep customer and service records locally and make a restorable, encrypted backup.
- Offer a focused interface for basic invoicing rather than a broad accounting suite.
- Use an open-source codebase and a documented, portable local data format.

### Non-goals

- GST registration, statutory tax calculations, e-invoice/IRN, tax filing, or compliance claims in MVP.
- Inventory, stock movement, purchasing, suppliers, expenses, payroll, ledgers, or bank reconciliation.
- Hosted accounts, multi-device sync, cloud backup, payment processing, payment links, or a server API.
- Ads, analytics, crash telemetry that includes user data, subscriptions, or licensing gates.
- Desktop/web application, thermal printer optimization, barcode scanning, or proprietary data imports.
- Reproducing third-party branding, assets, proprietary layouts, or exact interaction patterns.

## 2. Scope of this document

This document records the requirements for the initial release. See the project README for features added since then.

## 3. Personas and primary workflows

### Persona A: owner creating an invoice

Mira runs a small repair and consulting service, uses an Android phone, and may have no connectivity while visiting a client.

1. From Home, choose **New invoice**.
2. Choose an existing customer or create a customer inline; optionally continue with a one-time customer name only if the user explicitly selects “One-time customer.”
3. Add one or more services from the catalogue, or enter a one-off line description and rate.
4. Enter quantity, unit price, optional line discount, invoice discount, and optional clearly labeled additional charges.
5. Review subtotal, discounts, charges, total, and amount due. Save as draft or issue the invoice.
6. Issuing assigns a unique invoice number and freezes the invoice's financial and customer/item snapshots. Generate the PDF locally and share through Android's system share sheet.
7. Reopen the invoice to record a later payment or view the remaining balance.

### Persona B: adding a customer

1. Open Customers and tap **Add customer**.
2. Enter a required display name and optional phone, email, billing address, and notes.
3. Validate basic formats without requiring a network lookup. Save locally.
4. The customer appears in customer search and invoice selection immediately. Archiving hides them from ordinary selection while preserving their history.

### Persona C: managing products/services

1. Open Services and tap **Add service**.
2. Enter a required name, optional description, default unit label, and default unit price.
3. Save; the service is available to add to an invoice. Editing its current price affects future invoices only; existing invoice snapshots stay unchanged.
4. Archive services no longer offered. Existing invoices remain readable.

### Persona D: recording a payment

1. Open an issued invoice with an outstanding balance and tap **Record payment**.
2. Enter amount, date, and payment method (Cash, Bank transfer, UPI, Other); optionally add a reference/note.
3. The default amount is the remaining balance. Reject zero/negative and overpayment in MVP; do not silently clamp the amount.
4. Save the payment and allocation atomically. Update the invoice balance and dashboard immediately, offline.

### Persona E: checking balances

1. Open Home or Invoices.
2. See total outstanding across issued, non-cancelled invoices, plus a short list of the most recently due/unpaid invoices.
3. Filter invoices by status/date/customer and search by invoice number or customer name.
4. Open a row to see invoice PDF/details, payment history, due date, and remaining amount. Overdue is derived from due date and remaining balance, not manually set.

### Persona F: backing up/restoring

1. In Settings choose **Create backup**, set a passphrase, and save the encrypted archive through Android's document picker/share destination.
2. The app reports success only after archive write and integrity verification complete. The user is told to retain the passphrase; it cannot be recovered by the app.
3. Restore begins with file selection and passphrase entry. The app validates format, authentication tag, schema version, and data constraints before replacing data.
4. Before replacement, create an automatic safety snapshot. Require an explicit destructive confirmation and show the business name/date in the selected archive. Do not merge records in MVP.

## 4. Scope and prioritization

### P0 — first usable Android release

| Feature | Why P0 |
|---|---|
| Single local business profile and basic settings | Supplies seller identity/currency/contact details for PDFs and makes first use possible without sign-in. |
| Customer create, edit, search, archive | Required to address and track service invoices. |
| Service catalogue create, edit, search, archive | Speeds repeat billing while allowing one-off invoice lines. |
| Draft and issued invoices with multiple lines | Central value; supports correction before issue and reliable invoice records. |
| Deterministic discounts, charges, rounding, totals | Required for trustworthy amounts; rules are defined in `INVOICE_ENGINE.md`. |
| Unique invoice numbering and immutable issued snapshot | Enables a professional reference and protects historical documents. |
| Manual partial/full payment entry and outstanding balances | Explicit primary user need; no payment gateway required. |
| Local A4 PDF preview/generation and Android share/print handoff | Lets users deliver an invoice without network access or a service account. |
| Home dashboard and invoice list/search/filter/sort | Makes outstanding work discoverable. |
| Encrypted backup and safe replace/restore | Reduces risk from device loss while remaining backend-free. |
| Settings for business profile, invoice prefix, currency display, theme, and backup | Provides essential personalization and accessibility without a broad settings suite. |
| Offline-first persistence, migrations, validation, accessibility basics | Foundational release qualities, not optional add-ons. |

### P1 — important follow-up

| Feature | Why P1 |
|---|---|
| In-app due-date reminders/notifications | Useful for receivables; MVP accepts an optional due date and derives Overdue, but does not schedule notifications. |
| Export/share payment receipt | Helps document collection separately; invoice PDF can already show collected and due totals. |
| Customer statement PDF/CSV | Useful for repeat clients with multiple invoices, after core records stabilize. |
| Invoice duplication, reusable notes/terms, logo upload | Reduces repeat data entry without blocking basic invoice delivery. |
| Credit note/refund records and cancellation reversal workflow | Needed for accounting-safe corrections after a payment has been recorded. MVP blocks cancellation of paid/part-paid invoices. |
| Optional expense tracking | Useful for a broader business overview but not needed for the stated service invoicing use case. |
| Configurable document templates and page layout | More layout work than the baseline professional invoice; validate actual demand first. |
| Optional contact import/export and CSV migration | Convenience and portability; requires careful permission and duplicate-handling design. |
| Optional local biometric lock | Privacy enhancement; must remain optional and not make stored data unrecoverable. |

### P2 — future enhancements

| Feature | Why P2 |
|---|---|
| GST fields, CGST/SGST/IGST calculations, HSN/SAC, place of supply, tax-inclusive prices | Explicitly deferred. Future schema extension points exist, but legal rules require separate validation and do not imply compliance. |
| Multi-business profiles | Data model carries business ownership, but initial UX and testing focus on one profile. |
| Quotes/estimates and conversion to invoice | Not required for the first service invoicing loop; no supplied evidence validates a desired workflow. |
| Multi-currency | Complicates rounding and reporting; MVP targets INR. |
| Multi-device/local network sync or optional self-hosted sync | Requires conflict resolution, identity, transport, and server maintenance beyond single-developer MVP. |
| Recurring invoices, reminders, analytics, advanced reports | Helpful later, but not required to issue invoices and track receipts. |
| Inventory, purchases, suppliers, expense accounting, ledgers | Broad business-management scope is deliberately deferred. |

### Excluded from this product direction

Mandatory login/cloud, subscriptions, ads, telemetry, payment processing/gateway, remote account verification, proprietary data import and third-party branding, and functionality that requires an application backend. No entitlement system will be added.

## 5. Functional requirements

### 5.1 Dashboard

**Flow:** Launch to Home. Show a clear New invoice action, total outstanding, overdue count (based on date), and a compact recent invoices list. Links navigate to Invoices and Customers. Pull-to-refresh is unnecessary because data is local; dashboard recomputes from committed database records.

**Inputs:** date basis is device-local calendar date; optional list filter is user-driven.

**Behavior and acceptance:**

- Sum balances for issued invoices that are not cancelled; exclude drafts and cancelled documents. Fully paid invoices contribute zero.
- Overdue count includes invoices with due date before today and positive balance. If no due date is set, do not call it overdue.
- After any invoice/payment save, dashboard values update without restart and while offline.
- Empty state explains how to create the first invoice and does not show fabricated zero charts.
- Database errors show a retryable error state; do not replace a failed query with misleading totals.
- Acceptance: test fixtures with drafts, paid, partial, cancelled, past-due, and no-due-date invoices produce exactly the expected totals/counts.

### 5.2 Business profile

**Flow:** First launch asks for business display name and optional contact/address details; user can skip optional fields and continue. Settings allows later edits.

**Fields:** business name (required to issue), phone, email, address lines, city, state, postal code, country code, currency code (MVP INR), invoice prefix, logo path optional, default terms optional.

**Validation/behavior:** trim whitespace; reject empty business name only when issuing; validate email syntax only when nonempty; phone is text and may contain `+`; no online GST lookup. Updating profile changes future PDF headers only, never issued invoice seller snapshots. Cancel discards unsaved profile edits.

**Empty/error/edge:** first-use placeholder if no profile; persistence error keeps form values and offers retry. Missing business name blocks issue with an actionable message. Deleted/moved logo falls back to text name.

**Acceptance:** profile is available offline; reopening shows saved data; editing it leaves previously issued PDF data unchanged.

### 5.3 Customer management

**Flow:** Customers list → search/add → detail/edit/archive. Invoice customer picker supports search and a link to create a customer and return to the invoice without losing draft input.

**Fields:** display name required; phone, email, billing address, notes optional. GST identifiers remain future extension fields and are not required in MVP.

**Validation/behavior:** trim name; do not enforce unique phone/email because households/businesses can share them. Name duplicate warning may be offered but never blocks save. Reject syntactically invalid nonempty email; allow international phone formats as text. Archive instead of hard delete if referenced by an invoice.

**Empty/error/edge:** empty list offers Add customer; no search results offer clear-search/add action; archived customer is not offered for new invoices but remains visible through history; handle customer archived while a draft references them by requiring replacement before issue.

**Acceptance:** create/edit/search/archive works offline; a new invoice stores a customer snapshot; later customer edits do not alter issued invoices.

### 5.4 Product/service catalogue

**Flow:** Services list → add/edit/archive. Invoice line picker filters active services and allows a one-off custom line.

**Fields:** service name required; description, unit label (default `service`), default unit price in paise, active/archived optional. MVP quantity supports fractional precision to three decimal places.

**Validation/behavior:** price must be a nonnegative amount with at most two decimal currency places; quantity must be positive; reject malformed numeric input and overflow. Editing defaults affects future line additions only. Catalogue entry may be zero priced; invoice issuance requires each line to have a nonnegative computed amount and at least one line.

**Empty/error/edge:** empty list shows Add service; no selection can be bypassed with a one-off description and price. Archived services remain in historical invoice rows and cannot be selected for new invoices.

**Acceptance:** create/edit/archive/search offline; existing invoices are unchanged after catalogue edits.

### 5.5 Invoice creation, editing, and numbering

**Flow:** New invoice → customer (or explicitly chosen one-time customer) → add one or more service/custom lines → discounts/charges → review → save draft or issue. Drafts may be edited or deleted. Issued invoices are immutable; user may record payment, cancel with a reason if unpaid, or create a replacement invoice.

**Required issue fields:** business name, invoice date, customer snapshot name, at least one line, invoice number assigned by app. Due date optional in P0 schema but overdue logic only applies when present. Phone/address/terms optional.

**Validation:** valid ISO calendar date; due date must be the same as or later than invoice date; positive quantity with at most 3 fractional digits; unit price and discounts are nonnegative; discount cannot exceed its eligible line/subtotal; charges nonnegative; totals fit signed 64-bit paise; payment cannot exceed outstanding amount; at least one line; customer name nonblank. Zero-total invoices may be issued but cannot accept positive payment beyond zero.

**Numbering:** assign on issue, not draft creation. Use a per-business monotonic counter and unique database constraint on `(business_id, invoice_number)`. Default format is prefix plus a minimum six-digit sequence, e.g. `INV-000001`; the prefix is configurable for future numbers only. Counter increment and issue commit in one database transaction. Cancelled numbers are never reused; failed transactions do not consume a number. If a collision occurs, abort, reload sequence, and retry safely; never silently overwrite.

**Behavior:** calculate with the domain engine; persist immutable buyer/seller/item/amount snapshots. Re-rendering an issued PDF uses the stored snapshot. Draft edits recalculate totals. Issued edit action is absent; correction flow asks for cancellation reason and creates a new invoice linked by `corrects_invoice_id`. Cancellation is blocked if a payment exists in MVP; refund/credit-note support follows in P1. Never permanently delete issued or cancelled invoices.

**Empty/error/edge:** no customers/services offers inline creation; interrupted draft is retained; save transaction failure leaves the draft form available and no partial invoice/payment; PDF failure does not roll back a committed issued invoice and can be retried.

**Acceptance:** issue two invoices concurrently/rapidly and assert unique numbers; force validation/transaction failure and assert no partial record/incorrect counter; edit catalogue/profile and verify issued snapshot remains unchanged; cancelled number remains reserved.

### 5.6 Discounts, charges, and calculations

**Flow:** line discount may be fixed or percent; invoice discount may be fixed or percent; additional charges are labeled fixed amounts. MVP has no tax. Final review shows gross line subtotal, item discount, invoice discount, charges, rounding adjustment, total, paid, and balance.

**Validation:** percent 0–100 inclusive in 0.01 percentage-point increments (stored basis points), amount nonnegative and no more than eligible base; round each defined calculation boundary to paise with half-up rounding. An invoice-level discount cannot make net subtotal negative. Additional charge labels are required and trimmed. No automatic nearest-rupee adjustment is applied in P0.

**Acceptance:** UI preview and persisted totals use one pure calculation engine; examples in `INVOICE_ENGINE.md` are automated unit test fixtures; values are deterministic across app restarts and device locale.

### 5.7 Payment recording and balances

**Flow:** invoice details → Record payment → amount/date/method/reference/note → confirm. Default method is unspecified; user chooses Cash, Bank transfer, UPI, or Other. This logs a payment; it does not move money.

**Validation:** amount > 0 paise and ≤ current balance; date valid; method from extensible enum; optional reference is bounded text. Save payment and allocation in one database transaction. Duplicate tap submissions use an idempotency key per UI submission so one receipt is not recorded twice. A mistaken receipt can be voided with a required reason; retain the payment and allocation rows and exclude the voided receipt from balances. To correct the amount, void it and record a new receipt. Never hard-delete or silently edit a receipt.

**Behavior:** payment history is retained in MVP; amount/date/method cannot be edited, and the only correction is a one-way void with reason. Recorded allocations reduce due; fully allocated sum equal to total yields Paid, partial sum yields Partially paid. A positive balance after due date is Overdue. No gateway, bank credential, SMS, or network dependency.

**Empty/error/edge:** fully paid invoice disables Record payment; zero-total invoice shows Paid/No amount due with no payment required; overpayment is rejected; incorrect payments can be voided with an audit reason, but not edited/deleted. Invoice cancellation remains blocked if any payment history exists, including voided receipts.

**Acceptance:** payment and allocation persist atomically; failed insertion leaves both unchanged; dashboard and invoice balance agree; concurrent payment attempts cannot allocate above due.

### 5.8 PDF generation and sharing

**Flow:** Preview PDF → generate A4 PDF on device → save/share/print using Android system integration. PDF is generated from business and invoice snapshots; no network or remote renderer.

**Content:** business name/contact, invoice number/date/due date if supplied, bill-to customer snapshot, item/description/unit/qty/rate/discount/amount, totals, amount paid, balance due, optional terms, and neutral app-generated footer only if product name/license requires it. GST/tax rows are absent in MVP when tax is disabled; no misleading zero-tax compliance block.

**Validation/behavior:** wait for fonts/rendering; support multiple pages with repeated table headings and totals only on final page; sanitize filenames; use content URI/temp file for share. Never report a share completed just because chooser opened. PDF can be regenerated at any time from immutable snapshot.

**Empty/error/edge:** profile missing required business name prevents issue but drafts can preview with “Draft”; rendering/file permission errors offer retry and retain invoice. Long customer names/notes wrap without clipping. Use locale-independent stored values and formatted display currency.

**Acceptance:** generated PDF totals exactly match stored invoice; multi-line and multi-page fixtures render; airplane-mode generation succeeds; share intent opens Android system chooser on supported devices.

### 5.9 Search, filters, sorting

**Flow:** invoice/customer/service lists have an inline search field and filter/sort menus.

**Invoice search:** invoice number and customer snapshot name, case-insensitive; filters Draft, Unpaid, Partially paid, Paid, Overdue, Cancelled; date range; sort by date, number, due date, balance. Default newest first. Customer/service search matches name and phone/description.

**Behavior/acceptance:** queries are parameterized and indexed where practical; clear search restores list; no results show filter reset; searching and filtering work offline; archived customer/services appear only under explicit history filters.

### 5.10 Backup and restore

**Flow:** Settings → create backup → passphrase → export encrypted ZIP; restore → select ZIP → passphrase → inspect business name/date → confirm replace → automatic safety backup → validate and restore.

**Format/security:** versioned manifest plus UTF-8 JSON data entries, encrypted as one authenticated archive using an implementation selected from maintained, audited-compatible local packages; use a memory-hard passphrase KDF and authenticated encryption. Never store passphrase/key in preferences or logs. Exact algorithm/package decision is tracked in `TECHNICAL_DECISIONS.md`.

**Validation:** reject wrong password, corrupted/authentication-failed archive, unsupported newer schema, malformed data, duplicate IDs/numbers, path traversal, oversized decompression, and invalid foreign keys before replacing active data. Migrate supported older version in staging. Preserve generated timestamps/IDs. Restore is full replacement in MVP, not merge.

**Failure/acceptance:** write temp then atomic rename; restore into temporary database, run integrity/foreign-key checks, then swap while app writes are paused; retain automatic safety backup until successful first open. Simulated failure must leave old database usable. Restore and backup require no network.

### 5.11 Settings

**Flow and fields:** Settings → Business profile, Invoice numbering, Appearance, Backup & restore, About/licenses. Profile has the fields in 5.2. Numbering has a prefix used for future invoices; Appearance has System/Light/Dark; currency display is INR in MVP.

**Validation/behavior:** settings save locally and work offline. Cancel discards unsaved profile/prefix edits; theme applies immediately. Prefix is trimmed, 1–12 printable characters, and rejects control characters/path separators. Changing the prefix never renumbers an existing invoice. Do not expose unsupported tax or account settings. Reset-data is excluded from ordinary settings; data replacement happens only through explicit restore confirmation with a safety backup.

**Empty/error/edge:** an incomplete profile directs the owner to fill the business name before issue; About/license content is static and available without network. If a settings write fails, retain form values and show retry; do not report a saved state.

**Acceptance:** settings persist through app restart and airplane mode; theme selection is applied across routes; prefix change affects only the next issued invoice; cancelling edit preserves prior values; invalid prefix is rejected.

## 6. Invoice lifecycle

```mermaid
stateDiagram-v2
    [*] --> Draft
    Draft --> Draft: edit / autosave
    Draft --> Issued: validate + allocate number + commit snapshot
    Draft --> [*]: delete draft
    Issued --> PartiallyPaid: allocated payments > 0 and < total
    Issued --> Paid: allocated payments = total
    PartiallyPaid --> Paid: remaining balance reaches zero
    Issued --> Overdue: due date passed and balance > 0
    PartiallyPaid --> Overdue: due date passed and balance > 0
    Issued --> Cancelled: unpaid + reason
    Overdue --> Cancelled: unpaid + reason
```

`PartiallyPaid`, `Paid`, and `Overdue` are derived display states for an issued invoice, not independent mutable base statuses. Persist base status `draft`, `issued`, or `cancelled`; derive payment and overdue state from allocations, due date, and current local date. Cancellation preserves all fields and number, records timestamp/reason, and is permitted only with no allocations in MVP. Correct an issued invoice by cancelling it and issuing a replacement with a new number and `corrects_invoice_id`; do not edit it in place. Paid/part-paid correction and refunds require a later credit/refund workflow. Issued invoices cannot be permanently deleted.

## 7. Success measures

Release acceptance is functional, not telemetry-based. Do not add tracking to collect these metrics. During internal/manual QA, measure:

- A new user can issue a basic invoice, create a customer/service, record a partial payment, and generate/share the PDF in under 5 minutes after install.
- Core create/edit/search/payment/PDF/backup/restore workflows complete in airplane mode.
- All monetary outputs reconcile exactly to paise in calculation tests.
- Backup round-trip restores all records and invoice numbers without loss or duplication.
- No P0 flow requires sign-in, a server, ads, or network permissions.

## 8. Traceability

| P0 capability | Database support | Roadmap milestone |
|---|---|---|
| Business profile/settings | `business_profile`, `app_settings` | M2, M8 |
| Customers | `customers` | M3 |
| Services catalogue | `products_services` | M3 |
| Invoice lifecycle/numbering/snapshots | `invoices`, `invoice_items`, `invoice_sequences`, `invoice_adjustments` | M4, M5 |
| Discounts/charges/rounding | invoice and adjustment totals/snapshots | M4, M5 |
| Payment allocation/balance | `payments`, `payment_allocations` | M6 |
| Dashboard/search/filter | indexed invoice/customer/service data and derived queries | M7 |
| PDF/share | immutable invoice/profile snapshots | M5 |
| Backup/restore | all P0 tables plus versioned settings | M8 |
| Offline/migrations | SQLite/Drift schema and repositories | M1–M8 |
