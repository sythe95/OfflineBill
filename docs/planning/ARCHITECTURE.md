# Technical Architecture

## 1. Goals and constraints

This architecture implements the P0 scope in [PRD.md](PRD.md): one active business, customers, services, invoices, manual payment records, PDF output, dashboard/search, and encrypted local backup. The core has no backend dependency. Flutter/Dart, Drift over SQLite, Riverpod, GoRouter, Flutter PDF, Printing, and JSON/ZIP backup remain the proposed stack. No framework change is justified by current evidence.

## 2. Architecture overview

Use a feature-first modular monolith with explicit dependency direction. UI widgets call application use cases/controllers; use cases depend on domain contracts; repositories implement those contracts with Drift and platform adapters. The domain calculation engine is pure Dart and has no Flutter, database, or platform dependency.

```mermaid
flowchart TD
  UI[Flutter screens and widgets] --> State[Riverpod providers / controllers]
  State --> UseCases[Application use cases]
  UseCases --> Domain[Domain models and invoice engine]
  UseCases --> Ports[Repository and service interfaces]
  Ports --> Repos[Drift repository implementations]
  Repos --> DB[(SQLite database)]
  Ports --> Pdf[PDF renderer]
  Pdf --> Share[Printing / Android share and print]
  Ports --> Backup[Backup service]
  Backup --> Files[Document picker / local files]
  DB --> Queries[Drift watches and read models]
  Queries --> State
```

```mermaid
flowchart LR
  subgraph Device[Android device]
    App[Flutter app]
    SQLite[(SQLite + Drift)]
    Documents[User-selected document storage]
    ShareSheet[Android system share / print]
    App <--> SQLite
    App --> Documents
    App --> ShareSheet
  end
  Internet[(Internet)] -. not required for P0 .- App
```

### Dependency rules

1. `domain` imports Dart core only. It contains value objects, validation, lifecycle rules, and deterministic calculations.
2. `application` orchestrates use cases and declares repository/service ports. It may depend on `domain`, not on Flutter widgets or Drift tables.
3. `data` implements ports and maps Drift rows to domain objects. It does not define business rules.
4. `presentation` depends on application-facing providers/controllers and domain view values. It never runs SQL or computes totals itself.
5. Platform adapters provide file picking, share/print, clock, UUID, and secure backup crypto behind interfaces.
6. Cross-feature access goes through an application contract/read model, not imports into another feature's widgets.

## 3. Suggested folder structure

```text
lib/
  app/
    app.dart
    bootstrap.dart
    router.dart
    theme/
    localization/
    providers.dart
  core/
    errors/
    result/
    money/
    dates/
    ids/
    logging/
    platform/
    widgets/
  database/
    app_database.dart
    connection.dart
    schema/
    migrations/
    converters/
    dao/
  features/
    dashboard/
      domain/ application/ data/ presentation/
    business_profile/
      domain/ application/ data/ presentation/
    customers/
      domain/ application/ data/ presentation/
    services_catalog/
      domain/ application/ data/ presentation/
    invoices/
      domain/ application/ data/ presentation/
    payments/
      domain/ application/ data/ presentation/
    backup/
      domain/ application/ data/ presentation/
    settings/
      domain/ application/ data/ presentation/
  shared/
    pdf/
    formatters/
    widgets/
test/
  unit/
  database/
  widget/
  integration/
```

Within a feature, folders are present only where useful; do not create empty ceremony. Keep Drift table definitions centralized in `database/schema` so relationships and migrations can be reviewed together. Feature DAOs/repositories may live beside a feature when their ownership is clear.

## 4. Layers and responsibilities

### Presentation

Flutter pages, reusable field controls, dialogs, and view models. Forms hold temporary input state and display validation/errors. They call a controller/notifier that submits a command. A preview may display a `CalculatedInvoice` returned by the pure engine, but cannot independently calculate a second total.

### Application

Use cases include `CreateCustomer`, `SaveService`, `SaveInvoiceDraft`, `IssueInvoice`, `CancelInvoice`, `RecordPayment`, `WatchDashboard`, `SearchInvoices`, `GenerateInvoicePdf`, `CreateBackup`, and `RestoreBackup`. Application use cases own transaction boundaries at repository API level and coordinate domain policies. For example `IssueInvoice` validates profile/customer/lines, calculates totals, obtains the next sequence and persists the invoice snapshot atomically.

