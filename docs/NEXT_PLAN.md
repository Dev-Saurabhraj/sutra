# What is left: plan for Phases 10–12

Audit date: 11 Dec 2026. Sources checked: `README.md` (§2 feature map, §4 phases, §6 log), `Plan.md` (the wider
"MSME Business OS" vision), and the code in `backend/` and `sutra/`.

**Result:** every feature in the README's Phases 0–9 is built. What remains falls into three groups:

1. **Go-live gaps.** These are not features, but a real pilot cannot run without them: OTP, fonts, release build, CI, backups.
2. **Open features already in the README:** part shipments (P19a), minimum-wage check (L4), more languages (P29), push when
   the app is closed (X5b), live GSTIN status (X7b), a payment gateway behind advances, and catalog background removal.
3. **Gaps found in `Plan.md`** that fit Sutra's users: sales returns with credit notes, recurring costs, and asking
   questions of your business in plain words. The other `Plan.md` items are listed at the end with the reason they are
   not planned.

Each item below follows the 5-step intake in PLAN §6.

---

## Phase 10: Go-live basics

Goal: one real producer can install a release build, log in with a real SMS, and lose no data.

### R1 · Real OTP delivery
- **Problem:** login works only with the dev OTP `123456`. `LogOtpSender` (`backend/src/modules/auth/otp-sender.ts`)
  only writes the code to the log, so a new user can never sign up.
- **Feasibility:** 🟡. Indian SMS needs TRAI DLT registration (entity + template) with the provider: a few days of
  paperwork, about ₹0.15–0.25 per SMS. A WhatsApp authentication template is the alternative and reuses the WhatsApp
  module, but it needs the business number to be verified.
- **Solution:** add `SmsOtpSender` (MSG91 or 2Factor) and `WhatsAppOtpSender` that implement the existing `OtpSender`
  strategy, chosen in `container.ts` from config. Keep `LogOtpSender` for development only, and refuse to start in production without a real sender. Limit
  sends to 3 per number per 10 minutes. The OTP text is in Hindi and English.
- **Placement:** `auth` module, `config`, `container.ts`. No app change.
- **Done when:** a number that is not in the seed data receives an SMS code on a real phone and finishes onboarding.

### R2 · Fonts bundled as assets
- **Problem:** `google_fonts` downloads the fonts on first run. With no network, Devanagari falls back to a system font and the
  layout shifts.
- **Feasibility:** 🟢
- **Solution:** put the used font files under `sutra/assets/fonts/`, declare them in `pubspec.yaml` and set
  `GoogleFonts.config.allowRuntimeFetching = false`. Check that the licence (OFL) file ships with the fonts.
- **Placement:** `sutra/pubspec.yaml`, `lib/design/` theme.
- **Done when:** a fresh install with the network off shows the same text as with it on.

### R3 · Android release build
- **Problem:** `android/app/build.gradle.kts` still has the template application ID and debug signing.
- **Feasibility:** 🟢
- **Solution:** set the real application ID (for example `in.sutra.app`), add a release signing config that reads `key.properties`
  (git-ignored), and enable R8. Write the keystore backup steps down; losing the keystore means no updates.
- **Done when:** `flutter build appbundle --release` gives a signed bundle that installs on a 2 GB phone.

### R4 · CI
- **Problem:** nothing checks a change before it lands, and `backend/` and `sutra/` are separate git repos.
- **Feasibility:** 🟢
- **Solution:** add a GitHub Actions workflow to each repo. The backend workflow runs `npm ci`, `npm run typecheck` and `npm test`, with Postgres as
  a service container. The app workflow runs `flutter analyze` and `flutter test`.
- **Done when:** a pull request with a failing test shows a red check.

### R5 · Backups and restore
- **Problem:** the books of a real business live in one Postgres volume. DPDP C2 also requires security safeguards.
- **Feasibility:** 🟢
- **Solution:** take a nightly `pg_dump` (compressed and encrypted) to storage in an Indian region, keep 14 daily and 6 monthly copies,
  and test the restore steps once a month. Add a runbook in `docs/`.
