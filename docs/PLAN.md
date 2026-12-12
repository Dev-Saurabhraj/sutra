# Sutra — plan, feature map and requirements log

A Hindi-first, voice-first business app for small producers (weavers, brass workers, toy makers, potters,
food processors, small machine shops). It turns the **bill photos** and **voice notes** they already make
into **stock tracking**, **GST paperwork** and **direct bulk buyers** — no agent, no accountant.

| Folder                                                      | What it is                                                                                                   | Status                             |
| ----------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ | ---------------------------------- |
| [`sutra/`](../)                                         | **Flutter app** (producer app first, buyer + cluster modes later)                                      | Phase 1 in progress                |
| [`backend/`](https://github.com/Dev-Saurabhraj/sutra_backend)                                     | **New Node.js + Express + TypeScript API**, PostgreSQL, Docker                                         | Phase 1 in progress                |
| [`thread/`](https://github.com/Dev-Saurabhraj/thread)                                       | The original Next.js website (hackathon prototype). **Reference only** — logic was ported, not reused | Frozen                             |
| [`Sutra_Project_Proposal.pdf`](Sutra_Project_Proposal.pdf) | Hackathon proposal (Build for Bharat, Track 4)                                                               | Source of truth for the problem    |
| [`docs/RULES.md`](RULES.md)                           | Engineering, product and regulatory rules                                                                    | **Read before contributing** |
| [`docs/DESIGN.md`](DESIGN.md)                         | The "Bahi" design language for the app                                                                       | Read before building UI            |

---

## 1. Who we build for

**Rohit , 45, master weaver in Chanderi (MP).** 12 looms, hired weavers, buys silk/cotton/zari from Surat,
sells through agents who take 20–30%. Speaks Hindi, basic Android phone, keeps a paper *bahi-khata*. Uses WhatsApp
photos and voice notes every day; has never used business software.

Three pains, all at once:

1. **No idea of stock** → material runs out mid-order, or cash is stuck in excess stock.
2. **GST is confusing** → bills pile up, CA types everything at month-end, input tax credit is lost.
3. **Cannot reach big buyers** → agents take the margin; buyers don't trust small producers to deliver on time.

The engine is the same for every industry: **raw material → (recipe) → production → finished goods → buyers**.
Only *settings* change per industry (materials, units, recipe, capacity unit, HSN/GST rates, language).

---

## 2. Complete feature map

Legend — **Source**: `PDF` = proposal, `WEB` = already built in `thread/`, `NEW` = discovered during research (§3).
**Phase**: see §4.

### 2.1 Producer App (Flutter, Hindi + voice first)

| #   | Feature                             | What it does                                                                                                                                                                                                                                   | Source  | Phase |
| --- | ----------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------- | ----- |
| P1  | Phone login + profile               | Phone OTP for any number (new numbers sign up), DPDP consent                                                                                                                                                                                   | NEW     | 1     |
| P1a | **Onboarding (any business)** | 9 short steps: you · what you make (animated industry tiles) · maker or trader · place + capacity · GST (live GSTIN check) · raw materials · products + recipes · workers. Industry templates prefill everything; answers shape the app | NEW     | 2     |
| I1  | **Goods flow (inventory)**    | One thread: supplier → raw material → making → ready → client. Stations are the navigation; each shows its number and a one-line hint                                                                                                      | NEW     | 2     |
| I2  | Stock in / made / sold / count      | Stock in from a supplier (GST purchase + money to pay), make by recipe (with the worker for piece wages), sell to a client or walk-in (right GST document + khata), count corrections — every change is a movement                            | NEW     | 2     |
| I3  | Suppliers & clients                 | Add and call/WhatsApp suppliers and clients; to-pay and to-receive at each end of the thread                                                                                                                                                   | NEW     | 2     |
| I4  | Movement history                    | Per material/product: in, used, made, sold, counted — with dates                                                                                                                                                                              | NEW     | 2     |
| L1  | **Labour: roll call**         | Today's attendance by tapping faces (present → half → absent); earnings by day rate                                                                                                                                                          | NEW     | 2     |
| L2  | **Labour: wages & advances**  | Piece work (auto from production), wage due per worker, pay-by date per Code on Wages, advances (peshgi) recovered at most 50% per pay period, overdue stamps                                                                                  | NEW     | 2     |
| L3  | Wage slip                           | Hindi slip on WhatsApp after paying: earned, advance adjusted, paid, due                                                                                                                                                                       | NEW     | 2     |
| P2  | **Aaj (Today) pulse**         | Home: greeting read aloud, what needs attention, 4 money/stock numbers                                                                                                                                                                         | WEB     | 1     |
| P3  | **Stock (raw + finished)**    | Materials and products with stock value in ₹                                                                                                                                                                                                  | PDF/WEB | 1     |
| P4  | **Run-out prediction**        | Days left per material from 28-day usage + supplier lead time → OK / Low / Critical                                                                                                                                                           | WEB     | 1     |
| P5  | **One-tap reorder**           | Pre-written Hindi/Hinglish WhatsApp message to the supplier (`wa.me` link, no API needed)                                                                                                                                                    | PDF/WEB | 1     |
| P6  | **Voice entry**               | "aaj 6 saree bani, 4 Jaipur bheji" → preview → confirm → production, recipe deduction, sale, invoice                                                                                                                                        | PDF/WEB | 1     |
| P7  | **Khata (ledger)**            | Who owes me / whom I owe, overdue flags, settle                                                                                                                                                                                                | PDF/WEB | 1     |
| P8  | Alerts inbox                        | Order, low stock, payment, GST alerts in Hindi/English                                                                                                                                                                                         | WEB     | 1     |
| P9  | Spoken feedback (TTS)               | Every result is read back in Hindi                                                                                                                                                                                                             | WEB     | 1     |
| P10 | **Snap a bill**               | Photo of supplier bill → items, stock in, GST purchase entry, ITC recorded                                                                                                                                                                    | PDF/WEB | ✅ 3  |
| P11 | GSTIN check                         | Official mod-36 checksum + state code; flags ITC at risk                                                                                                                                                                                       | WEB     | ✅ 2  |
| P12 | **GST invoices**              | Tax invoice / proforma with HSN, CGST/SGST/IGST split; PDF + WhatsApp share                                                                                                                                                                    | PDF/WEB | ✅ 3  |
| P13 | **GST summary**               | Monthly/quarterly output tax vs ITC, issues list, CSV + GSTR-1-style JSON for the CA                                                                                                                                                           | PDF/WEB | ✅ 3  |
| G1  | Limit watch                         | Composition: turnover vs ₹1.5 crore limit. Unregistered: vs the ₹40 lakh (₹20 lakh special-category) registration threshold, plus a warning on inter-state sales                                                                            | NEW     | ✅ 3  |
| G2  | GST issues to fix                   | Bad supplier GSTIN (ITC at risk), bad buyer GSTIN, B2B invoice without a 4-digit HSN; filing-date hints per period                                                                                                                             | NEW     | ✅ 3  |
| P14 | Composition-scheme mode             | Bill of Supply instead of tax invoice; blocks inter-state sale with an explanation                                                                                                                                                             | NEW     | ✅ 1  |
| P15 | **Orders inbox**              | Buyer requests with a live "can I deliver?" check; accept / decline                                                                                                                                                                            | PDF/WEB | 4     |
| P16 | Translated chat                     | Buyer writes English, producer reads Hindi, and back                                                                                                                                                                                           | PDF/WEB | 4     |
| P17 | Order stages                        | Confirmed → in production → dispatched (tax invoice auto) → delivered                                                                                                                                                                       | PDF/WEB | 4     |
| P18 | **Catalog builder**           | Product photo → cleaned image + honest English buyer story → published                                                                                                                                                                       | PDF/WEB | 4     |
| P19 | Proof of dispatch                   | Photo + transporter LR number shared with buyer; feeds on-time rate                                                                                                                                                                            | NEW     | 4     |
| P20 | Price-floor guard                   | Cost from recipe × latest material rate (+ labour) → warns when a quote is below cost                                                                                                                                                        | NEW     | 4     |
| P21 | UPI payment links                   | Khata reminders carry a `upi://pay` link with amount + invoice no.                                                                                                                                                                           | NEW     | ✅ 1  |
| P22 | MSME 45-day clock                   | For Udyam-registered micro/small producers: shows the Sec. 43B(h) due date on buyer dues                                                                                                                                                       | NEW     | ✅ 1  |
| P23 | Karigar wages by voice              | "Salim ko 2000 diye" → wage payment (labour itself is L1–L3, Phase 2); attendance feeds capacity                                                                                                                                             | NEW     | 6     |
| P24 | Capacity calendar                   | Holidays, weddings, power cuts, absent workers reduce capacity → honest quotes                                                                                                                                                                | NEW     | 5     |
| P25 | Supplier price watch                | Rates read from bills → alert when a supplier raises prices; compare suppliers                                                                                                                                                                | NEW     | 6     |
| P26 | Family / munim mode                 | Owner + helper roles with PIN on a shared phone                                                                                                                                                                                                | NEW     | 6     |
| P27 | Offline-first sync                  | Entries saved on the phone, synced later (append-only, idempotent)                                                                                                                                                                             | NEW     | 7     |
| P28 | WhatsApp bot                        | Same voice/photo flows inside WhatsApp                                                                                                                                                                                                         | PDF     | 7     |
| P29 | More languages                      | Tamil, Telugu, Marathi, Gujarati, Bengali…                                                                                                                                                                                                    | PDF     | 7     |

### 2.2 Buyer Marketplace (web first; buyer mode in app later)

| #  | Feature                       | What it does                                                                            | Source  | Phase |
| -- | ----------------------------- | --------------------------------------------------------------------------------------- | ------- | ----- |
| B1 | Browse & discover             | By craft, cluster, category, price; producer story pages                                | PDF/WEB | 5     |
| B2 | **"Can Deliver" badge** | Ready stock + weekly capacity, live                                                     | PDF/WEB | 5     |
| B3 | **Instant quote**       | Qty + date → "180 by 15 Dec, all 200 by 20 Dec", production curve, material shortfalls | PDF/WEB | 5     |
| B4 | Cluster option                | If one maker can't meet the date, split across makers of the same product               | WEB     | 5     |
| B5 | Proforma invoice              | GST proforma generated with the request                                                 | PDF/WEB | 5     |
| B6 | Order tracking                | Stages + dispatch proof                                                                 | PDF/WEB | 5     |
| B7 | Trust profile                 | Verified GSTIN, Udyam, GI/Handloom Mark, orders done, on-time rate                      | PDF/NEW | 5     |
| B8 | Advance payment               | Optional % advance via UPI before production starts                                     | NEW     | 8     |

### 2.3 Cluster Dashboard (cooperative / FPO / CA)

| #  | Feature          | What it does                                                             | Source  | Phase |
| -- | ---------------- | ------------------------------------------------------------------------ | ------- | ----- |
| C1 | Cluster overview | Production, stock health, orders, GST status for every maker             | PDF/WEB | 6     |
| C2 | Bulk order split | 1,000 pieces split by each maker's capacity by the date                  | PDF/WEB | 6     |
| C3 | Group buying     | Combined raw-material needs → one bulk order to suppliers               | PDF/WEB | 6     |
| C4 | Compliance view  | GSTIN errors, ITC at risk, pending invoices per maker                    | PDF/WEB | 6     |
| C5 | Impact report    | Agent commission kept, income per maker, orders won, on-time rate        | PDF/WEB | 6     |
| C6 | Scheme matcher   | Which government schemes each maker may qualify for, with official links | NEW     | 8     |

### 2.4 Platform (shared)

| #  | Feature                   | What it does                                                                                                            | Source  | Phase          |
| -- | ------------------------- | ----------------------------------------------------------------------------------------------------------------------- | ------- | -------------- |
| X1 | Industry profiles as data | Materials, units, capacity unit, HSN/GST defaults per industry — a DB table, not code                                  | PDF/NEW | 1              |
| X2 | AI with offline fallback  | Every AI call has a rule-based fallback so the app never dead-ends                                                      | WEB     | 1              |
| X3 | Audit trail               | Every stock change is a movement with a source (app / voice / bill / whatsapp)                                          | WEB     | 1              |
| X4 | Consent & privacy         | DPDP-ready consent notice, data export, account deletion                                                                | NEW     | 1 (basic) → 7 |
| X5 | Push notifications        | Voice alerts for new orders and low stock                                                                               | PDF     | 7              |
| X6 | E-way bill helper         | Inter-state dispatch ≥ ₹50,000 (or any value for registration-exempt handicraft sellers) → prefilled e-way bill data | NEW     | 8              |
| X7 | GSTR-2B reconciliation    | Import GSTR-2B; show which purchase bills will (not) give ITC                                                           | NEW     | 8              |
| X8 | ONDC / invoice finance    | List catalog on ONDC; TReDS / invoice discounting for buyer dues                                                        | NEW     | 9              |

---

## 3. Feasibility research

Each feature was checked for: **can we build it now**, **what it depends on**, **what can go wrong**, and **the MVP way**.
Rating: 🟢 build now · 🟡 build with a fallback / external dependency · 🔴 needs partners, money or legal work first.

### 3.1 Core features (from the proposal)

| Feature                         | Rating  | Finding                                                                                                                                                                                                                                                                                      | Our approach                                                                                                                                                                                                                                        |
| ------------------------------- | ------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Voice entry (Hindi)             | 🟢      | On-device speech recognition (`speech_to_text`, Android `hi-IN`) works on most phones but quality varies, and needs Google speech services. Cloud STT for Indian languages exists (Sarvam, Bhashini).                                                                                    | Phase 1: on-device STT + typed fallback + sample phrases. Parse with LLM, else rule-based parser (ported from `thread/`). **Always preview → confirm** before writing. Phase 6: server STT (Sarvam ≈ ₹30/hour of audio) for noisy audio. |
| Spoken feedback                 | 🟢      | `flutter_tts` uses the phone's TTS; Hindi voice present on most Android phones.                                                                                                                                                                                                            | Phase 1 on-device; cloud TTS (Bulbul) later only if voices are missing.                                                                                                                                                                             |
| Snap a bill (AI vision)         | 🟡      | Vision LLMs read printed and semi-handwritten Indian bills well, but can misread numbers.                                                                                                                                                                                                    | Phase 2: structured extraction + arithmetic self-check (items = taxable, taxable + tax = total) + GSTIN checksum + **human confirm**. Sample bills keep the demo working offline.                                                             |
| GSTIN check                     | 🟢 / 🟡 | Checksum and state code can be verified offline (done in `thread/`). Checking that a GSTIN is *active* needs a GST Suvidha Provider (GSP) API (paid).                                                                                                                                    | Phase 2 checksum; Phase 7 live status via a GSP.                                                                                                                                                                                                    |
| GST invoices                    | 🟢      | Rule-46 fields, HSN (4 digits for turnover ≤ ₹5 crore on B2B), intra-state CGST+SGST vs inter-state IGST, ≤16-char unique number per financial year. E-invoicing (IRN) only applies above ₹5 crore turnover — our users are below it.                                                   | Phase 2: invoice + PDF (`pdf` package) + share. Numbering service enforces FY series.                                                                                                                                                             |
| GST summary / export            | 🟢      | Small taxpayers (≤ ₹5 crore) can file quarterly under QRMP. Our JSON is "GSTR-1-style" — the CA reviews it; we **never file**.                                                                                                                                                      | Phase 2: monthly + quarterly view, CSV + JSON, clear "review before filing" label.                                                                                                                                                                  |
| Composition producers           | 🟢      | Composition taxpayers (goods turnover ≤ ₹1.5 crore, ₹75 lakh in special-category states) **cannot make inter-state supplies** and must issue a **Bill of Supply**, not a tax invoice. Many small producers are on this scheme.                                                | `gstScheme` on the producer. Invoice factory picks Bill of Supply; inter-state sale shows a clear block + explanation.                                                                                                                            |
| Unregistered handicraft sellers | 🟡      | Handicraft goods have a special registration exemption for inter-state supply up to ₹20 lakh turnover (₹10 lakh special-category states) **but need a PAN and an e-way bill for every inter-state movement**. Whether a product counts as "handicraft" depends on the notified list. | Producer flag `UNREGISTERED`; e-way bill prompt on every inter-state dispatch; "check with your CA" note. Exact list to be verified with a CA before launch.                                                                                      |
| Smart reorder                   | 🟢      | 28-day usage + lead time + safety days (already proven in `thread/`). WhatsApp click-to-chat (`wa.me`) needs **no** API and no business verification.                                                                                                                              | Phase 1 with `wa.me`. Phase 6 API messages for automated reorders.                                                                                                                                                                                |
| Catalog builder                 | 🟡      | LLM writes honest copy from photo + note. Background removal: on-device segmentation is Android-only and patchy; server-side removal (e.g. `rembg`) is reliable.                                                                                                                           | Phase 3: auto-crop + brightness/contrast on device; server background removal as an optional step; AI story with "no invented claims" prompt.                                                                                                       |
| Translated chat                 | 🟢      | LLM translation Hindi↔English is good for business messages.                                                                                                                                                                                                                                | Phase 3, cached per message; original always kept.                                                                                                                                                                                                  |
| "Can Deliver" quote             | 🟢      | Pure simulation over stock, open orders, machine capacity and material lead times (ported, unit-tested). Quality depends on honest capacity data.                                                                                                                                            | Phase 4 + capacity calendar (P24) so holidays and absences are counted.                                                                                                                                                                             |
| Cluster split / group buying    | 🟢      | Same engine run per maker; proportional split by free capacity.                                                                                                                                                                                                                              | Phase 5.                                                                                                                                                                                                                                            |
| WhatsApp bot                    | 🔴→🟡  | Needs WhatsApp Business Platform (Cloud API), business verification, approved templates. Since July 2025 Meta charges **per message**; India utility ≈ ₹0.115/message, and from 1 Oct 2026 utility templates are charged even inside the 24-hour window.                             | Phase 6. Keep `wa.me` links until then. Budget messages per producer per month.                                                                                                                                                                   |
| Multi-language                  | 🟢      | Strings are behind an `AppStrings` interface; adding a language = one class. STT/TTS support for Tamil, Telugu, Marathi, Gujarati, Bengali exists on Android and in Sarvam/Bhashini.                                                                                                       | Phase 6.                                                                                                                                                                                                                                            |

### 3.2 Regulatory checks that change the design

| Topic                                                      | Finding                                                                                                                                              | Design consequence                                                                                                                                                                                                     |
| ---------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **DPDP Act 2023 + DPDP Rules 2025**                  | Rules notified Nov 2025, phased: consent-manager rules ≈ Nov 2026, core duties (notice, consent, security, breach reporting) ≈ May 2027.           | Build it in from day one: consent notice in Hindi at signup, purpose-limited data, export + delete account, breach-response runbook, data stays in India (Postgres region). See [`docs/RULES.md`](RULES.md) §C. |
| **MSME 45-day payment (Income-tax Act Sec. 43B(h))** | Buyers who pay a Udyam-registered *micro or small* supplier late (15 days without agreement, max 45 with one) can't deduct that expense that year. | Feature P22: Udyam number on the profile, 45-day clock on buyer dues, polite reminder that cites the rule. Strong lever for getting paid.                                                                              |
| **E-way bill**                                       | Needed for goods movement above ₹50,000 consignment value; handicraft sellers exempt from registration need it for any inter-state movement.        | Feature X6: prompt at dispatch, prefill data, export JSON for the portal.                                                                                                                                              |
| **GST invoice rules**                                | Unique consecutive series per financial year, ≤ 16 characters; HSN digits by turnover; Bill of Supply for composition.                              | Invoice numbering service + validators in the GST module.                                                                                                                                                              |
| **AI transparency**                                  | Bills, stories and translations can be wrong.                                                                                                        | Every AI result is a *draft* the user confirms; we store the original input (photo / transcript) next to the record.                                                                                                 |
| **Payments**                                         | Showing a UPI intent link (`upi://pay?...`) needs no payment-aggregator licence; *collecting* money on someone's behalf does.                    | Phase 3: UPI links only. Advance payments (B8) only through a licensed payment gateway.                                                                                                                                |

### 3.3 New features found during research (all solution-led)

Each new feature answers a real pain we found, not a "nice to have":

1. **Composition / unregistered mode (P14)** — *Problem:* a wrong "tax invoice" from a composition dealer is a legal error. *Solution:* the invoice factory picks the right document type.
2. **MSME 45-day clock (P22)** — *Problem:* producers wait months for payment. *Solution:* use the buyer's own tax incentive in the reminder.
3. **UPI links in reminders (P21)** — *Problem:* a reminder without an easy way to pay gets ignored. *Solution:* one-tap UPI with amount and invoice number filled in.
4. **Price-floor guard (P20)** — *Problem:* small producers often quote below cost. *Solution:* recipe cost × latest bill rates shows the margin before accepting.
5. **Capacity calendar (P24)** — *Problem:* "Can Deliver" is only honest if capacity is honest. *Solution:* mark festivals, weddings, power cuts, absent karigars.
6. **Proof of dispatch (P19)** — *Problem:* buyers distrust small producers. *Solution:* photo + LR number, and a verifiable on-time rate.
7. **Karigar wages (P23)** — *Problem:* weekly wages are the biggest cash outflow and live in a notebook. *Solution:* piece-rate wages by voice, tied to production.
8. **Supplier price watch (P25)** — *Problem:* silent price rises eat margins. *Solution:* compare rates across bills automatically.
9. **Family / munim mode (P26)** — *Problem:* one phone, many hands. *Solution:* roles with a PIN; helpers can record, only the owner can delete or settle.
10. **Offline-first (P27)** — *Problem:* patchy network in clusters. *Solution:* local queue with idempotency keys; stock movements are append-only so they merge safely.
11. **E-way bill helper (X6) and GSTR-2B reconciliation (X7)** — *Problem:* the two most common compliance misses for small manufacturers. *Solution:* prompts at the moment of dispatch and a monthly ITC check.
12. **Scheme matcher (C6)** — *Problem:* producers miss government support they qualify for. *Solution:* rule-based eligibility hints with official links (never promises).

### 3.4 Labour management research (Phase 2)

**How small producers actually pay people.** In handloom clusters, master weavers hire weavers and pay **by the piece**,
often against **advances** (*peshgi*) and on credit. Other trades pay **by the day** (helpers, potters) or a **monthly
salary** (mechanics, operators). Records live in a notebook, so nobody is sure who is owed what, and advances are
forgotten or argued about. Sources: [The Wire on Sualkuchi weavers](https://thewire.in/economy/owner-cant-pay-us-if-he-isnt-doing-well-how-migrant-weavers-suffer-in-sualkuchi),
[YourStory on weaving livelihoods (2026)](https://yourstory.com/2026/08/india-save-weaving-livelihood),
[Banaras weavers oral history](<https://indianlabourarchives.org/bitstream/20.500.14121/1073/1/Pauperisation%20of%20Handloom%20Weavers%20of%20Banaras%3a%20An%20Oral%20History%20Documentation.pdf>).

**What the law says.** The **Code on Wages, 2019** came into force on **21 Nov 2025**
([Taxmann](https://www.taxmann.com/post/blog/govt-enforces-key-wage-bonus-minimum-wage-provisions-under-wages-code),
[PIB](https://static.pib.gov.in/WriteReadData/specificdocs/documents/2025/nov/doc20251123703501.pdf)):

- Wages must be paid on a fixed timetable for the pay period (s.17). As implemented: daily → end of the shift;
  weekly → the last working day of the week; monthly → before the 7th of the next month. *Verify against the Gazette
  text and the Wages (Central) Rules, 2026 before launch.*
- **Total deductions (including advance recovery) are capped at 50% of wages in a pay period**; any excess is
  recovered in later periods ([Taxmann](https://www.taxmann.com/post/blog/deductions-from-wages-code-on-wages-50-percent-limit)).
- State minimum wages also apply, including piece rates for handloom
  ([WageIndicator](https://wageindicator.org/en-in/work-in-india/minimum-wage/21802-telangana/36908-handloom-weaving-establishments-piece-rates)).
  A minimum-wage check is planned (L4, Phase 8).

**Architecture chosen: an earnings ledger plus a payments ledger.** Balances are derived; nothing is stored as a
mutable "due".

```
WorkEntry (earning)   ATTENDANCE: days × day rate      PIECE: pieces × piece rate (auto when production names a worker)
WorkerPayment (money) WAGE: cash paid against wages     ADVANCE: peshgi given     RECOVERY: wages adjusted against advance

wage due        = Σ earnings − Σ WAGE − Σ RECOVERY
advance pending = Σ ADVANCE − Σ RECOVERY
on "Pay":  recovery = min(advance pending, 50% × this period's earnings − already recovered this period, wage due)
           cash     = wage due − recovery
overdue  = wage due − this period's earnings  (money from earlier periods whose pay-by date has passed)
```

Why this shape: it is an append-only audit trail, so arguments can be settled from history. The 50% cap and
pay-by dates are pure functions (`backend/src/modules/labour/wages.ts`, unit-tested). Monthly salaries accrue per day
present (rate ÷ 26), so absences are handled with the same mechanism.

---

## 4. Phase plan

Each phase ends with something **that works end to end** and can be demoed. Rule from the proposal: *if a feature isn't
ready, it isn't shown* — no dead buttons.

| Phase          | Name                           | Features                                                                                                                   | Done when                                                                                                                                                                  |
| -------------- | ------------------------------ | -------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **0** ✅ | Foundation                     | Repo layout, rules, design system, backend skeleton (Express, Prisma, Postgres in Docker), auth, seed data, CI-ready tests | `docker compose up` gives a working API; Flutter app boots with the design system                                                                                        |
| **1** ✅ | Producer core                  | P1–P9, X1–X3, X4 (consent notice)                                                                                        | Rohit logs in, hears his day, sees run-out dates, reorders zari on WhatsApp, records "aaj 6 saree bani, 4 Jaipur bheji" by voice, sees the invoice number and khata change |
| **2** ✅ | Onboarding, goods flow, labour | P1a, I1–I4, L1–L3, animated illustrations, visual home                                                                   | A new potter signs up and is set up in 9 taps; Rohit sees stock move supplier → client; pays Salim with his advance adjusted lawfully                                     |
| **3** ✅ | GST engine                     | P10, P12, P13                                                                                                              | Snap the zari bill → stock + ITC; typo GSTIN flagged; invoice PDF shared; month summary exported                                                                          |
| **4** ✅ | Orders & catalog               | P15–P20                                                                                                                   | Buyer request arrives in Hindi, accepted with delivery check; dispatch creates invoice; new product published with story                                                   |
| **5** ✅ | Buyer side                     | B1–B7, P24                                                                                                                | Boutique asks 200 by a date and gets an honest split answer + proforma                                                                                                     |
| **6** ✅ | Cluster                        | C1–C5, P23, P25, P26                                                                                                      | 1,000-piece order split across 8 weavers; group buying; impact numbers                                                                                                     |
| **7** 🟡 | Reach                          | P27–P29, X4 (full), X5                                                                                                    | Works offline; WhatsApp bot; 3+ languages; push voice alerts                                                                                                               |
| **8** ✅ | Money & compliance             | B8, C6, X6, X7, live GSTIN status                                                                                          | Advance payments, e-way bill, ITC reconciliation, scheme hints                                                                                                             |
| **9** ✅ | Scale                          | X8, multi-cluster, CA portal                                                                                               | ONDC listing, invoice finance partner, CA multi-client view                                                                                                                |
| **10**         | Go-live basics                 | R1 real OTP, R2 bundled fonts, R3 release build, R4 CI, R5 backups, R6 low-end phone check                                 | A new number gets a real SMS code on a signed release build; last night's backup restores                                                                                  |
| **11**         | Finish open features           | S1 returns + credit notes, P19a part shipments, L4 minimum wage, E2 recurring costs, C7 background removal                 | Kaveri returns 5 sarees → credit note, stock and GST right; 120 sent now, 80 next week                                                                                     |
| **12**         | Reach                          | Q1 ask your business, X5b push (FCM), P29 third language, X7b live GSTIN (GSP), B8b payment gateway                        | "kisne paisa nahi diya?" answered aloud offline; a closed phone rings for a new order                                                                                      |

Plan for Phases 10–12, with the 5-step intake for each item: [`docs/NEXT_PLAN.md`](NEXT_PLAN.md).
Phase 13, background agents (AG1): [`docs/AGENTS.md`](AGENTS.md).

### Phase 1 task breakdown (current)

Backend

- [X] Project structure, config validation, logging, error model, DI container
- [X] Prisma schema on PostgreSQL (ported + extended: users, sessions, industries, GST scheme, idempotency)
- [X] Seed: Chanderi + Moradabad clusters, 13 makers, 6 months history (ported story)
- [X] Auth: phone OTP (dev OTP in development) + JWT access/refresh
- [X] Producer home summary, stock health, reorder message, voice preview/apply, khata, alerts, invoices (read)
- [X] Planning engine as pure functions with unit tests (reorder, quote, cluster split)
- [X] Docker Compose (Postgres + API); API image builds
- [X] GST sale-document rules (composition → bill of supply, inter-state blocked), FY invoice series, MSME 45-day clock, UPI reminder links
- [X] Low-stock watcher (event bus) raises Hindi + English alerts after consumption
- [X] Self-onboarding for new producers — done in Phase 2
- [ ] Real OTP delivery (SMS / WhatsApp authentication template) — today the code is logged — *Phase 1b*

Flutter

- [X] Feature-first clean architecture, Riverpod, go_router, Dio
- [X] "Bahi" design system (ledger cards, stamps, spool gauges, charkha mic, woven nav)
- [X] Hindi/English strings behind an interface
- [X] Login (phone + OTP), DPDP consent, Aaj home, Stock + reorder, Voice entry, Khata, Profile/settings
- [ ] Bundle fonts as assets (now fetched from Google Fonts on first run) — *Phase 1b*
- [ ] Test on a 2 GB Android phone with Hindi speech recognition — *Phase 1b*

Verified (24 Nov 2026): backend `tsc` clean + 26 unit tests; Flutter `analyze` clean + 15 tests; end-to-end API smoke
test; web build driven in headless Chrome through login → consent → home → stock → reorder → voice save → khata →
profile → English. Screens: [`docs/screens/`](screens/).

### Phase 2 task breakdown (done)

Backend

- [X] Schema: industry templates as data, producer without a cluster, maker/trader, own suppliers & clients, `Worker` / `WorkEntry` / `WorkerPayment` (non-destructive migration: optional column → backfill → required)
- [X] Sign-up for new numbers; `POST /onboarding` creates the whole business in one transaction and returns a fresh session
- [X] `InventoryService`: stock in (GST purchase + to-pay), produce (recipe + piece wages), sell (right GST document + to-receive), count adjustments, flow summary — voice handlers now use the same code
- [X] `LabourService` + pure `wages.ts`: roll call, piece work, pay with lawful advance recovery, advances, history, wage slip
- [X] Home summary adds goods-flow and team numbers
- [X] 34 unit tests (8 new for wage rules); end-to-end smoke test of sign-up → onboarding → flow → labour

Flutter

- [X] Text alignment fix: ledger rules drawn under each row (not a fixed grid); Devanagari line height 1.3–1.4 so matras aren't clipped
- [X] Animated, code-drawn illustrations: loom, diya, potter's wheel, lattu, pickle jar, gears, workbench; goods thread with flowing beads; tarazu (balance scale); woven progress bar. All honour reduced-motion
- [X] Onboarding (9 steps, searchable state picker, live GSTIN check, recipes shown in plain words, wage type preset per trade)
- [X] Goods screen (thread as navigation + hints) with stock-in / made / sold / count / history / add sheets
- [X] Labour screen: purse, tap-to-mark roll call, worker cards, pay sheet with the 50% rule shown, advance, piece work, history, wage slip
- [X] Visual home: industry hero, alert chips, tarazu, goods thread, team card; industry-specific voice examples
- [X] Phrase catalogs per feature (`T('हिंदी', 'English')`) instead of one huge interface
- [X] 30 Flutter tests; analyzer clean; web build driven in headless Chrome through the full onboarding and Rohit's goods + labour flows

### Phase 3 task breakdown (done)

Backend (`phase-3/gst-engine` in `sutra_backend`)

- [X] `BillScan` record; `BillReader` strategy chain: Claude vision with structured output → demo sample bills offline
- [X] Bill checks as pure functions: GSTIN checksum, arithmetic, unmatched lines, ITC and ITC-at-risk
- [X] Confirm writes stock in, a multi-line GST purchase, cost update, reorder completion, money to pay and a GST alert, in one transaction; photo kept via `FileStore`
- [X] Invoice PDF (Rule 46 layout, amount in words in lakh/crore, declarations for composition / unregistered / proforma)
- [X] GST summary per month or FY quarter, by scheme (regular, composition CMP-08, unregistered threshold), issues, filing hints
- [X] CSV and GSTR-1-style JSON exports; home shows this month's GST due
- [X] 11 new unit tests (45 total); API smoke test of every endpoint

Flutter (`phase-3/gst-engine` in `sutra`)

- [X] Snap a bill: camera / gallery / sample bills, stitching-thread scan animation, checked draft with editable material per line, saved slip
- [X] GST screen: period picker, woven tax bars / limit meters per scheme, issues, filing hint, CSV + GSTR-1 share for the CA, recent invoices
- [X] Invoice screen + PDF share/print; home tiles (speak | snap a bill) and GST card; "stock in from a bill" on the goods screen
- [X] 36 tests; analyzer clean; web build driven in Chrome: home → sample bill → draft → save → GST → invoice

### Phase 4 task breakdown (done)

Backend (`phase-4/orders-catalog` in `sutra_backend`)

- [X] Order state machine (`engine/order-flow`): allowed moves in one table; wrong-stage actions get a 409
- [X] Live "can I deliver?" on every open order: stock, looms, the producer's *other* open orders and material lead times;
  accepting promises exactly what the simulation says ("65 by 15 Dec, all 200 by 18 Feb")
- [X] Price floor (`engine/pricing`): recipe × latest material rate + average piece wage → margin; thin below 10%
- [X] Dispatch: only when the goods exist (stock ≥ quantity), then stock out + tax invoice / bill of supply + money to
  collect + transporter, LR number and proof photo, in one transaction; delivered updates the on-time rate
- [X] Translated chat behind a `Translator` strategy (Claude, or "not translated" offline); the original is always kept
- [X] Catalog: `ImageCleaner` (sharp: straighten, square crop on the subject, even light, no colour changes),
  `StoryWriter` (Claude from photo + note, or a plain template that keeps the product name), listings guarded by the
  price floor (`BELOW_COST` unless the maker says yes), public `/media/catalog` photos
- [X] Seed: Kaveri Boutique asks for 200 sarees in 3 weeks at 8% below list (a thin, partly-in-time order)
- [X] 10 new unit tests (55 total); API smoke test of every endpoint, including the guards

Flutter (`phase-4/orders-catalog` in `sutra`)

- [X] Orders inbox (new / active / done with counts), order cards with the buyer's last line
- [X] Order screen: header + `StageThread`, `ProductionCurve` with the honest promise, materials to order by date,
  `CostBar` price check, dispatch sheet (transporter, LR, photo), deliver, invoices, letter-style chat with
  "translated from English" and show-original
- [X] Catalog grid (live / hidden, margin stamp, "add a photo") and a 4-step listing editor: photo → your words →
  what buyers read → price with a live cost bar; "publish anyway?" when below cost
- [X] Entry points: home orders card, alert chips open the order, profile links; 43 tests; web walkthrough in Chrome

### Phase 5 task breakdown (done)

Backend (`phase-5/buyer-side` in `sutra_backend`)

- [X] Buyer accounts: `onboarding/buyer` (GSTIN checked against the state), `buyerId` in the session and token
- [X] Capacity calendar (P24): `CapacityEvent`; the quote engine works off a day-by-day machine budget, so days off slow
  both other orders and the new one; adding days off alerts on accepted orders that become late
- [X] `QuoteService`: one "can I deliver?" for the maker's order screen, the buyer's quote and the badge
- [X] Market: browse + facets + Can Deliver badge (B1, B2), trust profile (B7), instant quote with GST for the buyer's
  state (B3), cluster split across at most 4 registered makers (B4), request with a proforma per maker and a Hindi
  note + alert for each (B5), tracking with letters, dispatch photo and PDFs scoped to the buyer (B6)
- [X] The demo seed refuses to erase real accounts; 63 tests

Flutter (`phase-5/buyer-side` in `sutra`)

- [X] "Make or buy?" first question; four-field buyer signup; buyer shell (Bazaar, My orders, Account)
- [X] Bazaar, product page with the instant quote + cluster split, trust profile with wax seals, order tracking
- [X] Makers: loom-grid capacity calendar, days off counted on the order screen, shared-request parts
- [X] Mic fixed (Android permission + speech-service query, no stuck "listening"); login kept across restarts
- [X] 50 tests; web walkthrough of buyer, maker and new-number flows

### Phase 6 task breakdown (done)

- [X] Cluster admin login (cooperative / FPO secretary, `+91 96000 00001` in the demo) scoped to one cluster
- [X] C1 overview · C2 bulk split by real capacity, sent as one request per maker (`BULK-` code) · C3 buy together
  (4 weeks of needs added up, WhatsApp ask to the supplier) · C4 GST health · C5 impact (agent's cut kept, income)
- [X] P23 wages by voice ("Salim ko 2000 diye", lawful 50% advance recovery) · P25 supplier price watch (alert on a
  5%+ rise, rates screen) · P26 munim mode (owner PIN; helper sees goods and voice only)

### Phase 7 task breakdown (mostly done)

- [X] P27 offline entries: stock in / made / counted / piece work / khata settle wait on the phone and go out with
  the same idempotency key (never saved twice)
- [X] P28 WhatsApp bot: webhook (Meta signature checked), same voice flow with "haan" to save; needs a WhatsApp
  Business number + token to send replies (logged until then)
- [X] X4 full: data export, account deletion (tax records kept 6 years as GST law requires)
- [X] X5 spoken alerts while the app is open. Push when the app is closed needs a Firebase project (FCM) — planned
- [ ] P29 more languages: needs translators for every phrase (machine translation alone is not good enough for
  money words); the phrase catalogs are ready to take a third language — planned

### Phase 8 task breakdown (done)

- [X] B8 advance: maker asks 20/30/50% after accepting; the buyer pays straight to the maker's UPI ID (Sutra never
      holds money, so no payment-aggregator licence), gives the 12-digit UTR, the maker confirms; dispatch bills only
      the balance. A licensed gateway (e.g. payment links) can plug in behind the same flow later
- [X] X6 e-way bill helper: needed above ₹50,000, or at any value for handicraft from an unregistered seller going
      inter-state (CGST Rule 138); Part A/B prefilled from the tax invoice, LR and vehicle number
- [X] X7 GSTR-2B reconciliation: portal JSON vs purchase bills (punctuation and zero-padding ignored): matched,
      short-filed, not filed (credit at risk), not in books
- [X] C6 scheme matcher: Udyam, PM Vishwakarma, handloom credit, Handloom Brand, GI user, PMEGP, CGTMSE, Stand-Up
      India, GST registration; each with why and the official link; per maker in the cluster view
- [ ] Live GSTIN status: needs a GST Suvidha Provider (GSP) account; the checksum check stays until then — planned
- [X] Fixes: long ledger labels wrap; cluster bulk categories; repeated late-order alerts; helper mode could save
      money entries by voice; price-alert icon; wage-by-voice clock

### Phase 9 task breakdown (done)

- [X] X8 ONDC: per-product readiness and a Beckn catalog for a registered seller app (Sutra prepares; the seller app
      publishes to the network)
- [X] X8 invoice finance: invoices TReDS could pay early (MSME seller, business buyer), estimated cost, platform links
- [X] Multi-cluster: makers ask to join a cluster; the cluster admin approves
- [X] CA portal: makers grant read-only GST access to their CA by phone (revocable); the CA sees all clients and
      downloads files (demo CA `+91 95000 00001`)

All planned phases are built. Open items: more languages (P29), push when the app is closed (FCM), live GSTIN status
(GSP), part shipments (P19a), a licensed payment gateway behind the advance flow.
Known Phase 4 limits: one dispatch per order (no part shipments yet); background removal is not done (photos are only
straightened, cropped and lit).

---

## 5. Architecture

```
┌──────────────────────┐        HTTPS / JSON        ┌───────────────────────────────────────┐
│  Flutter app (sutra) │ ─────────────────────────▶ │  Express API (backend)                │
│  presentation        │                            │  routes → controllers → services      │
│   └ Riverpod ctrls   │                            │            │            │             │
│  domain              │                            │   repositories    domain engine       │
│   └ entities, repos  │                            │   (Prisma)        (pure functions)    │
│  data                │                            │            │                          │
│   └ DTOs, Dio APIs   │                            │   AI provider (Claude → rules)        │
└──────────────────────┘                            │   Event bus → alerts / messages       │
                                                    └──────────────┬────────────────────────┘
                                                                   │
                                                            PostgreSQL 17
```

**Backend design patterns** (details in `backend/README.md`):
Repository (data access behind interfaces) · Strategy (AI providers, message channels) · Chain/fallback
(Claude → rule-based) · Command + Registry (each voice action kind has its own handler — add a kind without
touching the others) · Factory (invoice / bill-of-supply numbering) · Observer (domain events → alerts) ·
Composition root (one `container.ts` wires everything; no hidden singletons).

**Flutter**: feature-first folders, each with `data / domain / presentation`. UI depends on domain interfaces,
never on Dio. Riverpod providers are the composition root.

---

## 6. Adding requirements at runtime

New requirements are expected. Every new requirement goes through the same 5 steps, and gets a row in the log below.

1. **Problem** — whose pain, in one sentence, with an example.
2. **Feasibility** — 🟢/🟡/🔴 with the dependency and the risk (APIs, law, cost, device limits).
3. **Solution** — the smallest version that solves the problem end to end, and its fallback.
4. **Placement** — feature ID, phase, and which modules change (prefer adding a module or a handler over editing many).
5. **Done when** — one demoable sentence.

| Date       | ID                    | Requirement                                                                                                                      | Feasibility | Phase | Status   |
| ---------- | --------------------- | -------------------------------------------------------------------------------------------------------------------------------- | ----------- | ----- | -------- |
| 2026-11-24 | —                    | Initial plan from proposal + website + research                                                                                  | —          | 0–8  | Planned  |
| 2026-11-24 | P1a                   | Onboarding for any type of small business; app adapts to the answers                                                             | 🟢          | 2     | ✅ Done  |
| 2026-11-24 | I1–I4                | Easy end-to-end inventory: supplier → raw → making → ready → client                                                          | 🟢          | 2     | ✅ Done  |
| 2026-11-24 | L1–L3                | Labour: who is paid, whose pay is due (researched: Code on Wages s.17 timing, 50% deduction cap, piece rates + advances)         | 🟢          | 2     | ✅ Done  |
| 2026-11-24 | —                    | Fix text cut by ledger lines; more animated, unique illustrations; less text on home                                             | 🟢          | 2     | ✅ Done  |
| 2026-11-24 | L4                    | Minimum-wage check per state and trade (needs a maintained rate table)                                                           | 🟡          | 8     | Planned  |
| 2026-11-24 | P10, P12, P13, G1, G2 | Phase 3 GST engine: snap a bill, invoice PDF, GST summary by scheme, limit watch, issues, CA exports                             | 🟢          | 3     | ✅ Done  |
| 2026-11-24 | P15–P20              | Phase 4 orders & catalog: honest delivery answer, price floor, dispatch with invoice and proof, translated chat, catalog builder | 🟢          | 4     | ✅ Done  |
| 2026-11-24 | P19a                  | Part shipments (dispatch what is ready now, the rest later)                                                                      | 🟢          | 6     | Planned  |
| 2026-11-24 | B1–B7, P24           | Phase 5 buyer side and capacity calendar                                                                                         | 🟢          | 5     | ✅ Done  |
| 2026-11-24 | C1–C5, P23, P25, P26 | Phase 6 cluster dashboard, wages by voice, price watch, munim mode                                                               | 🟢          | 6     | ✅ Done  |
| 2026-11-24 | P27, P28, X4, X5      | Phase 7 offline entries, WhatsApp bot, data export/deletion, spoken alerts                                                       | 🟢          | 7     | ✅ Done  |
| 2026-11-24 | P29, X5b              | More languages; push when the app is closed (FCM)                                                                                | 🟡          | 7     | Planned  |
| 2026-11-24 | B8, C6, X6, X7 | Phase 8 advance by UPI, scheme matcher, e-way bill helper, GSTR-2B matching | 🟢 | 8 | ✅ Done |
| 2026-11-24 | X8, multi-cluster, CA | Phase 9 ONDC catalog, TReDS early payment, cluster joins, CA portal | 🟢 | 9 | ✅ Done |
| 2026-11-24 | X7b | Live GSTIN status through a GSP | 🟡 | 8 | Planned |
| 2026-11-24 | X9                    | Bug: login lost and onboarding asked again (demo reseed erased accounts; random web port); mic never started on Android          | 🟢          | 5     | ✅ Fixed |
| 2026-11-24 | K1                    | Khata CSV export: share/print the bahi (who owes me / whom I owe) with a CA or partner                                           | 🟢          | 9     | ✅ Done  |
| 2026-12-09 | U1                    | Users didn't know what the app could do or how. Simple home (today's tasks → quick entries → business tiles), "All" tab with search and a 3-step "?" guide on every screen, one-time welcome tour, "learn these 5 first" checklist. App only, no API changes | 🟢 | 9 | ✅ Done |
| 2026-12-09 | K2, K3                | Running costs (rent, power, freight…) by tap or voice ("bijli ka 1200 diya") → this month's real profit: sales − material bought − wages earned − costs, vs last month | 🟢 | 9 | ✅ Done |
| 2026-12-09 | A1                    | Morning summary: at 8 AM IST an in-app alert opens yesterday's sales, money to collect, low stock, wages due and month profit; read aloud, shareable on WhatsApp (wa.me, no API) | 🟢 | 9 | ✅ Done |
| 2026-12-09 | A2                    | Purchase plan: every low material grouped by supplier with suggested quantities; the owner edits and approves, then one WhatsApp order per supplier | 🟢 | 9 | ✅ Done |
| 2026-12-10 | P10b                  | Snap a bill works on real photos without an AI key: the phone reads the text on-device (ML Kit, offline), the server parses it with rules (GSTIN with OCR-slip repair, bill no., date, qty × rate = amount lines, CGST/SGST/IGST, total) and runs the same checks; Claude still reads first when a key is set. "Correct" sheet lets the owner fix any misread figure before saving; the server re-checks | 🟢 | 3 | ✅ Done |
| 2026-12-11 | R1–R6                 | Go-live basics: real OTP (SMS with DLT, or a WhatsApp auth template), bundled fonts, signed release build, CI, nightly backups + restore test, low-end phone check | 🟡 | 10 | Planned |
| 2026-12-11 | S1                    | Sales returns with credit / debit notes (CGST s.34): stock back, khata down, GST summary + GSTR-1 cdnr export net it | 🟢 | 11 | Planned |
| 2026-12-11 | E2                    | Recurring running costs (rent, phone): one-tap alert on the due day, never recorded automatically | 🟢 | 11 | Planned |
| 2026-12-11 | C7                    | Catalog background removal on the server (rembg sidecar), before/after choice, today's cleaner as fallback | 🟡 | 11 | Planned |
| 2026-12-11 | Q1                    | Ask your business in plain words ("aaj kitni sale hui?"): read-only answers spoken aloud; Claude tools with a rule-based fallback for about 12 questions | 🟢 | 12 | Planned |
| 2026-12-11 | V1, P10c, AL1         | Voice and bill accuracy: voice asks "which item?" instead of guessing, reads number words (dedh, dhai, do hazaar), matches names across Hindi and English letters; bill photos through the document scanner with a blur/dark check and Hindi text reading; Sutra remembers the owner's corrections (voice nicknames, each supplier's item names). See [`docs/NEXT_PLAN.md`](NEXT_PLAN.md) §V1 | 🟢 | 11 | ✅ Done |
| 2026-12-11 | B8b                   | Licensed payment gateway behind the advance flow (webhook replaces the manual UTR step); direct UPI stays the default | 🟡 | 12 | Planned |
| 2026-12-12 | AG1                   | Background agents for a medium unit (40 looms, ~45 people): a buyer's WhatsApp order runs to payment by itself. LangGraph orchestrator + Sales, Production, Inventory, Finance agents using the app's own services as tools; owner only taps Accept, confirms money and dispatches. Results appear in the existing features (orders chat, alerts, stock, invoices, khata); agent steps stream in a CLI. Brain: keyhopper (free keys) → Claude → rules. See [`docs/AGENTS.md`](AGENTS.md) | 🟢 | 13 | ✅ Done |
| 2026-12-12 | L4                    | Minimum-wage check: a day or monthly rate below the state's lowest (unskilled) minimum shows a gentle warning with the official rate link and "check with your labour office"; never blocks; piece rates and states not in the table stay silent. Rates as data in `labour/minimum-wages.ts` (MP incl. textiles schedule, UP by area), from Oct 2026 | 🟡 | 11 | ✅ Done |
| 2026-12-12 | AI2                   | Free-tier AI for voice notes and chat translation: with only `GROQ_API_KEYS` set (no Claude key), voice notes are read by Groq through keyhopper with Claude's same instructions, and buyer ↔ producer chat is translated. Order: Claude → Groq → rules (voice) / original shown (translation). `SUTRA_AI=off` turns both off; `/health` says which is on. Bill photos and catalog stories stay Claude-or-rules | 🟢 | 13 | ✅ Done |
| 2026-12-12 | AG2                   | Deal desk: a WhatsApp bulk order the 40-loom unit can't fill alone by the date is shared with cluster makers of the same category, and the agents haggle with the buyer (on-time with partners vs later on own looms, at most 3 offers, never below a 10% margin floor); the agreed price revises the proforma, the owner still taps Accept, and partners get work orders they accept in their own app. See [docs/AGENTS.md](AGENTS.md) | 🟢 | 13 | ✅ Done |
| 2026-12-12 | AG2b                  | Deal desk fixes from a run on a real phone: the margin card counts what cluster weavers are paid (cost bar and line); the e-way card never names a proforma as the tax invoice; a UPI reference (UTR) already used at the business is refused by the agents and the buyer portal; partner work orders show the buyer's design and Sutra's notes with no buyer chat, and open partner asks are withdrawn when the main order ships or is declined; Today lists an advance asked but not paid; the home AI desk lists only agent orders, live ones first, value first. `demo-prep --reset-demo-orders` clears test orders before a demo; `npm run agents:soak` checks the agents under chaos on its own API | 🟢 | 13 | ✅ Done |
| 2026-12-12 | AG1b                  | Agents that survive restarts: a buyer's WhatsApp is stored before the webhook answers (deduped on WhatsApp's message id) and replayed after a crash on the same order; each order graph runs under a renewed lease so several API instances share one database; RUNNING orders cut off mid-run carry on from their checkpoint. The sweep also catches up with an Accept/Decline or confirmed advance the graph missed, sends one advance reminder after 2 days, and deletes handled buyer messages after 90 days (in the buyer's export/delete). Proven by `npm run agents:soak` killing its own API | 🟢 | 13 | ✅ Done |
| 2026-12-12 | AG2c                  | The buyer never sees our floor or margin: the agents' plan for the owner is an internal chat note, and on Sutra's messages the buyer reads only the English line (the Hindi line beside it is the owner's). Applies to the buyer's order view, order-list preview and data export. `deal:e2e` checks it through the buyer portal; the deal desk never offers below the buyer's own price (soak invariant) | 🟢 | 13 | ✅ Done |
| 2026-12-12 | AG2d                  | Before Accept, the owner sees the deal the agents agreed: its real margin (what cluster weavers are paid counted) and the split own looms / cluster, not the own-loom figures. The agreed option is kept on the order (`dealPlan`, owner-only, never in a buyer view or export); the order detail returns `dealSplit`. Found in the dress rehearsal (19.2% shown vs 10.4% agreed); `deal:e2e` checks it before and after Accept | 🟢 | 13 | ✅ Done |
| 2026-12-12 | AG3                   | The agents are the product, but the phone hid them: home showed two order rows and the work only showed in a CLI or on Mission Control. Home now opens with "Your AI team": the five agents light up as they work, the live order's journey as a thread (read → bargain → your OK → advance → making → paid), and its last steps arriving one by one in Hindi, each marked AI or rules. Below it only Today and one row (Speak · Bill photo · All); quick entries and business tiles live in their own sections, the starter card moves to "All". Read-only `GET /agents/desk` over the journal; polls every 3 s while home is open | 🟢 | 13 | ✅ Done |
| 2026-12-12 | DX1                   | Demo phone loses the API when the PC's Wi-Fi IP changes. `npm run tunnel` (backend) puts the API behind the ngrok account's fixed HTTPS dev domain, and the app uses that address by default (`--dart-define=API_BASE_URL` still overrides). Every API and image request sends `ngrok-skip-browser-warning`. Fallback: LAN IP by dart-define | 🟢 | 13 | ✅ Done |

---

## 7. Run it

### Backend (Docker)

```bash
cd backend
cp .env.example .env
docker compose up -d --build        # Postgres + API on http://localhost:4000
docker compose exec api npm run db:seed
```

Without Docker for the API (Postgres still in Docker):

```bash
cd backend
docker compose up -d db
npm install
npm run db:push && npm run db:seed
npm run dev
```

Dev login: any seeded producer phone (e.g. Rohit `+919800000001`), OTP `123456` (development only).

### Flutter app

```bash
cd sutra
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000   # Android emulator
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:4000
```

Physical phone (any network, PC's IP doesn't matter): keep `npm run tunnel` running in `backend/` next to the API, then `flutter run` with no dart-define. The app's default address is the ngrok domain in `sutra/lib/core/config/app_config.dart`. One-time setup: `winget install Ngrok.Ngrok`, a free ngrok account, `ngrok config add-authtoken <token>`.