### Domain

Entities/value objects include `BusinessProfile`, `Customer`, `ProductService`, `InvoiceDraft`, `IssuedInvoice`, `InvoiceLine`, `Money`, `Quantity`, `Payment`, and `InvoiceBalance`. Domain services include `InvoiceCalculator`, `InvoiceNumberFormatter`, `InvoiceLifecyclePolicy`, and `PaymentAllocationPolicy`. Money is integer paise; no `double` enters a financial calculation.

### Data

Drift schema, DAOs, row-to-domain mappers, repository implementations, migration runner, and database transaction code. Database constraints remain a second line of defense for uniqueness, references, and value bounds. Watches expose updated records reactively to Riverpod.

## 5. Riverpod state management

- Use immutable state and providers scoped to the app/database lifetime.
- Repository providers construct one `AppDatabase` and close it on container shutdown.
- Use Drift stream providers for dashboard totals, lists, invoice details, and payment history; local changes should update the UI without manual global refresh calls.
- Use `AsyncValue`-style states for loading/data/error. Empty data is a valid data state and gets a module-specific empty screen.
- Use command notifiers/controllers for form state and mutations; prevent duplicate submits while a write is in progress.
- Keep transient UI state (open filter, selected tab, unsaved form text) out of SQLite unless explicitly saved as a draft.
- Do not store a second copy of authoritative invoice totals in provider state after persistence. Re-read committed records.
- Test providers with in-memory Drift database/repository fakes; test domain rules independently.

## 6. GoRouter navigation

Use typed route builders if supported by the selected package version; keep route names centralized and IDs in path segments. Proposed routes:

| Route | Purpose |
|---|---|
| `/home` | Dashboard and quick actions |
| `/invoices` | Invoice list/search/filters |
| `/invoices/new` | Draft creation |
| `/invoices/:id` | Invoice detail and payment history |
| `/invoices/:id/edit` | Draft edit only |
| `/invoices/:id/pdf` | PDF preview/share/print |
| `/customers` and `/customers/new`, `/customers/:id` | Customer list/form/detail |
| `/services` and `/services/new`, `/services/:id` | Service catalogue/list/form |
| `/settings` | Settings and business profile |
| `/settings/backup` | Backup and restore |

Route guards enforce domain state: only drafts route to edit; cancelled/issued states render read-only detail actions. Avoid using route names as authorization; the use case enforces rules. Back navigation from inline customer/service creation returns to the invoice draft and preserves its input state.

## 7. SQLite and Drift

- One app-private SQLite database; no backend or network synchronization dependency.
- Enable foreign keys on every connection and use WAL only after validating compatibility with backup/swap behavior.
- Use explicit Drift migrations with schema version increments and tested migration fixtures. Never rely on destructive schema recreation for upgrades.
- Monetary values are `INTEGER` paise. Quantities use integer milli-units (`quantity_milli`, scale 1,000); calculate with checked integer arithmetic and defined rounding in the engine.
- Store calendar dates as ISO-8601 `YYYY-MM-DD` text and timestamps as UTC epoch milliseconds. Display dates in device locale; preserve invoice dates as the chosen local business date.
- IDs are UUID text primary keys, generated locally; archive files retain IDs for referential integrity. Invoice numbers are unique per business, separate from IDs.
- All invoice issue, invoice cancellation, and payment/allocation mutations use an explicit database transaction.
- Schema details and future GST extension points are in [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md).

## 8. Repository and service APIs

Define contracts in application/domain-facing code, with implementation in data/platform adapters. Representative APIs:

```text
CustomerRepository: watch/search/get/save/archive
CatalogRepository: watch/search/get/save/archive
InvoiceRepository: watchList/getDraft/getDetail/saveDraft/issue/cancel
PaymentRepository: watchByInvoice/record/voidWithReason
DashboardRepository: watchSummary
BusinessProfileRepository: get/save
BackupRepository: export/inspect/restore
InvoicePdfService: render(invoiceSnapshot, businessSnapshot) -> bytes
ShareService: sharePdf(bytes, suggestedFilename)
Clock: nowUtc(), todayLocal()
IdGenerator: newId()
```