- **Done when:** the database is restored from last night's backup into a fresh container, and Rohit's khata matches.

### R6 · Low-end phone check (manual)
- Run the README Phase 1b checklist on a 2 GB Android phone: Hindi speech recognition, bill snap with ML Kit, cold start,
  and memory use on the goods screen. Record the results in `docs/`.

---

## Phase 11: Finish the open features

### P19a · Part shipments
- **Problem:** Kaveri wants 200 sarees and 120 are ready. Today an order can be dispatched only once and only in full
  (`Order.dispatchedAt` / `lrNumber` / `dispatchPhoto`), so the ready goods wait and the money waits with them.
- **Feasibility:** 🟢
- **Solution:** add a new `Shipment` model (`orderId`, quantity, `invoiceId`, transporter, LR, photo, `dispatchedAt`,
  `deliveredAt`). Each dispatch takes up to the remaining quantity, then writes stock out, its own tax invoice or bill of supply, and money to collect, in one
  transaction. Any advance is taken off the first invoice. The order counts as dispatched when the shipped quantity equals the ordered
  quantity, and its on-time rate uses the last shipment. The e-way bill check runs per shipment. The migration is non-destructive: one
  `Shipment` is backfilled from every order that is already dispatched, and the old columns are read until a later cleanup.
- **Placement:** `orders` module, `engine/order-flow`, `invoices`, `market` (buyer tracking lists the shipments). In the app:
  the order screen shows "Send what's ready: 120 of 200", and the buyer's tracking screen gets a shipment list.
- **Done when:** Rohit sends 120 now and 80 next week. The buyer sees two shipments with two invoices, and the khata adds
  up to the order total.

### S1 · Sales returns and credit notes (from `Plan.md`)
- **Problem:** a buyer sends back 5 damaged sarees. There is no way to take the stock back, reduce what the buyer owes,
  or lower the output tax. Under GST, a price cut or a return after the invoice needs a **credit note** (CGST s.34), and
  missing it means paying tax on a sale that did not happen.
- **Feasibility:** 🟢. A credit note must point to the original invoice, use its own number series, and be reported by
  30 November after the end of the financial year (or the annual return date, if earlier). A composition dealer issues it without tax. *Check
  with a CA before launch*, as for the other GST rules.
- **Solution:** add `CREDIT_NOTE` and `DEBIT_NOTE` to `InvoiceKind`, with an `originalInvoiceId` link and a series per financial year
  from the numbering factory. A "Return / price cut" action on an invoice writes a `RETURN` stock movement (back to ready
  or to damaged), a credit note PDF, a khata entry that lowers what the buyer owes, and a GST summary that nets it out. Credit notes go in the
  GSTR-1 `cdnr` / `cdnur` sections of the JSON export, and a late credit note goes on the GST issues list.
