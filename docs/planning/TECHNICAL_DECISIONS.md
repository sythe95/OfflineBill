# Technical Decisions and Open Questions

This log records product and engineering decisions for OfflineBill.

## 1. Decisions

| ID | Decision | Alternatives considered | Reason / trade-off | Status |
|---|---|---|---|---|
| D1 | Build Android-first with Flutter and Dart. | Native Kotlin; React Native; web-first. | This is the requested stack and supports one shared UI/domain implementation. Trade-off: platform integrations require plugin boundaries and Android-specific manual QA. | Accepted product constraint |
| D2 | Use SQLite through Drift as the only P0 source of truth. | Shared preferences/JSON files; hosted database; key-value store. | Relational constraints, atomic transactions, indexed search, and migrations suit invoices/payments. Local DB means device loss risk is addressed by backup; no server is needed. | Accepted |
| D3 | Use Riverpod for reactive state and GoRouter for navigation. | BLoC/Provider; imperative Navigator. | Requested stack; clear injection/test seams and route structure. Trade-off: package versions and codegen strategy must be pinned when implementation starts. | Accepted |
| D4 | Keep a feature-first modular monolith with domain/application/data/presentation boundaries. | One global layer folder; microservices; plugin architecture. | One developer and a local-only app do not justify distributed services. Boundaries keep money logic, persistence, and platform I/O independently testable. | Accepted |
| D5 | No backend, mandatory identity, telemetry, ads, subscription, or sync in P0. | Optional hosted account; vendor sync; analytics service. | Product principles require autonomous offline use, privacy, and no recurring fee. This limits multi-device collaboration and remote recovery. | Accepted |
| D6 | Store money as integer paise and quantity as integer thousandths; use checked integer arithmetic and half-up rounding. | Dart `double`; decimal text calculations throughout; floating SQLite REAL. | Integer representation is exact and portable through DB/PDF/backup. Trade-off: parsing/formatting must be explicit and fractional quantity precision is capped at 3 places. | Accepted |
| D7 | Target INR in MVP, with two decimal digits; currency code is snapshotted. | Multi-currency immediately; use device locale currency. | Initial user context and supplied sample are India-oriented, and GST is explicitly deferred. This is a product assumption; users in other regions are outside initial target. | Proposed default; confirm before implementation |
| D8 | One active business in MVP; include `business_id` in business-owned records and keep per-business invoice sequence. | Hard-code one unowned dataset; build full multi-business UI. | Minimal user-facing complexity while keeping a clear migration path. Extra ownership checks add modest schema/query complexity. | Accepted |
| D9 | UUID text IDs; invoice number is a separate human-readable sequence. | SQLite rowid as public ID; random invoice numbers. | UUIDs survive export/restore and don't expose record counts; invoice numbers remain readable and sequential. | Accepted |
| D10 | Allocate invoice number only when issuing; unique per business; default `INV-000001` and monotonic with cancelled numbers retained. | Number drafts; reuse after cancellation; date/fiscal-year sequence. | Avoids consuming numbers for abandoned drafts and prevents collisions. Monotonic sequence may have gaps if later issuance is legally voided; the issued/cancelled record preserves history. Financial-year reset behavior is deferred. | Proposed MVP default |
| D11 | Drafts are editable/deletable; issued invoices immutable; cancellation requires reason and retains number; correction creates replacement link. | In-place editing; hard delete; append-only revisions. | Protects what has already been sent and allows a readable local history. Paid/partial corrections need refund/credit-note model and are deliberately blocked in MVP. | Accepted |
| D12 | Persist seller, customer, line, pricing, and total snapshots when issuing. | Resolve current customer/catalogue data at PDF time. | Prevents later profile/catalogue edits from rewriting old documents. More duplicated storage is negligible for this dataset and is intentional history. | Accepted |
| D13 | Record payments as manual local receipts; allocate to one invoice in MVP; no gateway. A mistaken receipt is voided with reason and retained, then re-entered correctly. | Payment processor, bank connection, unallocated advance ledger; hard-delete/edit receipt. | Meets payment tracking without accounts, credentials, network, fees, or provider integration. Append-preserving void keeps balances correct without silently rewriting history. Schema supports allocation table for future splits; UI doesn't. | Accepted |
| D14 | Derive Paid/Partial/Overdue from base state, allocations, due date, and local date. Persist only Draft/Issued/Cancelled. | Store every status independently. | Avoids conflicting mutable status and amount fields. Boundary uses business/device local calendar date; exact timezone policy remains open. | Accepted with open date policy |
| D15 | Generate PDFs locally from immutable snapshots using Flutter PDF; use Printing/system UI for handoff. | Remote HTML renderer; platform print-to-PDF; reproduce sample PDF exactly. | Core must work offline, and supplied sample generator is unknown. A fresh design avoids proprietary assets. Trade-off: layout/fonts/page breaks need testing. | Accepted |
| D16 | Use a versioned JSON/ZIP logical backup with authenticated encryption and full replacement restore, staged before swap. | Plain export; cloud sync; merge restore; device backup only. | Portable offline recovery and authenticated archives without backend. Encryption/passphrase recovery and package choice add UX/technical work; merge is excluded to avoid conflict ambiguity. | Accepted direction; crypto details open |
| D17 | Theme supports System/Light/Dark; four primary destinations are Home, Invoices, Customers, Services. | Use a five-tab navigation with a dedicated Settings tab. | Keeps focus on primary service invoicing and avoids an empty broad Menu. | Proposed UX default |
| D18 | Do not implement GST in P0; preserve explicit tax extension fields/snapshots. | Add generic tax now; avoid tax schema entirely. | User explicitly defers GST but asks to avoid restructuring later. Extension points permit future work without presenting unverified calculations as compliant. | Accepted |
| D19 | No automatic nearest-rupee rounding; totals remain paise exact; rounding adjustment is zero in P0. | Round grand total to whole rupees; editable round-off by default. | Avoids hidden adjustment and user confusion. A later market/legal requirement can add an explicit named adjustment. | Accepted |
| D20 | No camera, contacts, location, or broad storage permission for P0; use Android document picker/share contracts. | Direct filesystem paths; contact sync; cloud provider SDK. | Least privilege and no need for those integrations in basic invoicing. Platform picker behavior still requires device tests. | Accepted |

