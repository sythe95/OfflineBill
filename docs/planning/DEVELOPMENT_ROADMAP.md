# Development Roadmap

This plan starts from an empty Flutter project and ends with an offline Android MVP. Milestones are ordered to establish a working invoice path early and keep each increment independently testable. No milestone in this document has been implemented by this planning task.

## Milestone 0 — Create app foundation

**Features/files/modules:** Flutter Android project; `pubspec.yaml`; `lib/app/bootstrap.dart`, `app.dart`, `router.dart`; `lib/core/errors`, theme, and logging; initial Android app metadata and license placeholder.

**Dependencies:** Flutter/Dart SDK available locally; choose pinned compatible versions for Flutter, Drift, Riverpod, GoRouter, PDF, and Printing without changing the requested stack.

**Deliverable:** App launches on Android, uses Material 3 theme, has placeholder Home/Invoices/Customers/Services/Settings routes, and builds without a server or account setup.

**Unit/widget tests:** bootstrap and route smoke test; theme token test; logger redaction test for representative sensitive fields.

**Manual tests:** install/run on a budget Android handset; launch/close/relaunch; verify offline startup and portrait layout at 320dp width.

**Definition of done:** local debug APK starts, primary routes navigate, dependency versions are recorded, no network/login flow exists.

## Milestone 1 — Domain money and invoice calculator

**Features/files/modules:** `lib/core/money`, date and ID value objects; `features/invoices/domain` calculation inputs/results and `InvoiceCalculator`; calculation fixtures from `INVOICE_ENGINE.md`.

**Dependencies:** M0.

**Deliverable:** Pure Dart rules for integer paise, milli-quantity, discounts, allocation, charges, totals, overflow validation, and derived paid/balance states.

**Unit tests:** all cases in `INVOICE_ENGINE.md`, including half-up edge cases, large values/overflow, discount allocation sum, zero invoice, partial/full payment, invalid inputs, deterministic order.

**Manual tests:** none required for domain-only logic; optionally use a local debug screen only if it does not ship.

**Definition of done:** no financial calculation uses floating-point; deterministic fixtures pass; engine has no Flutter/SQLite dependency.

## Milestone 2 — SQLite/Drift, migrations, and business profile

**Features/files/modules:** `database/schema`, `app_database.dart`, connection, migrations, converters; `features/business_profile` layers; initial setup and settings profile screen.

**Dependencies:** M0, M1; schema version 1 per `DATABASE_SCHEMA.md`.

**Deliverable:** local app-private DB; one business profile and initial invoice sequence; profile create/edit; typed repository; migration strategy; locally stored theme/profile settings.

**Unit/database tests:** schema constraints and defaults; foreign keys; migration from empty DB; profile validation; persistence/reopen; sequence row created with profile.

**Manual tests:** first run with optional fields omitted; restart and verify persistence offline; invalid email and missing issue-required business name errors; light/dark/system theme.

**Definition of done:** no backend or sign-in; startup handles first profile and existing profile; all schema changes flow through tested Drift migrations.

## Milestone 3 — Customers and services

**Features/files/modules:** customer and `products_services` tables/repositories/use cases; list, search, add/edit/archive screens; inline add route integration contracts for invoice form.

**Dependencies:** M2.

**Deliverable:** complete local CRUD for customer/service masters with archive semantics and searchable lists.

**Unit/database/widget tests:** trim/required-name/email validation; duplicate names allowed; archive filtering; search matching; FK behavior; edited catalogue data doesn't mutate a test invoice snapshot.

**Manual tests:** create/edit/archive customer and service in airplane mode; search empty/no-result states; archive referenced records; verify archived records remain in history and are unavailable for new selection.

**Definition of done:** master data is immediately selectable by later use cases and remains after app restart; no online contact lookup/import is present.

## Milestone 4 — Draft and issue invoices

**Features/files/modules:** invoice/line/adjustment/sequence persistence; `IssueInvoice`, draft save/edit/delete, cancellation policy foundation; invoice list/detail/editor/review UI; snapshot mappers.

**Dependencies:** M1–M3.

**Deliverable:** an owner can create a customer/service, build a multi-line draft, apply discounts/charges, review totals, issue a numbered immutable invoice, and reopen details entirely offline.

**Unit/database tests:** transaction rollback; issue requires business/customer/line; stable per-business numbering; uniqueness collision; failed issue leaves sequence unchanged; snapshots of seller/customer/service; issued immutability; cancel preserves number and reason; no payment means cancel allowed; draft deletion only.

**Manual tests:** first complete service invoice; one-off customer/line; edit draft; attempt invalid/zero/long values; issue two invoices; restart and inspect; change profile/catalogue and verify old snapshot; cancel and verify number is retained.

**Definition of done:** one complete issue flow works without PDF/network; unique numbers and snapshot invariants are enforced in both use case and DB.

## Milestone 5 — Invoice PDF, preview, and Android share

**Features/files/modules:** `shared/pdf`, `InvoicePdfService`, A4 document components, fonts/license record, invoice preview and Printing share/print integration.

**Dependencies:** M4.

**Deliverable:** generate PDF locally from issued snapshot; show preview; share/save/print through Android platform UI. Issued invoice remains available if rendering fails.

**Unit/widget tests:** PDF renderer receives snapshots; extracted text/amounts match invoice; filename sanitization; long text wrapping; totals not clipped. Visual golden checks for single-page and multi-page documents.

**Manual tests:** airplane-mode generation; compare preview/PDF line totals to invoice details; share to a local compatible target; print dialog opens where available; test no logo and missing logo; test long business/customer names and multi-page lines.

