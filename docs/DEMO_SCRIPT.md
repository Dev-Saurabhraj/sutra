# Sutra: 6-minute demo · "a bulk order runs itself"

**Story:** Rohit runs Kushwaha Handloom in Chanderi: 40 looms, about 45 people. A boutique sends a bulk order on
WhatsApp and haggles over the price. Today that takes a sales clerk, a planner, a store keeper and an accountant. With
Sutra, agents do the work in the background, the cluster's other weavers share the load, and Rohit only decides.

## Screens

| Where | What | Notes |
|---|---|---|
| **Projector** | **Mission Control**: http://localhost:4300 (press **F** for full screen) | The buyer's WhatsApp (left), the agents (centre), Rohit's phone in Hindi (right) |
| **Your hand / camera** | Rohit's phone: the Sutra app logged in as `98000 00001`, OTP `123456` | Realme over USB (`adb reverse tcp:4000 tcp:4000`) |
| **Your laptop, off-screen** | The buyer box at the bottom of Mission Control | One click fills each buyer line below. **B** hides it from the projector |
| **Backup** | A terminal with `npm run agents:watch` | Same steps as plain text, if the browser misbehaves |

No WhatsApp Cloud number is needed: the buyer box posts to the same webhook Meta would call.

## Before the demo (15 minutes earlier, in this order)

```bash
cd backend
npm run dev                                # terminal 1: API on :4000 (agents start with it)
npm run deal:e2e                           # terminal 2: plays today's deal end to end; fails loudly if line 3 would not land
npm run demo:prep -- --reset-demo-orders   # clears that test order, the agent log and test orders holding the looms
npm run mission                            # terminal 2: Mission Control on :4300
npm run agents:watch                       # terminal 3 (backup, can stay hidden)
```

Leave `npm run dev` running: it does not need a restart after `demo:prep`, and restarting it with other terminals open
risks two API servers. Then **hot-restart the app** on the phone (so it reloads after the reset), check the app
language is **हिंदी** (Settings), and leave it on **Home**. Open
the bare address http://localhost:4300 (type it fresh; don't reload an old tab: clicking a tab puts
`?order=…` or `?replay=…` in the address, and a reload reopens that tab) and check:

- the header says **● live** and **brain groq+rules** (or `rules` with no AI keys, which works the same);
- **follow new orders** is ticked, so the board jumps to the new order by itself;
- a **▶ SUT-… saved replay** tab is at the top. That is the fallback for step 11, and it survives the reset (see
  "Saved replay" below);
- Rohit's phone (the real one) shows the app in **हिंदी**, on **Home**, and the **Sutra की AI टीम** card at the top reads
  *"WhatsApp पर ऑर्डर आते ही टीम काम शुरू करेगी"* (no live order). If it still shows an old order, run `demo:prep` again
  and hot-restart the app.

If `deal:e2e` fails, don't improvise numbers on stage: tell the team, and use the longer pitch over the saved replay.

## The run

Every figure below is **"about"**: the cost floor rises about ₹10 a day and the split of looms changes as 30 Jan gets
closer (on 12 Dec: 122 own + 278 from the cluster, floor ₹3,340). Read the exact ones off the board as you speak. The
**Last price** chip works out its price from the board (just above the floor, under our last offer), so it always
lands; the chip shows the number before you send.

| # | Time | Do | Say |
|---|---|---|---|
| 1 | 0:00 | Projector on Mission Control. Hold the real phone up on **Home**: the AI team card, five agents resting on the thread | "Rohit has 40 looms and 45 people. Every bulk order needs four people's work: sales, planning, stores, accounts." |
| 2 | 0:30 | Buyer box, as **Kaveri Boutique**: chip **Bulk + haggle** → *"Need 400 cotton sarees by 30 Jan, best price 3000 per piece"* → **Send** | "A boutique writes on WhatsApp, like they always do. 400 pieces, a tight date, a low price." |
| 3 | 0:45 | Point at the loom: beads fly out from the Orchestrator. Then the **phone's Home**: the agents light up (a busy one fills teal and pulses), the order appears with its journey thread on **पढ़ा · Read**, and the newest steps write in one at a time, each tagged **AI** or **नियम** | "Sales read the message: see the badge, *read by groq*. Production, Inventory and Finance check looms, yarn and cost **at the same time**." |
| 4 | 1:15 | Point at **Cluster**, then **The haggle** panel | "His 40 looms can make only about 120 by the 30th" *(read it off the board)*. "So Production asked the cluster, and partner weavers in Chanderi offered their free looms for the rest. Finance priced two options from real costs: all 400 on time with partners at about ₹3,450, or his own looms only, partly late, at about ₹3,070. The red post is the floor, a 10% margin. The agents never go below it." (Say how many partner weavers only after the deal, step 9: the board shows the split then.) |
| 5 | 1:45 | Left phone: the offer arrives on the buyer's WhatsApp (*"We can't do ₹3,000/pc…"*). The real phone's journey thread moves to **मोलभाव · Bargain**. Buyer box: chip **Counter** → *"Can you do 3200? need all by 30 Jan"* → **Send** | "The buyer pushes back, as buyers do." |
| 6 | 2:10 | Point at the haggle line: the buyer's ◆ and our second offers (the phone's step list shows *मोलभाव: नया दाम भेजा*) | "₹3,200 works only with the later delivery. For all 400 on time, Sales steps down to about ₹3,400: towards the buyer, never below the floor. At most three offers, then it walks away." |
| 7 | 2:30 | Buyer box: chip **Last price ₹…** (the chip shows the price it will send, about ₹3,370) → *"… for option 1, last price"* → **Send** | Big stamp **सौदा पक्का · DEAL AGREED**. "That is above the floor, so the agents take it: about a 10% margin, all 400 by 30 Jan. The proforma is revised to the agreed price." |
| 8 | 2:50 | **The real phone's Home**: the Orchestrator turns red and the big button **सौदा तैयार · देखें और हाँ करें** appears. Tap it (not the alert): it opens the order | "Rohit watched his AI team work on his home screen, in Hindi. Now it needs one thing from him: his OK." |
| 9 | 3:20 | On the real phone, tap **Accept** | Loom: Sales confirms the dates to the buyer, Finance sends the advance UPI link, Production sends **work orders to the partner weavers** (the card header now shows how many, about five, and their pieces). "One tap, four departments, and the partners get their share as work orders in their own app." |
| 10 | 4:00 | Buyer box: chip **Advance paid** (a fresh UTR is filled in) → **Send** | "Finance matched the payment reference. But **only Rohit** can say the money arrived: an agent never marks money as received." |
| 11 | 4:30 | Click the **▶ SUT-1315 saved replay** tab at the top (the full order; SUT-1317 is the haggle backup) → press **R** | "Here is an order that ran all the way earlier: advance, production, dispatch with the GST invoice (and the e-way bill check), balance paid." Let the replay reach **हिसाब बंद · ORDER CLOSED**. |
| 12 | 5:20 | Point at the counters at the bottom | "WhatsApp to payment: Rohit tapped four times." (The clock on a saved replay is a scripted test run, so it says so: don't quote it as a real order's time.) " Every rupee came from his own books, never from a model. Every AI step falls back to rules, so it works with no internet AI at all. Sutra: the back office of a growing factory." |

