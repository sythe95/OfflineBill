# OfflineBill

An offline-first, privacy-focused mobile invoicing application for Android, built with Flutter, Dart, Riverpod, GoRouter, and Drift (SQLite).

---

## Overview

OfflineBill is designed for small business owners and freelancers to create and manage professional invoices, track manual payment receipts, and issue localized PDF documents entirely offline on Android devices. OfflineBill supports GST invoice calculations, A4 PDF templates with drawn signatures, customer statements, payment tracking, and encrypted local backups. The app runs without an account or internet access.

---

## Architecture & Documentation

All technical decisions, schemas, and guidelines are defined in `docs/`:

### Planning & Architecture
- [`PRD.md`](docs/planning/PRD.md) — Product Requirements Document (P0 scope, principles, user journeys).
- [`ARCHITECTURE.md`](docs/planning/ARCHITECTURE.md) — Feature-first modular monolith architecture, layers, boundaries.
- [`DATABASE_SCHEMA.md`](docs/planning/DATABASE_SCHEMA.md) — SQLite / Drift relational schema, tables, constraints, integer paise math.
- [`INVOICE_ENGINE.md`](docs/planning/INVOICE_ENGINE.md) — Pure Dart financial calculation rules, rounding, discount allocation, test vectors.
- [`UI_UX_GUIDELINES.md`](docs/planning/UI_UX_GUIDELINES.md) — Material 3 visual system, four-tab navigation, forms, layouts.
- [`DEVELOPMENT_ROADMAP.md`](docs/planning/DEVELOPMENT_ROADMAP.md) — Phased milestone plan from M0 (foundation) through M9 (release hardening).
- [`TECHNICAL_DECISIONS.md`](docs/planning/TECHNICAL_DECISIONS.md) — Architecture decision log and trade-off rationales.

### Development & Setup
- [`DEVELOPMENT_SETUP.md`](docs/DEVELOPMENT_SETUP.md) — Detailed guide on SDK prerequisites, dependencies, testing, building APKs, and code generation.

---

## Project Structure

```text
offline_bill/
├── android/                 # Android native project (compileSdk 36, minSdk 24)
├── assets/                  # Application assets (bundled fonts, static resources)
├── docs/                    # Architecture, planning, and setup documents
│   ├── planning/
│   └── research/
├── lib/
│   ├── app/                 # Entry point, bootstrap, GoRouter, theme
│   │   ├── app.dart
│   │   ├── bootstrap.dart
│   │   ├── router.dart
│   │   └── theme/
│   ├── core/                # Core domain primitives, config, errors, logging
│   │   ├── config/
│   │   ├── dates/           # AppDate calendar date value object
│   │   ├── errors/
│   │   ├── ids/             # UUID generator interface and implementation
│   │   ├── logging/
│   │   ├── money/           # Money (integer paise) arithmetic & rounding
│   │   └── quantity/        # Quantity (milli-units) arithmetic & parsing
│   ├── database/            # Drift SQLite database, schema tables, type converters
│   │   ├── app_database.dart
│   │   ├── connection.dart
│   │   ├── converters/
│   │   └── schema/
│   ├── features/            # Feature modules (domain/application/data/presentation)
│   │   ├── business_profile/ # Profile and sequence management
│   │   ├── customers/       # Customer directory, search, CRUD, soft-archive
│   │   ├── invoices/        # Invoices: drafts, atomic numbering (INV-000001), snapshot freezing, issue, cancellation
│   │   ├── services/        # Service catalogue, rates, units, soft-archive
│   │   └── settings/        # Theme mode and app preferences
│   ├── shared/              # Shared widgets, formatters, and utilities
│   │   └── pdf/             # Offline A4 PDF renderer, filename sanitization, share/print service
│   └── main.dart            # Application main entry point
├── test/
│   ├── unit/                # Unit tests (money, quantity, dates, invoice engine)
│   └── widget/              # Widget smoke and navigation tests
└── pubspec.yaml             # Pinned Flutter/Dart dependencies
```

---

## Quick Start

### 1. Run Flutter Diagnostics
```bash
flutter doctor -v
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Run Static Analysis & Tests
```bash
flutter analyze
flutter test
```

### 4. Build Debug APK
```bash
flutter build apk --debug
```

For more details, see [`DEVELOPMENT_SETUP.md`](docs/DEVELOPMENT_SETUP.md).

## License

OfflineBill is licensed under the [GNU General Public License v3.0 only](LICENSE) (`GPL-3.0-only`). Bundled fonts and other third-party components retain their respective licenses.
