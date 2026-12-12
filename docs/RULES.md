# Sutra rules

These rules apply to everyone who changes this repository: people and AI assistants. If a rule blocks you,
change the rule in a reviewed commit; don't quietly break it.

- **A. Engineering rules**: how we write code
- **B. Product rules**: how the app must behave for users
- **C. Regulatory rules**: what the law requires of us

---

## A. Engineering rules

### A1. Architecture

1. **Backend layers, one direction only.** `routes → controller → service → repository → Prisma`.
   - A controller parses and validates input and shapes the output, nothing more.
   - Services hold business rules. They never touch `req` or `res`.
   - Repositories are the only code that imports Prisma.
2. **Pure domain logic.** Planning code (`engine/`) and GST code (`shared/gst/`) are pure functions over plain data.
   They have no database calls, no `Date.now()` hidden inside (pass `now` in), and they have unit tests.
3. **One composition root.** All wiring happens in `backend/src/container.ts`. No module-level singletons except the
   logger and config.
4. **Modules are vertical.** `src/modules/<name>/` owns its routes, controller, service, repository and schemas.
   A module may call another module's **service**, never its repository.
5. **Flutter is feature-first.** `lib/features/<feature>/{data,domain,presentation}`.
   - Presentation depends on domain interfaces.
   - Only `data/` knows about Dio or JSON.
6. **Extend, don't edit (Open/Closed).** A new voice action, AI provider, message channel or industry is a new class,
   a new registry entry or a new database row. It should not mean edits to `if/else` chains spread across files.

### A2. SOLID in practice

| Principle | What it means here |
|---|---|
| Single responsibility | One reason to change per class/file. If a file has "and" in its description, split it. |
| Open/closed | Registries and strategies (`VoiceActionHandler`, `AiProvider`, `InvoiceFactory`) instead of switch statements. |
| Liskov | Every `AiProvider` must honour the same contract, including "return `null`, don't throw, on failure". |
| Interface segregation | Small repository interfaces per aggregate, not one `Database` god-object. |
| Dependency inversion | Services receive dependencies in their constructor. Tests pass fakes. |

### A3. Code style

- TypeScript `strict`. No `any` without a one-line comment saying why.
- Dart: `flutter_lints` plus the stricter rules in `analysis_options.yaml`. `flutter analyze` must be clean.
- Names say what things are in business words: `materialHealth`, `daysLeft`, `reorderBy`. Avoid `data`, `info`, `helper`.
- Comments explain *why*. Don't comment *what*.
- Functions stay under ~40 lines. Files stay under ~300 lines; split them when they grow past that.
- No dead code, no commented-out code, no TODO without an owner and a phase (`// TODO(phase-2): ...`).

### A4. Data rules

- **Money:** `Decimal(14,2)` in Postgres. Repositories convert it to `number` at the boundary, and every money result
  passes through `round2()`. Never compare money with `===`; use `Math.abs(a - b) < 0.01`.
- **Quantities:** `Decimal(14,3)`.
- **Stock is a ledger.** Every change to stock writes a `StockMovement` with `kind` and `source`, in the same transaction
  as the stock update. Nothing edits stock without a movement.
- **Writes that span tables run in `prisma.$transaction`.**
- **IDs:** `cuid()`. Order codes (`SUT-1042`) and invoice numbers come from their own numbering services.
- **Time:** store UTC and show IST. Financial year = 1 April – 31 March.
- **Idempotency:** mutating endpoints called from the app accept an `Idempotency-Key` header. A retry must never record
  a sale twice.

### A5. API rules

- REST under `/api/v1`. Plural nouns, kebab-case paths: `/api/v1/stock/materials/:id/reorder`.
- Every input is validated with **zod** at the controller.
- Error body is always `{ "error": { "code": "STOCK_NOT_ENOUGH", "message": "...", "details"?: ... } }` with the
  correct HTTP status. Never leak stack traces.
- Responses are camelCase JSON, ISO-8601 dates, and money as numbers rounded to 2 decimal places.
- Lists are paginated with `?cursor=&limit=` once they can exceed 50 rows.
- Breaking changes need a new version prefix.

### A6. Testing

- Engine, GST and voice parsing have unit tests (Vitest). A bug fix starts with a failing test.
- Every service has at least one happy-path and one failure-path test with fake repositories.
- Flutter: unit tests for formatters/controllers, widget tests for design-system components.
- `npm test`, `flutter analyze` and `flutter test` must pass before merging.

### A7. Security

- Secrets only in `.env`, which is git-ignored. `.env.example` lists every variable with a safe default.
- JWT access tokens last 15 minutes; refresh tokens last 30 days, are stored hashed and rotate on every use.
- OTPs are hashed, expire in 5 minutes, allow 5 attempts, and are rate-limited per phone and per IP.
  The dev OTP works only when `NODE_ENV=development`.
- Every query for producer data is scoped by the authenticated `producerId`. Never trust an id sent by the client.
- On Flutter, tokens live in `flutter_secure_storage`, not in shared preferences.
- Uploaded files are checked by type and size (≤ 8 MB) and stored outside the web root under random names.

### A8. Git and workflow

- Branch per feature: `phase-1/voice-entry`. Small commits with imperative messages.
- Every PR says which feature IDs (PLAN §2) it touches and how it was tested.
- Each new requirement follows the 5-step intake in PLAN §6 before any code is written.

---

## B. Product rules

1. **Hindi first, voice first.** Every screen works in Hindi, every result can be read aloud, and every input has a
   voice or photo path. Typing is the fallback, not the default.