## 2. Current release

OfflineBill now supports GST invoice calculations, signed PDF layouts, and customer statements. The P0 decisions above record the scope of the initial milestones.

## 3. Known trade-offs

- Local-only storage makes the device a single source of truth. No remote recovery or multi-device access exists; backup is essential.
- Encrypted backup protects exported data, but a forgotten passphrase cannot be recovered. The app must warn users and should validate the passphrase before backup begins.
- An issued invoice cannot be silently corrected. Cancellation and replacement preserve history but require the user to understand two invoice records.
- Requiring a stored customer snapshot and line snapshots duplicates data by design; it ensures historical invoices remain stable.
- One business, INR, and manual payments constrain initial geography and scale; they reduce MVP decision surface.
- No ledger, expenses, or GST means dashboard is an invoicing/receivables overview, not a full accounting statement.
- Text search can use SQLite `LIKE` initially; full Unicode normalization/fuzzy search is deferred unless observed matching failures justify it.

## 4. Open questions and proposed defaults

| Question | Proposed default | Why / when to resolve |
|---|---|---|
| What is the user's business timezone for overdue status and invoice dates? | Use device-local date; timestamps stored UTC. | MVP is single-device and date based. Decide whether profile timezone is needed before multi-device support. |
| Does the product target India-only users? | Yes, INR/India defaults for MVP, while avoiding GST features. | The brief and evidence are India-oriented, but the audience has not been formally validated. Confirm before localization work. |
| Should a customer be mandatory, or may invoices be made to a one-time name? | Require a nonblank bill-to name, allow explicit one-time customer. | Keeps walk-in/basic use possible without losing invoice identity. |
| What due date should a new invoice use by default? | None; optionally configure a default term later. | Avoid inventing credit terms and overdue status. P0 due date is user-entered. |
| How should service descriptions/default rates behave? | Catalogue rate copied into draft line; user may override. | Common service billing behavior; existing snapshots remain immutable. |
| Can invoice numbers include financial year? | No; use monotonic prefix plus six-digit counter. | Avoid calendar reset/collision complexity. Revisit only if customer/accounting needs demonstrate it. |
| How are erroneous payments corrected? | Void the immutable receipt with a required reason; retain its record/allocation and exclude it from active balance, then record the corrected receipt. | Preserves history and offers a safe basic correction without implementing customer refunds or credit notes. |
| Which cryptographic implementation and parameters should protect backup? | Resolved for M8: `cryptography 2.9.0`. PBKDF2-HMAC-SHA256 (100k iterations, 16-byte salt, 256-bit key) + AES-256-GCM (12-byte nonce, 16-byte auth tag), wrapping a ZIP archive (`manifest.json` + `data.json`). Place behind `BackupCrypto` interface. | Authenticated encryption prevents tampering; 100k PBKDF2 iterations protects against brute force while running comfortably on budget mobile devices. |
| Which bundled font can be redistributed? | Bundled Roboto Regular and Bold under Apache License 2.0 (`assets/fonts/`). Full license recorded in `FONT_LICENSES.md`. | Verified offline font with full Indian Rupee (`₹`) glyph coverage. |
| Which Flutter/plugin versions and codegen approach? | Pin compatible current project-approved versions and commit lockfile; prefer minimal codegen beyond Drift. | User supplied stack but not SDK versions. Resolve at M0; do not change architecture without a concrete incompatibility. |
| Is an owner signature or logo required on PDFs? | The business can add an optional logo and draw a signature. | The invoice displays the registered signature when available. |

## 5. Implementation blockers

No open research gap blocks building the P0 core because the initial business requirements were explicitly supplied. The following must be resolved before their respective release milestones:

1. **Before M0:** install/project Flutter and Android SDK versions available in the development environment; pin compatible dependencies. This is environment setup, not a product ambiguity.
2. **Resolved for M5:** Roboto Apache 2.0 fonts bundled in `assets/fonts/` with license documented in `FONT_LICENSES.md`; `pdf` and `printing` packages verified.
3. **Before M8:** select and audit the encryption/KDF package and version, set safe parameters for budget devices, and define the archive version/algorithm metadata. Do not ship a plaintext fallback as if it were encrypted.
4. **Before claiming a GST feature in any future release:** obtain qualified tax/legal validation and representative tested cases. Schema fields alone are not sufficient.

## 6. Consistency references

- Requirements and acceptance: [PRD.md](PRD.md)
- Architecture and service boundaries: [ARCHITECTURE.md](ARCHITECTURE.md)
- Tables, constraints, and GST extension: [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md)
- Financial math and expected test values: [INVOICE_ENGINE.md](INVOICE_ENGINE.md)
- Visual system and routes: [UI_UX_GUIDELINES.md](UI_UX_GUIDELINES.md)
- Milestone dependency and completion criteria: [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md)