**Buyer portal (optional):** buyers never see Rohit's floor or margin (not in the order view, the list preview or an
export), so the buyer mode of the app is safe to show. Log in as **Kaveri Boutique**: only Kaveri, Neel and Chandu have
portal logins (Saanjh Studio has none). Mission Control's left phone already shows the buyer's view, so this is extra.

### Longer version (8 to 9 minutes, all live)

After step 10, stay on the live order:

1. On the phone, confirm **Advance received**. Production puts the order on the looms and tells the buyer.
2. Record Rohit's **own** pieces: voice **"aaj 122 saree bani"** → Yes (his share from the plan, about 120; read the
   exact number off the board).
3. Record the partners' pieces **coming in**: on the goods screen, **Stock in** the rest (about 278) received from the
   cluster weavers. Partners' pieces are not added to Rohit's stock by themselves; he records them like any delivery.
4. When his stock covers the **full** order (own + partners = 400), Production says **"ready to ship"**, alerts Rohit and
   tells the buyer. Below the full quantity, Dispatch is refused.
5. **Dispatch** (VRL Logistics, LR 884213, photo). Finance makes the tax invoice, checks the e-way bill (needed above
   ₹50,000) and sends the balance UPI link.
6. Buyer box **Balance paid** → phone: **Khata** → settle the entry → **ORDER CLOSED**.

Rehearse this version once: the numbers in steps 2 and 3 come from that run's plan.

### Saved replay (one-time setup, already done for the demo)

`demo:prep` clears the agent log, so finished orders disappear from the live tabs. A saved replay is a file and stays:

```bash
npm run mission -- --save SUT-1234     # after an order has run to "order closed"; writes mission-control/replays/SUT-1234.json
```

Saved replays show as **▶ … saved replay** tabs, and the board opens on one when the agent log is empty.

## Keys on Mission Control

| Key | Does |
|---|---|
| **F** | Full screen |
| **B** | Hide or show the buyer box |
| **H** | Rohit's phone in Hindi or English (show both to the judges) |
| **R** | Replay the selected order from the start, at demo pace |
| **S** | A soft sound per agent step (off by default) |

## If something goes wrong

| Symptom | Fix |
|---|---|
| Header shows **offline** | Mission Control lost its server: check terminal 2, run `npm run mission` again, and reload the page |
| **brain** shows **API down** | The API on :4000 stopped: check terminal 1. Nothing moves without it |
| A message is sent, nothing moves | Check terminal 1 for errors. Meanwhile: click the **▶ saved replay** tab and press **R**. The replay is real data from an earlier run |
| Board opens on an old order or the wrong replay | The address still has `?order=…` or `?replay=…`: open the bare http://localhost:4300 |
| No **saved replay** tab | Run one order to the end (`npm run agents:e2e`), then `npm run mission -- --save <its code>` and reload |
| The board stays on an old order | Click the new order's tab at the top, or tick **follow new orders** |
| "UTR already used" | Use the chip again: each click fills in a new 12-digit UTR |
| The plan says the looms are full | Earlier test orders hold them: `npm run demo:prep -- --reset-demo-orders`, then hot-restart the app (`npm run dev` keeps running) |
| No internet at the venue | Fine: the fonts are bundled, and the agents fall back to rules (the badge says `rules`) |
| The projector is small | Mission Control is laid out for 1920×1080. At lower resolutions, zoom the browser out (Ctrl −) |

## Questions judges ask

- **"Is the AI making up prices?"** No. Prices, dates and margins come from the engine (recipe cost, loom capacity,
  other orders, days off). A model only reads the buyer's words, and that reading is checked against the catalog.
  Every step records who decided it (`ai:groq/…`, `ai:claude-…` or `rules`).
- **"What if the AI is down?"** The rules path runs the same flow. To show it, set `SUTRA_AI=off` in `.env` and restart `npm run dev`; the badge then says `rules`.
- **"Who holds the money?"** Nobody but Rohit. The buyer pays straight to his UPI ID, and only he confirms it arrived.
- **"Does this need WhatsApp Business API?"** For real phones, yes (a verified number and templates after 24 hours).
  The demo uses the same webhook with a stand-in sender.