- **Placement:** `invoices` (factory and PDF), `inventory` (movement kind), `khata`, `gst` (summary and export). Voice:
  "Kaveri ne 5 saree wapas ki" becomes a new `ReturnHandler` (extend, don't edit).
- **Done when:** Kaveri returns 5 sarees. Stock goes up by 5, a credit note PDF is shared, her balance drops, and this month's GST due
  falls by the right amount.

### L4 · Minimum-wage check
- **Problem:** a master weaver may set a piece rate below the state minimum without knowing it.
- **Feasibility:** 🟡. Rates differ by state, trade and skill level and change about twice a year, so the table must be maintained.
- **Solution:** keep a `MinimumWage` table as data (state, trade, skill, per day or per piece, effective from, source URL). It is
  seeded for MP (Chanderi) and UP (Moradabad) from the official notifications. When a worker's rate is set, or at pay time, a rate below
  the minimum shows a gentle warning with the source. It **never blocks**, and it shows "check with your labour office". If the state has no rate
  in the table, the app says nothing (no guessing).
- **Placement:** `labour` module plus a pure function in `wages.ts`, and a seed. In the app, a warning line on the worker sheet.
- **Done when:** setting Salim's day rate below the MP minimum shows the warning and a link to the notification.

### E2 · Recurring running costs (from `Plan.md`)
- **Problem:** rent and the phone bill are the same every month. Entering them by hand is easy to forget, and the month's profit
  (K3) comes out too high.
- **Feasibility:** 🟢
- **Solution:** a "repeats every month on day N" switch when adding a cost. The morning job raises an in-app alert on that day, and one tap
  records it (the amount can be changed). Nothing is recorded automatically, because money entries need the owner.
- **Placement:** `expenses` (new `RecurringExpense` model), `jobs/morning-brief`, `alerts`. In the app, the costs sheet and an alert chip.
- **Done when:** rent set to repeat on the 5th appears as a one-tap alert on the 5th, and profit includes it once tapped.

### C7 · Catalog background removal
- **Problem:** product photos taken on a bed or a floor look less trustworthy to buyers.
- **Feasibility:** 🟡. The model is about 40–170 MB and needs a lot of CPU, so it runs on the server and is optional.
- **Solution:** add a `BackgroundRemover` strategy. The first strategy is an `rembg` sidecar container in `docker-compose`. The fallback is today's `ImageCleaner`
  (straighten, crop, light). The maker sees before and after and picks one, and colours are never changed.
- **Done when:** a saree photo on a bedsheet becomes a clean white-background listing photo, and the maker approves it.

---

### V1 · P10c · AL1: Voice and bill accuracy ✅ done (11 Dec 2026)

Verified: backend typecheck clean and 140 tests (text tools, number words, rule parser, learning, Hindi bill text);
app analyzer clean and 100 tests (photo check, script merge, choose-item models). End to end against the API: an
unnamed item is asked and saving is refused until it is chosen; the choice is remembered and the next note, in
Devanagari too, is understood without asking. Not yet tried on a real phone: the document scanner, the Devanagari
model, and the blur/dark limits (set low; the owner can always go ahead).
- **Problem:** voice notes that don't name the item are recorded against the first product without asking. Number
  words above ten ("do hazaar", "dedh") and Hindi-script names ("सलीम" for Salim) are missed. Bill photos are
  taken crooked or blurred, and Hindi text on *kachcha* bills is not read. The same correction has to be made again
  every time.
- **Feasibility:** 🟢. No new accounts. The ML Kit document scanner works on Android only (Google Play services);
  other platforms keep the image picker.
- **Solution:**
  - **V1 voice:** each action says whether the item was `guessed`. The preview asks "कौन सा माल?" with chips, and the
    server refuses to save until it is answered. Number words up to lakh, plus fractions (sava, saade, paune, dedh,
    dhai), and Devanagari digits are read. Names are matched by sound across scripts (सलीम ↔ Salim). The rule parser
    also understands purchases ("5 kilo resham aaya").
  - **P10c bill photo:** on Android the document scanner (edges, angle, shadow) is used. Every photo goes through a
    blur and darkness check ("retake or use anyway?"). The phone also runs ML Kit's Devanagari recognizer, and the text
    parser accepts Hindi item names and Hindi totals and dates.
  - **AL1 learning:** an `Alias` table records what the owner chose. In voice, the words spoken for the item map to the
    product or material chosen. In bills, each supplier's line description maps to the material chosen. Aliases are
    applied before any guessing, passed to Claude as hints, included in the data export, and deleted with the account.
- **Placement:** `ai/` (number words, phrase keys), `modules/voice` (fix endpoint), `modules/aliases` (new),
  `modules/bills` (apply and learn), `privacy`. In the app: voice preview chips, the bill capture flow, and photo quality.
- **Done when:** "Salim ko do hazaar diye" is a ₹2,000 wage to Salim. "4 lal wali bani" asks which item once, and the
  next time it doesn't ask. A Mahalaxmi bill line "Zari 2ply golden", matched to Zari once, is matched by itself on
  the next bill. A blurred photo gets a retake prompt.

## Phase 12: Reach (each item needs an outside account, partner or person)

### Q1 · Ask your business (from `Plan.md`)
- **Problem:** Rohit wants to ask "aaj kitni sale hui?" or "kisne paisa nahi diya?" and hear the answer. Today he
  has to find the right screen.
- **Feasibility:** 🟢 for read-only questions. Writes already go through voice preview → confirm.
- **Solution:** answers are **read-only**, built from the existing services (home summary, khata, stock health, GST summary, labour,
  profit). The `Asker` strategy tries Claude with tool use over those read-only tools first. The fallback is a rule-based intent matcher
  for about 12 fixed questions in Hindi, Hinglish and English. The answer is spoken (TTS) and links to the screen it came from. A question that sounds like an
  entry ("6 saree bani") is passed to the voice-entry flow.
- **Placement:** new `ask` module and an "Ask" mode on the voice screen.
- **Done when:** with no AI key set, "kisne paisa nahi diya?" reads out the top 3 people who owe money with amounts, and a tap opens the khata.

### X5b · Push notifications when the app is closed
- **Needs:** a Firebase project (FCM). 🟡
- **Solution:** a `DeviceToken` table and a `PushChannel` message strategy called by the event bus (Observer) for a new
  order, critical low stock, wages overdue, and the 8 AM morning summary. The notification text comes from the same Hindi or English alert,
  and the user can turn off each kind of notification.
- **Done when:** with the app closed, a buyer's request makes Rohit's phone ring with a Hindi notification.

### P29 · A third language
- **Needs:** a human translator for every phrase. Money and legal words cannot be left to machine translation. 🟡
- **Solution:** pick **one** language from the first pilot cluster's region (for example Marathi or Tamil). Add the field to
  `T(...)` with an English fallback, set the STT and TTS locale, and review every screen with a native speaker.
- **Done when:** a native speaker uses login → home → voice → khata without English.

### X7b · Live GSTIN status
- **Needs:** a paid GST Suvidha Provider (GSP) account. 🟡
- **Solution:** a `GstinVerifier` chain: checksum (today) → GSP lookup (active, cancelled or suspended, legal name), cached for
  24 hours. A cancelled supplier GSTIN raises "ITC at risk" on the bill and in the issues list.

### B8b · Payment gateway behind advances
- **Needs:** a licensed payment aggregator (Razorpay or Cashfree) and KYC for each producer (route or sub-merchant). 🔴→🟡
- **Solution:** a `PaymentCollector` strategy behind the existing advance flow. The gateway's payment link and webhook
  replace the manual UTR step. Direct UPI stays the default, so Sutra still never holds money unless a licensed party does.

---

## Not planned from `Plan.md`, and why

| Item | Why not for Sutra now |
| --- | --- |
| POS counter billing, barcodes | Our users are producers, not counter shops. The sale flow and voice already cover walk-ins. |
| Full double-entry books, balance sheet | The CA keeps the books. We give clean exports (GST, khata CSV) and month profit. Building an accounting engine is a separate product. |
| Amazon / Flipkart / Meesho sync | Needs seller-API partnerships. The ONDC catalog (X8) is our marketplace route. |
| Growth agent that finds leads | Scraping contacts raises privacy (DPDP) and spam risk. The bazaar brings buyers to makers instead. |
| Multi-warehouse, batches | Small producers have one workshop. Revisit if a pilot needs it. |
| Stack change (NestJS, Redis, BullMQ, React Native) | The current stack works and is tested. Changing it adds risk for no user benefit. |
| Excel/CSV import of past data | Our users keep paper records, so there is nothing to import. Onboarding templates fill in the setup. Revisit if a trader pilot asks. |

## Suggested order

1. **Phase 10 first** (R1–R5). Without real OTP and backups there is no pilot.
2. **S1 credit notes**, then **P19a part shipments**. Both are money and GST correctness for orders that already exist.
3. **Q1 ask**, **E2 recurring costs** and **L4 minimum wage**: small, high-value additions to daily use.
4. **Phase 12 items** as soon as each outside account (Firebase, GSP, gateway, translator) is ready.