Repository methods should return typed failures such as `ValidationFailure`, `ConflictFailure`, `NotFoundFailure`, `StorageFailure`, `UnsupportedBackupVersion`, `BackupAuthenticationFailure`, and `PdfRenderFailure`. Keep underlying SQL, OS error paths, and exception stacks out of user-facing messages.

## 9. PDF generation architecture

The PDF renderer is a deterministic service from immutable invoice and business snapshots to bytes. It must not read widgets, query mutable profile/catalogue rows, or perform network calls. The renderer uses Flutter PDF for layout and Printing for platform preview/share/print handoff. Keep layout primitives (header, parties, line table, totals, footer) separate from business data mapping. Font assets are bundled and licensed for redistribution.

On issue, persist first. Render can be requested later and retried if it fails. If a PDF is cached, key it by invoice snapshot version/hash and invalidate only draft previews; issued content is immutable. Store generated PDF in cache/app storage only when needed; the database snapshot remains source of truth.

Initial page design is original and restrained: seller and invoice metadata header, bill-to block, multi-line description/quantity/rate/amount table, subtotal/discount/charges/total, amount paid/balance, and optional terms. Current layouts include a GST breakdown when GST is enabled on the invoice.

## 10. Backup and restore architecture

Use a versioned JSON logical export packaged in ZIP and authenticated encryption through an adapter. Backup export reads a consistent database snapshot; map rows in deterministic order; include format/schema versions, creation time, business label, counts, and integrity metadata. Avoid exporting transient caches, logs, PDFs reproducible from snapshots, or secrets.

Restore is staged: select and decrypt archive → parse/validate limits/schema → migrate export representation → populate temporary SQLite database → run integrity, uniqueness, and foreign-key checks → create current-data safety backup → close writes → atomically replace database and reopen. Reject unknown future versions. Never partially merge. The cryptographic package/parameters are an open decision in [TECHNICAL_DECISIONS.md](TECHNICAL_DECISIONS.md); place it behind an interface so the format can be versioned.

Android Storage Access Framework/document provider handles user-selected files. No broad storage permission is needed. No permission or network is needed for internal database operations.

## 11. Error handling and privacy-preserving logs

- Validate inputs at field boundaries for fast feedback and again in use cases for integrity.
- Map expected errors to stable error codes and actionable messages. Unexpected errors are caught at app boundary and shown as a generic retry/restart message; preserve an unsaved draft when possible.
- Database transaction failures roll back. Never show success until commit returns.
- Add debug-only structured logs for operation name, duration, schema version, and non-sensitive error category. Never log customer/business names, phone/email/address, invoice line descriptions, payment references, invoice contents, SQL bind values, backup passphrases, or decrypted archive data.
- No analytics, remote crash service, telemetry, or network logger. If local diagnostic export is later added, require explicit user action and redact by default.
- Avoid storing secrets; backup passphrase is held only for the operation and wiped from mutable buffers where the chosen runtime permits.

## 12. Security and performance

Use app-private DB/files, parameterized queries, foreign keys, encrypted user-exported backups, and Android content URIs for sharing. Do not claim database-at-rest encryption in MVP unless separately implemented and key recovery is designed. App lock is P1 and optional. Do not request contacts, location, camera, or network permissions for P0.

Target smooth scrolling and first meaningful screen within 2 seconds on a representative low-end supported Android device after warm start, with lists paginated or lazily loaded beyond 100 rows. Most small-business datasets should be served by indexed local queries. PDF layout should complete under 2 seconds for a 50-line invoice on the reference device; benchmark on actual hardware before release and adjust page rendering if needed.

## 13. Test seams

The architecture must make domain tests pure and fast, database tests use an in-memory or temporary SQLite connection, provider tests inject repositories, and PDF tests inspect extracted text/totals plus visual golden samples. Backup tests use generated archives and corrupted/wrong-passphrase fixtures. Roadmap manual checks remain necessary for Android share/document picker behavior.
