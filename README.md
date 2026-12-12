# Sutra · सूत्र

**The back office of a growing factory.**

Sutra is a Hindi-first, voice-first business app for small Indian manufacturers: weavers, brass workers, potters,
toy makers, food processors, small machine shops. A buyer sends a bulk order on WhatsApp, and a team of AI agents
does the back-office work: they read the order, check machines, materials and cost, bargain with the buyer without
going below a margin floor, share work with nearby workshops, send the advance link, and prepare the GST invoice.
**The owner only decides, in Hindi, with one tap.**

Built for **Build for Bharat** (national technology hackathon), Track 4: MSME Growth and Productivity.

| Repo | What it is |
|---|---|
| **[sutra](https://github.com/Dev-Saurabhraj/sutra)** (this one) | Flutter app for the owner (Hindi + English, voice first), plus the project docs and screenshots |
| **[sutra_backend](https://github.com/Dev-Saurabhraj/sutra_backend)** | Node.js + TypeScript API, the AI agents (LangGraph), PostgreSQL, Docker, and Mission Control (the live demo board) |
| [thread](https://github.com/Dev-Saurabhraj/thread) | The first Next.js prototype; reference only |

<p align="center">
  <img src="docs/screens/11-voice-preview.png" width="200" alt="Speak a note: Sutra shows what it understood before saving">
  &nbsp;
  <img src="docs/screens/phase4/p4-03-order-top.png" width="200" alt="Can I deliver? An honest answer drawn from the looms and other orders">
  &nbsp;
  <img src="docs/screens/phase6-7/p6-03-bulk-split.png" width="200" alt="A 1,000-piece order split across the cluster's makers">
  &nbsp;
  <img src="docs/screens/phase8/p8-01-order-advance.png" width="200" alt="Advance by UPI before production starts">
</p>

---

## The problem

Meet **Rohit**, who runs Kushwaha Handloom in Chanderi: 40 looms and about 45 people. Every bulk order that arrives on
WhatsApp needs four people's work:

| Job | The question |
|---|---|
| **Sales** | Talk to the buyer, bargain |
| **Planning** | Can the looms make it by the date? |
| **Stores** | Is there enough yarn? |
| **Accounts** | Cost, margin, advance, GST invoice, e-way bill |

A small unit can't hire those four people, so the owner does it all himself, in his head, late at night. Orders get
under-priced, dates are missed, and work that nearby weavers could share is turned away.

## The solution: a back-office team of AI agents

| Agent | What it does |
|---|---|
| 🧠 **Orchestrator** | Turns everything into **one decision** for the owner, in Hindi; routes every event; closes the order |
| 💬 **Sales** | Reads the buyer's WhatsApp, opens the order and proforma, makes offers, bargains (at most 3 offers) |
| 🏭 **Production** | Plans on the real machines around other orders and days off; asks the cluster for free capacity |
| 📦 **Inventory** | Finds missing materials; one purchase order per supplier after the owner accepts |
| 💰 **Finance** | Cost, margin floor, advance UPI link, GST invoice, e-way bill, payment follow-up |

```mermaid
flowchart LR
  B([Buyer on WhatsApp]) --> S[Sales reads the order]
  S --> P[Production] & I[Inventory] & F[Finance]
  P & I & F --> O[Finance prices options]
  O --> N{{Sales bargains<br/>up to 3 offers,<br/>never below the floor}}
  N --> W[/Orchestrator asks the owner in Hindi/]
  W -- owner taps Accept --> A[Confirm dates · order materials ·<br/>advance link · partner work orders]
  A --> X[/waits for advance, production, dispatch/]
  X --> G[GST invoice + e-way bill] --> C([Paid · closed])
```

**On the phone, the agents are the home page.** "Sutra की AI टीम" (Sutra's AI team) shows the five agents on a thread.
An agent lights up while it works. Below them: the order they are on, its journey (read → bargain → your OK →
advance → making → paid), and its latest steps written in as they happen, each marked **AI** or **नियम** (rules).
When a deal needs the owner, one red button appears: *सौदा तैयार · देखें और हाँ करें* ("Deal ready · review and OK").

### A real demo run

> 400 cotton sarees by 30 Jan · the buyer asked ₹3,000 · deal at about ₹3,370, above the 10% margin floor ·
> 122 on Rohit's own looms + 278 from 5 partner weavers · **the owner tapped 4 times**, from WhatsApp to payment.

## What's new here

1. **AI reads words; it never sets prices.** Prices, dates and margins come from the owner's own books and a
   deterministic engine. The model only understands the buyer's message, and that reading is checked against the
   catalog.
2. **Works with no AI at all.** Every agent step falls back to rules, and the journal records who decided each step:
   a model or the rules.
3. **Cluster sharing.** When the owner's machines can't make an order in time, nearby makers of the same product are
   offered the rest, and paid for it.
4. **A human holds the money.** Only the owner accepts orders, confirms payments and dispatches. Agents prepare;
   they never mark money as received.
5. **Survives a crash.** Each incoming WhatsApp is saved before it's processed, and each order's agent graph resumes
   from its last checkpoint after a restart, even mid-deal.
6. **Private by design.** Buyers never see the floor, the margin or internal notes; every agent step is in an
   audit journal.

---

## Everything else the app does

Beyond the agents, Sutra is a complete back office for a small maker, in Hindi, by voice or photo.

| | |
|---|---|
| 🎙️ **Speak to record** | "aaj 6 saree bani, 4 Jaipur bheji" → a preview → one tap writes production, material use, the sale and the invoice |
| 📸 **Snap a bill** | A supplier bill photo becomes stock in, a GST purchase entry and input tax credit; read on the phone, no AI key needed |
| 🧵 **Goods flow** | One thread: supplier → raw material → making → ready → client, with days-of-stock left and one-tap reorder on WhatsApp |
| 📒 **Khata** | Who owes me and whom I owe, overdue flags, UPI reminders, the MSME 45-day payment clock |
| 🧾 **GST** | Tax invoice or bill of supply by scheme, monthly summary, issues to fix, GSTR-1/2B exports for the CA |
| 📦 **Orders** | "Can I deliver?" from real capacity, price-floor check, dispatch with proof, translated buyer chat |
| 👥 **Labour** | Roll call, piece and day wages, advances (never more than 50% recovered per pay period), wage slips |
| 🛍️ **Buyers & cluster** | A buyer marketplace with instant quotes, cluster bulk splits, group buying, an impact report |
| 🏦 **Money & growth** | Advance by UPI, government scheme matcher, early payment (TReDS), ONDC catalog, CA portal |

## Screenshots

<table>
  <tr>
    <td align="center"><img src="docs/screens/phase2/o1-welcome.png" width="180"><br><sub>Onboarding for any trade</sub></td>
    <td align="center"><img src="docs/screens/phase2/o10-new-home.png" width="180"><br><sub>Home, read at a glance</sub></td>
    <td align="center"><img src="docs/screens/phase2/r3-goods-raw.png" width="180"><br><sub>Goods flow: raw materials</sub></td>
    <td align="center"><img src="docs/screens/phase2/r8-labour.png" width="180"><br><sub>Labour: roll call and wages</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screens/phase3/p3-04-bill-draft.png" width="180"><br><sub>Snap a bill: checked draft</sub></td>
    <td align="center"><img src="docs/screens/phase3/p3-07-gst.png" width="180"><br><sub>GST summary</sub></td>
    <td align="center"><img src="docs/screens/phase3/p3-10-invoice.png" width="180"><br><sub>GST invoice</sub></td>
    <td align="center"><img src="docs/screens/13-khata.png" width="180"><br><sub>Khata: who owes what</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screens/phase4/p4-02-inbox.png" width="180"><br><sub>Orders inbox</sub></td>
    <td align="center"><img src="docs/screens/phase4/p4-05-order-price.png" width="180"><br><sub>Price check against cost</sub></td>
    <td align="center"><img src="docs/screens/phase4/p4-10-dispatch-sheet.png" width="180"><br><sub>Dispatch with proof</sub></td>
    <td align="center"><img src="docs/screens/phase4/p4-15-listing-story.png" width="180"><br><sub>Catalog: photo to listing</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screens/phase5/p5-01-bazaar.png" width="180"><br><sub>Buyer bazaar</sub></td>
    <td align="center"><img src="docs/screens/phase5/p5-23-calendar.png" width="180"><br><sub>Capacity calendar</sub></td>
    <td align="center"><img src="docs/screens/phase6-7/p6-01-cluster-makers.png" width="180"><br><sub>Cluster dashboard</sub></td>
    <td align="center"><img src="docs/screens/phase6-7/p6-10-prices.png" width="180"><br><sub>Supplier price watch</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screens/phase8/p8-03-2b.png" width="180"><br><sub>GSTR-2B match</sub></td>
    <td align="center"><img src="docs/screens/phase8/p8-05-schemes.png" width="180"><br><sub>Scheme matcher</sub></td>
    <td align="center"><img src="docs/screens/phase9/p9-01-ca-portal.png" width="180"><br><sub>CA portal</sub></td>
    <td align="center"><img src="docs/screens/phase9/p9-03-ondc.png" width="180"><br><sub>ONDC catalog</sub></td>
  </tr>
</table>

All screenshots, phase by phase: [`docs/screens/`](docs/screens/).

---

## How it's built

```mermaid
flowchart LR
  subgraph Channels
    WA[WhatsApp Cloud API<br/>webhook]
    APP[Sutra app<br/>Flutter · Hindi/English]
    MC[Mission Control<br/>live demo board]
  end
  subgraph API["API · Node.js + TypeScript + Express"]
    R[REST /api/v1<br/>JWT + OTP · rate limits · idempotency]
    AG[Agents · LangGraph<br/>one graph per order]
    BR[Brain: Groq / Claude<br/>→ rules fallback]
    EN[Deterministic engines<br/>quote · pricing floor · deal desk ·<br/>GST invoice · e-way bill · UPI]
  end
  DB[(PostgreSQL 17 · Prisma<br/>orders · stock · khata ·<br/>agent checkpoints · message inbox ·<br/>audit journal)]
  WA --> R
  APP --> R
  MC --> DB
  R --> AG
  AG --> BR
  AG --> EN
  R --> EN
  EN --> DB
  AG --> DB
```

| Layer | Choices |
|---|---|
| **App** | Flutter, Riverpod, go_router; feature-first `data / domain / presentation`; the "Bahi" design system (ledger paper, thread stripes, rubber stamps, animated illustrations drawn in code) |
| **API** | Node.js 22, Express 5, TypeScript strict, zod, pino; routes → controller → service → repository |
| **Agents** | LangGraph state graph per order, checkpointed in Postgres; paused while it waits for the buyer, the owner or the floor; resumed by events |
| **AI** | Groq (Llama) through free keys, Claude as a second brain, and rules always (works with no key and no network) |
| **Data** | PostgreSQL 17 via Prisma; money as `Decimal(14,2)`; stock as a ledger of movements |
| **Runs on** | Docker (API + Postgres); ngrok for the demo phone |

Design patterns: Repository, Unit of Work, Strategy (AI providers, message channels), Chain of responsibility
(AI → rules), Command + Registry (voice actions), Factory (invoice numbering), Observer (domain events → alerts),
one composition root.

**Quality:** 289 backend tests (Vitest), 114 app tests (flutter_test), plus end-to-end agent runs
(`npm run agents:e2e`, `npm run deal:e2e`) and a chaos soak test that kills the API mid-run (`npm run agents:soak`).

---

## Run it

**1. Backend** ([sutra_backend](https://github.com/Dev-Saurabhraj/sutra_backend)):

```bash
cp .env.example .env              # then set two random JWT secrets
docker compose up -d db           # Postgres on localhost:5433
npm install
npm run db:push && npm run db:seed
npm run dev                       # API + agents on http://localhost:4000
```

**2. App** (this repo):

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000        # Android emulator
flutter run -d chrome --web-port 5173 --dart-define=API_BASE_URL=http://localhost:4000
```

On a physical phone, run `npm run tunnel` in the backend and `flutter run` with no dart-define: the app uses the
tunnel's fixed address. Or pass your computer's Wi-Fi address, for example
`--dart-define=API_BASE_URL=http://192.168.1.20:4000`.

**Demo login:** `98000 00001`, code `123456` (development only).

**3. See the agents work** (in the backend, each in its own terminal):

```bash
npm run mission          # Mission Control: http://localhost:4300
npm run buyer -- "Need 400 cotton sarees by 30 Jan, best price 3000 per piece"
```

The full stage walkthrough is in [`docs/DEMO_SCRIPT.md`](docs/DEMO_SCRIPT.md).

Checks: `flutter analyze` · `flutter test` here; `npm run typecheck` · `npm test` in the backend.

### Notes

- **Staying logged in:** the login is kept in secure storage and renewed for 30 days. On the web, use a fixed port
  (a random port is a new site with an empty login store).
- **Voice:** on Android, allow the microphone; Hindi needs Google's Hindi speech pack. On the web, Chrome only, on
  `localhost` or `https`. The typed box is always there as a fallback.

## Project structure

```
lib/
  app/              SutraApp, router, providers (composition root)
  core/             config, ApiClient (token refresh, idempotency keys), secure token store,
                    l10n (Hindi + English), formatters, device services behind interfaces
  design/           "Bahi" design system: tokens, type, theme, signature widgets, animated art
  features/<name>/  domain (models + repository interfaces) · data (HTTP + providers) · presentation
    agents/         the AI team on home: agents, journey, live steps
docs/               plan, rules, design, agents, demo script, screenshots
```

## Docs

| | |
|---|---|
| [PLAN](docs/PLAN.md) | Feature map, phase plan, requirements log |
| [AGENTS](docs/AGENTS.md) | How the agents work, guardrails, crash safety, how to run the deal demo |
| [DESIGN](docs/DESIGN.md) | The "Bahi" design language |
| [RULES](docs/RULES.md) | Engineering, product and regulatory rules (GST, DPDP, WhatsApp, UPI, labour) |
| [DEMO_SCRIPT](docs/DEMO_SCRIPT.md) · [PITCH_SCRIPT](docs/PITCH_SCRIPT.md) | The six-minute demo and the pitch |
| [Proposal](docs/Sutra_Project_Proposal.pdf) | The hackathon proposal |

## Team

Built by [Dev-Saurabhraj](https://github.com/Dev-Saurabhraj), [somcpp](https://github.com/somcpp) and
[saurya992004](https://github.com/saurya992004).