2. **AI drafts, people decide.** Nothing read by AI (bill, voice note, story, translation) is saved until the user
   confirms a preview. Keep the original photo or transcript with the record.
   *Agents (AG1):* an owner's **Accept** on an agent's plan confirms the actions that plan lists (ask the advance,
   send the listed purchase orders, tell the buyer). Agents never record money as received and never settle the khata:
   a person confirms every rupee.
3. **No dead ends.** Every AI feature has an offline or rule-based fallback, plus a manual path.
4. **If it isn't ready, it isn't shown.** No placeholder buttons, no "coming soon" screens in builds that go to users.
5. **Honest numbers.** "Can Deliver" never promises more than the engine computes. Quotes show the date the full
   quantity can be delivered, not just the optimistic one.
6. **Plain words.** Write "धागा कम है, 6 दिन में ख़त्म" and never "Inventory threshold breached".
   Use ₹ with Indian digit grouping (₹1,23,456).
7. **Big touch targets.** At least 48 dp, primary actions in thumb reach, and contrast that meets WCAG AA.
   The app must run on a 2 GB RAM Android phone.
8. **Undo over confirm-dialogs** wherever the action can be undone; confirm only before irreversible actions
   (settling khata, sending to a buyer).
9. **Respect the user's data.** No selling or sharing data. Buyers see only what the producer published.
10. **Industry-neutral.** Never hard-code "saree", "loom" or "yarn" in logic. Use the industry profile (machine word,
    units, categories).

---

## C. Regulatory rules

> Sutra is a bookkeeping and selling aid, not a tax filer or a payment collector. A CA reviews every GST export.
> Re-check every threshold below against the current CBIC / MeitY notifications before each release.

### C1. GST

- **Tax invoice fields (Rule 46):** supplier name, address and GSTIN; invoice number (unique, consecutive per financial
  year, ≤ 16 characters); date; recipient name, address and GSTIN (if registered); place of supply; HSN; description;
  quantity and unit; taxable value; rate and amount of CGST/SGST or IGST; total; signature or digital signature.
- **HSN digits on B2B invoices:** 4 digits when aggregate turnover ≤ ₹5 crore, 6 digits above that.
- **Intra-state supply → CGST + SGST; inter-state supply → IGST.** Place of supply is the buyer's state for goods
  delivered there.
- **Composition taxpayers** issue a *Bill of Supply* stating they are not eligible to collect tax, **cannot make
  inter-state supplies**, and do not claim ITC. The app enforces all three.
- **Unregistered producers** cannot issue tax invoices. Handicraft sellers exempt from registration for inter-state
  supply need a PAN and an e-way bill for every inter-state movement.
- **E-invoicing (IRN)** is not needed below the notified turnover threshold (₹5 crore at the time of writing). Keep the
  invoice model compatible with it so it can be added later.
- **E-way bill** for consignments over ₹50,000 (and for the handicraft case above). The app prompts and prefills; the
  user generates it on the portal.
- **ITC** is shown only as "likely eligible". Final eligibility depends on GSTR-2B and the CA's review.
- **Exports are labelled "Review before filing".** Sutra never files returns on the user's behalf.

### C2. Data protection: DPDP Act 2023 and DPDP Rules 2025

The rules are being phased in: consent-manager rules around Nov 2026, core duties around May 2027. We comply now.

- **Notice and consent** at signup, in the user's language: what we collect, why, how long we keep it, how to withdraw.
- **Purpose limitation:** phone number for login, business data for bookkeeping and selling. We do not train models on user data.
- **Rights:** in-app *Download my data* and *Delete my account* (Phase 6). Deletion keeps only GST records the law
  requires (see C1).
- **Security:** encryption in transit (TLS) and at rest (managed Postgres), least-privilege database users, access logs.
- **Breach:** follow the documented incident runbook. Notify the Data Protection Board and affected users within the
  timelines in the Rules.
- **Children:** the app is for adults running businesses. No features target under-18s.
- **Hosting:** production data in an Indian region.

### C3. Messaging

- WhatsApp click-to-chat (`wa.me`) links are allowed now.
- Automated WhatsApp messages only through the official Business Platform, with approved templates, opt-in, and a
  per-message cost budget.
- No marketing messages without explicit opt-in.
- AG1 agents reply to a buyer who wrote first (inside WhatsApp's 24-hour service window). Messages after that window
  (dispatch, payment reminders) need approved utility templates before going live on the Cloud API.

### C4. Payments

- Only **UPI intent links** (`upi://pay`) until we partner with a licensed payment aggregator. Sutra never holds or
  routes user money.
- Payment reminders must be polite, factual, and include an opt-out. Citing Sec. 43B(h) is allowed only when the
  producer has a valid Udyam number and is micro or small.

### C6. Labour and wages (Code on Wages, 2019 — in force since 21 Nov 2025)

- **Pay on time.** Each worker has a pay cycle, and the app shows a *pay-by* date. Weekly cycles are due by the last
  working day of the week; monthly cycles are due before the 7th of the next month. Unpaid wages from an earlier period
  are shown as **overdue**.
- **Deductions are capped at 50%.** Advance recovery in one pay period can never exceed half of that period's wages.
  The server enforces this (`settle()`); the client only displays it.
- **Advances are separate from wages.** An advance is a payment, not negative wages. It shows as *advance pending*
  until it is recovered.
- **Wage slips.** After a wage payment, offer a slip showing earned, advance adjusted, paid and still due.
- **No silent edits.** Work and payments are append-only records. A correction is a new entry, not an edit.
- Minimum wages differ by state and trade. The L4 check only warns below the unskilled floor; never show a rate as
  "legal" or "fair".

### C7. AI

- Third-party AI providers get only what the task needs (a bill photo, a transcript), never the whole account.
- Store which provider and model produced each AI draft. Users can see that a result came from AI ("Sutra ने पढ़ा").
- Product stories must never invent awards, certifications, GI tags or numbers.
