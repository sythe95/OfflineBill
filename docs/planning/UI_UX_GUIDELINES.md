# UI/UX Guidelines

## 1. Design intent

Build a calm, professional tool for issuing invoices and collecting payments.

Prioritize readable amounts, clear status, a short path to a new invoice, and forms that work well on a small Android screen. Avoid unnecessary animations, nested card grids, ad-like promotional banners, and a bottom bar with destinations unrelated to the MVP.

## 2. Navigation structure

Use a four-destination bottom navigation bar:

1. **Home** — outstanding total, overdue count, New invoice, recent activity.
2. **Invoices** — all invoices, search, status/date filters.
3. **Customers** — customer list and create/edit/archive.
4. **Services** — catalogue and create/edit/archive.

Settings and business profile open from a simple top-right profile/settings affordance in Home; backup/restore is in Settings. Invoice details and forms are pushed routes, not bottom tabs. Keep each tab's scroll position and search state when switching tabs.

## 3. Key screen layouts

### Home

- App bar: business name and settings/profile icon.
- Primary action: prominent **New invoice** button near the top.
- Outstanding summary: one strong figure, overdue amount/count when applicable, tap to open filtered Invoices.
- Recent invoices: up to five compact rows with number, customer, date, total, balance, and derived status.
- First-use empty state: one sentence and **Create first invoice** action; no chart or fake example data.
- Keep to one summary region and one list; avoid several decorative cards.

### Invoice list

- Search field at top; filters for status and date range behind a filter button.
- Sort menu with newest first, oldest, invoice number, due date, balance.
- Rows display invoice number, customer, date, total, balance, and a text+color status label. Do not use color alone.
- Persistent new-invoice affordance accessible without obscuring results.
- Empty list, no-result search, and no-result filters each explain the difference and offer the next action.

### Invoice editor

Use a single scrollable form with section headings, not a multi-step wizard that hides the total.

1. Customer picker/create inline and invoice date/due date.
2. Itemized service rows; each row has description/service, quantity, unit label, rate, and optional discount. Allow reorder and remove with undo while draft.
3. Add service / one-off line action.
4. Invoice discount and labeled additional charges.
5. Live total summary fixed near bottom on larger screens; on small screens use a compact total bar that expands to full breakdown.
6. Primary bottom action **Review invoice** or **Save draft**. Issue action is explicit on review screen.

Show validation next to the field and a short summary when issuing is blocked. Preserve draft input if navigating to add a customer/service. Never use a silent auto-save success indicator as a substitute for a clear save state.

### Invoice review and detail

- Review lists seller, customer, dates, lines, discounts, charges, total, and confirmation before issue.
- Issued detail is read-only with prominent total/balance/status.
- Actions: View/share PDF, Record payment, Cancel invoice (only when unpaid), and Create replacement when cancelled.
- Payment history is visible with date, method, amount, and reference/note when present.
- A mistaken payment can be voided from its history row with a required reason and confirmation; show it as Voided and keep it visible. Do not expose edit/delete.
- Do not offer Edit/Delete on issued invoices. Explain cancellation and replacement in plain language.

### Customer list and form

- Search-first list with customer name and optional phone; tap opens details/history.
- Form uses visible labels, optional fields marked as optional, no cryptic placeholders.
- Save action stays reachable when keyboard is open (scroll/resize appropriately).
- Archive action is separated from Save and confirms that the customer remains on existing invoices.

### Services list and form

- Show service name and default unit price in compact list rows.
- Add/edit form: name, optional description, unit label, default rate.
- Avoid inventory counts and stock controls in MVP.
- Archive confirmation states that past invoices remain unchanged.

### Business profile and settings

- First-run profile uses one short screen with required name and optional fields grouped clearly.
- Settings list: Business profile, Invoice numbering, Appearance, Backup & restore, About/open-source licenses.
- Theme options: System, Light, Dark.
- Never put backup encryption passphrase into an ordinary settings text field or save it.

### PDF preview

- Show the actual document at readable zoom with page controls when multi-page.
- Provide clearly labeled Share, Print, and Save a copy actions where platform APIs support them.
- Use standard A4 proportions and original visual design; ensure seller and invoice number are visible at a glance.
- Preview uses the immutable issued snapshot. A draft preview is marked Draft and has no allocated invoice number.

## 4. Visual system

### Typography

- Use Material 3 type roles with a legible bundled font only after confirming its redistribution license; system font is an acceptable MVP fallback.
- Body text target 14–16sp; form labels at least 14sp; primary totals 24–32sp depending on space.
- Numeric amounts use tabular figures when supported. Keep currency symbol and amount together where possible.
- Avoid all-caps labels for important information; use sentence case.

### Spacing and shape

- Use a 4dp base spacing scale (4, 8, 12, 16, 24, 32).
- Standard horizontal content inset 16dp on phones; align page titles, fields, and list rows to the same grid.
- Minimum interactive touch target 48×48dp with spacing between destructive actions.
- Use subtle dividers and restrained elevation; do not wrap every field/list row in a card.
- Allow text wrapping for long names and descriptions; avoid truncating invoice amounts or status.

### Color, status, and dark mode

- Define semantic color tokens for primary, surface, on-surface, outline, error, warning, success, and overdue.
- Contrast must meet WCAG AA for normal text where feasible (4.5:1); do not rely on red/green alone to communicate invoice status.
- Support System, Light, and Dark themes. Check PDF colors separately; PDF remains high-contrast on white paper irrespective of app theme.
- Status labels always include text: Draft, Unpaid, Partially paid, Paid, Overdue, Cancelled.

## 5. Interaction rules

- No animation is required to complete a task. Use short, non-blocking transitions only where they clarify navigation.
- Keyboard types match input: decimal numeric for quantity/rate/discount, email for email, phone for phone; never prevent paste.
- Preserve input across rotation/recreation where supported by the chosen Flutter state setup and across inline selection routes.
- Disable submit while saving and show progress. Provide retry on recoverable errors; do not clear a form after a failed write.
- Confirm destructive draft deletion and invoice cancellation. Cancellation explains that the numbered record remains in history.
- Use native Android share/document pickers; clearly distinguish app save success from opening a chooser.

## 6. Accessibility and device fit

- Set semantic labels for icon-only actions and announce validation errors.
- Support Android font scaling without clipping; check 1.3× and 2.0× text scale.
- Ensure TalkBack focus order follows the visual reading order; avoid unlabeled icon-only status.
- Test 320dp-wide phone layouts, portrait first; support landscape where it remains readable, but do not require tablet-specific layouts for MVP.
- Ensure buttons remain usable with large text and keyboard; provide scrollable content instead of overflow.
- Respect system reduced-motion/accessibility preferences; no essential information is animation-only.

## 7. Evidence distinction

The invoice layouts include seller and bill-to details, line items, totals, balance, and terms.
