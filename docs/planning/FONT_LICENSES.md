# Font Assets and Redistribution Licenses

This document records the redistribution license and source verification for fonts bundled with OfflineBill, adhering to decision **D15** and the open question resolution in `TECHNICAL_DECISIONS.md`.

---

## 1. Bundled Fonts

OfflineBill bundles the following TrueType fonts in `assets/fonts/`:

| File | Font Family | Style / Weight | Source | License |
|---|---|---|---|---|
| `assets/fonts/roboto-regular.ttf` | Roboto | Regular (400) | Google Fonts / Material Design | Apache License, Version 2.0 |
| `assets/fonts/roboto-bold.ttf` | Roboto | Bold (700) | Google Fonts / Material Design | Apache License, Version 2.0 |

---

## 2. Redistribution License

The bundled Roboto font is licensed under the **Apache License, Version 2.0**.
The full text of the license is included alongside the font files at:
- [`assets/fonts/roboto_license.txt`](file:///d:/OfflineBill/assets/fonts/roboto_license.txt)

### Apache License 2.0 Summary
- **Commercial use:** Allowed.
- **Modification:** Allowed.
- **Distribution:** Allowed.
- **Sublicensing:** Allowed.
- **Patent use:** Allowed.
- **Private use:** Allowed.
- **Conditions:** Inclusion of copyright notice and license text in redistributed copies.

---

## 3. Glyph Coverage & Offline Operation
- **Indian Rupee Symbol (`₹`, U+20B9):** Verified and supported directly within the bundled glyph set.
- **Offline Guarantee:** Fonts are bundled directly into the application package (`assets/fonts/`). No network requests, Google Fonts CDN calls, or internet permissions are used during PDF generation or document preview.