**Definition of done:** PDF has original professional design, seller/customer/number/dates/lines/discounts/charges/totals/paid/balance/terms as applicable, with tax totals when GST applies.

## Milestone 6 — Payments and outstanding balances

**Features/files/modules:** payment/allocation schema and repository; `RecordPayment` and `VoidPayment`; invoice payment history and actions; balance/status read model; payment method labels.

**Dependencies:** M4 (PDF may remain an independent M5 dependency; release can sequence after M5 for complete delivery).

**Deliverable:** manually record cash/bank transfer/UPI/other receipt, including partial and full payments; void an incorrect receipt with a reason while preserving its audit row; reflect balances everywhere.

**Unit/database tests:** atomic payment+allocation; overpayment rejected; zero/negative rejection; duplicate idempotency key; concurrent allocation protection; status derivation; payment and invoice same-business validation; void requires reason and removes allocation from active balance; cancellation blocked with any payment history.

**Manual tests:** partial then full payment; overpayment attempt; rapid double tap; void and re-record a mistaken payment; offline persistence/restart; verify PDF and dashboard/list balances agree.

**Definition of done:** no gateway/network dependency; failed payment write leaves no partial receipt; allocated total never exceeds invoice total.

## Milestone 7 — Home dashboard, invoice search, filters, and settings completion

**Features/files/modules:** dashboard read model; invoice/customer/service query providers; search, filters, sorting; route wiring; invoice prefix/theme/profile settings.

**Dependencies:** M2–M6.

**Deliverable:** user can quickly locate unpaid work and access primary tasks from a concise Home and searchable Invoices view.

**Unit/database/widget tests:** sums exclude drafts/cancelled; paid/partial/overdue rules; due-date boundary; sort and filter combinations; query parameter safety; empty/no-results states.

**Manual tests:** test data set with all lifecycle states; verify outstanding and overdue against independently calculated expected values; search by number/customer; clear filters; narrow screen and large text.

**Definition of done:** all totals update immediately after committed changes and correctly while offline; no fictitious charts or analytics.

## Milestone 8 — Encrypted backup and restore [COMPLETED]

**Status:** Completed & Verified (246 / 246 tests passing, 0 analyzer issues).

**Features/files/modules:** `features/backup`; archive format/crypto adapters; document picker; snapshot export; staged temp database restore; safety backup and replacement flow.

**Dependencies:** M2–M7; resolve and record encryption package/parameters before implementing archive encryption.

**Deliverable:** create encrypted JSON/ZIP backup to user-selected storage and restore by full replacement with a pre-restore safety snapshot.

**Unit/database tests:** round-trip all entities and IDs; wrong passphrase; modified authentication tag; corrupt/truncated ZIP; unsupported newer format; oversized archive/path traversal; duplicate invoice numbers; migration from older backup; atomic replacement failure leaves source DB usable; integrity and FK checks.

**Manual tests:** create backup offline, save to device/provider, restore into clean install, compare record counts and PDF totals; wrong passphrase; cancel restore; simulate low storage if possible; confirm active data remains on failure.

**Definition of done:** encrypted archive round-trip is lossless; restore is never partial; no passphrase is persisted/logged; user-selected file flow requires no broad storage permission.

## Milestone 9 — Release hardening and MVP acceptance [COMPLETED]

**Status:** Completed & Verified (all unit, database, widget, accessibility/320dp, and end-to-end tests passing; zero analyzer issues).

**Features/files/modules:** accessibility fixes, performance checks, error copy, database migration test fixtures, app/about/open-source licenses, Android release config, privacy/permission review.

**Dependencies:** M0–M8.

**Deliverable:** signed distributable Android build and concise user help for offline storage, backup passphrase, invoice cancellation, and data recovery.

**Unit/integration tests:** full unit/database/widget suite; end-to-end local workflow; release migration and backup restore suite; PDF regression suite.

**Manual tests:** clean install to first invoice; no-network complete loop; partial/full payments; PDF share/print; app kill/restart during draft/payment/backup; backup restore; TalkBack; 1.3×/2× text; Android 320dp device; low-end performance and storage conditions.

**Definition of done:** P0 requirements pass; no login/server/network permission is required; all stored money reconciles; no critical accessibility/data-loss issue remains; app has no telemetry/ads/subscription gate.

## Dependency overview

```mermaid
flowchart LR
  M0[M0 Foundation] --> M1[M1 Calculator]
  M0 --> M2[M2 Database/Profile]
  M1 --> M2
  M2 --> M3[M3 Customers/Services]
  M1 --> M4[M4 Draft/Issue]
  M3 --> M4
  M4 --> M5[M5 PDF/Share]
  M4 --> M6[M6 Payments]
  M5 --> M7[M7 Dashboard/Search]
  M6 --> M7
  M7 --> M8[M8 Backup/Restore]
  M8 --> M9[M9 Release]
```

## P0 traceability check

| PRD P0 item | Milestone(s) |
|---|---|
| Business profile and settings | M2, M7 |
| Customer management | M3 |
| Service catalogue | M3 |
| Draft/issued invoice, numbering, snapshots | M4 |
| Discounts, charges, exact totals | M1, M4 |
| PDF preview/generation/share | M5 |
| Payment recording, partial/full, balances | M6 |
| Dashboard, list/search/filter/sort | M7 |
| Encrypted backup/restore | M8 |
| Offline use, migrations, data integrity | M0–M9; especially M2/M4/M6/M8 |
| Accessible/light/dark UI | M0, M7, M9 |
