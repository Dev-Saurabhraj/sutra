# AG1 · Background agents

Sutra for a **medium unit**: Rohit's Kushwaha Handloom, 40 looms and about 45 people, taking bulk orders. A buyer's
WhatsApp order runs to payment by itself. The owner only decides: **Accept**, confirm money, dispatch. The app stays
the owner's interface: agents write into the features that already exist. Agent internals are shown in a CLI.

## Intake (PLAN §6)

1. **Problem:** a 40-loom unit needs a sales desk, a planner, a store keeper and an accountant to answer one bulk
   order: read it, check looms and yarn, price it, ask the advance, order yarn, invoice, e-way bill, chase payment.
   Rohit does it himself, late, from memory.
2. **Feasibility:** 🟢. Every step already exists as a tested service (quote, price floor, proforma, advance, purchase
   order, dispatch, e-way bill, khata). Agents only decide *which* service to call *when*. Models: free keys through
   keyhopper, Claude as the second brain, rules always (works with no key and no network).
3. **Solution:** one LangGraph graph per order, checkpointed in Postgres, paused (`interrupt`) whenever it needs the
   owner, the buyer or the factory floor, and resumed by events.
4. **Placement:** new `backend/src/agents/`; events from `orders` and `khata`; `whatsapp` routes buyers to the agents.
   No new app screens.
5. **Done when:** a buyer WhatsApps "need 150 silk-cotton sarees by 20 Jan"; the owner sees the plan in Orders, taps
   Accept, and the order goes through advance → production → dispatch → payment with every buyer message sent and
   every step visible in `npm run agents:watch`.

## How it works

```
 WhatsApp (buyer) ──▶ webhook ──▶ AgentRunner ──▶ LangGraph order graph (thread = one order, state in Postgres)
                                        ▲
 App (owner) ──▶ existing endpoints ──▶ EventBus: order.responded · order.advanceConfirmed · order.dispatched ·
                                       order.delivered · stock.materialsConsumed · khata.settled

 sales_intake ─┬─▶ production_plan ─┐
               ├─▶ inventory_check ─┼─▶ brief_owner ─▶ wait ◀──────────────────────────────┐
               └─▶ finance_check ───┘                   │ (interrupt: sleeps until an event) │
                                                         ├─ owner Accept ─▶ sales_confirm ∥ inventory_order ∥ finance_advance
                                                         ├─ buyer UTR ───▶ finance_payment
                                                         ├─ advance in ──▶ production_start
                                                         ├─ made on floor ▶ production_progress (ready? → alert owner)
                                                         ├─ dispatched ──▶ finance_dispatch (invoice, e-way bill, balance link)
                                                         ├─ buyer asks ──▶ sales_answer
                                                         └─ khata settled ▶ finance_close ─▶ orchestrator_close ─▶ END
```

| Agent | Decides / does | Tools (existing services) |
|---|---|---|
| 🧠 Orchestrator | one decision card for the owner; routes every event; closes the order | order chat, alerts |
| 💬 Sales | reads the buyer's message (model → rules); opens the order + proforma; every WhatsApp to the buyer | `MarketService.request`, WhatsApp sender |
| 🏭 Production | honest plan on 40 looms, other orders and days off; watches the floor; "ready to dispatch" | `QuoteService`, stock |
| 📦 Inventory | yarn short for this order; one purchase order per supplier after Accept | quote shortfalls, `StockService.sendPurchaseOrder` |
| 💰 Finance | margin and advance policy (50% thin, 30% ≥ ₹1 lakh, else 20%); UPI links; invoice, e-way bill, balance; payment claims | `OrderService.detail/requestAdvance/ewayBill`, `MarketService.claimAdvance` |

**Home (AG3):** the app opens on "Sutra की AI टीम": the five agents light up as they take steps, the live order's journey (read → bargain → your OK → advance → making → paid) and its latest steps in Hindi, each tagged AI or rules (`GET /agents/desk`, read-only over the journal, polled every 3 s; step details such as the floor stay in the journal).

**Where the owner sees it (no new screens):** order chat (🤖 Sutra messages in Hindi), alerts ("Plan ready… Accept?",
"ready to dispatch", "paid: UTR …"), Orders, Stock (supplier orders), Invoices, Khata.

**Guardrails:** money is never marked received by an agent (the owner confirms the advance and settles the khata);
numbers come from the engine, never from a model; a model's reading of a message is checked against the catalog;
the journal stores who decided each step (`ai:groq/…`, `ai:claude-…` or `rules`).

## Files

`backend/src/agents/`: `order-graph.ts` (orchestrator + graph), `sales|production|inventory|finance.agent.ts`,
`order-state.ts` (state, events, base class), `agent-runner.ts` (start/resume, event wiring, one job at a time),
`buyer-intake.ts` (pure reading of the message), `brain.ts` · `keyhopper-brain.ts` · `claude-brain.ts`,
`journal.ts`, `agent.repository.ts`, `checkpointer.ts` (LangGraph tables in the `langgraph` schema, away from Prisma).
Tables: `AgentThread` (order ↔ thread, what it waits for), `AgentStep` (the journal).

## AG2 · Deal desk

A buyer WhatsApps a bulk order that 40 looms can't finish by the date, and haggles over the price. The same order
agents now share the work with the cluster and bargain with the buyer, but never below a set floor.

### Intake (PLAN §6)

1. **Problem:** a 40-loom unit loses big orders it can't fill alone, and gives away margin when buyers haggle on
   WhatsApp ("best price 2800?"). Rohit either says no to the order or agrees a price without knowing his cost.
2. **Feasibility:** 🟢. Cluster capacity (who else makes this category and how many by the date), unit cost and quotes
   already exist as tested services. New code covers only the options, the price steps and the reading of replies
   (pure functions in `deal-desk.ts`).
3. **Solution:** Production asks the cluster for capacity by the date. Finance prices two options from real costs:
   **WITH_CLUSTER** (on time, partners help, dearer) and **OWN_LATER** (own looms only, later, cheaper), each with a
   walk-away floor. Sales offers both to the buyer and haggles for up to 3 rounds. The agreed price goes on the order
   with a revised proforma, the owner taps Accept, and partners get work orders.
4. **Placement:** `backend/src/agents/deal-desk.ts` (pure) plus new nodes in the existing order graph. The buyer's
   replies during the haggling go to the agents and do not open new orders. Partner work orders are ordinary `Order`s
   grouped by `parentCode = DEAL-<order code>`. No new app screens.
5. **Done when:** "Need 500 cotton sarees by 30 Dec, best price 2800 per piece" → options offered on WhatsApp →
   buyer counters at 2950 → the deal is agreed at or above 2800 and never below the floor → order rate and revised
   proforma updated → owner Accept → partner weavers get work orders. Every step shows in `npm run agents:watch`.

### Flow

```
 sales_intake (qty, date, target price) ─▶ production_plan ── own looms short by the date?
                                                 │ yes: ask the cluster (same category) "how many by 30 Dec?"
                                                 ▼
                                  finance: WITH_CLUSTER · OWN_LATER, floor = cost ÷ 0.9
                                                 ▼
 sales_offer ─▶ wait (NEGOTIATION) ◀───── buyer counters ── sales: step down (max 3 offers: ask → half-way → floor)
                     │ buyer says ok / price ≥ our next step
                     ▼                    buyer says no / below floor after "final" ──▶ walked away
 deal agreed: order rate = price, revised proforma ─▶ brief_owner ─▶ wait (OWNER_DECISION)
                     │ owner Accept
                     ▼
 as AG1 (buyer confirmed, materials, advance) + WITH_CLUSTER: one work order per partner (parentCode DEAL-<code>)
```

Journal steps: PRODUCTION `asked cluster` · FINANCE `priced options` · SALES `offered deal`, `countered`,
`deal agreed` or `walked away` · ORCHESTRATOR `asked owner` · PRODUCTION `shared work`.

### Guardrails

- Prices only come from the rules (cost, floor, concession steps), never from a model. A model only helps read the
  buyer's reply, and that reading is checked.
- Floor = 10% margin on the real cost (own cost plus what partners charge). No offer and no agreement goes below it.
- At most 3 offers: the ask, a step down, then "best and final" at the floor. After that the agents walk away.
- The owner still taps **Accept**. Nothing is promised to partners before that.
- Money is never marked received by an agent (as in AG1).
- A partner work order is a request (`QUOTED`). The partner accepts or declines it in their own app. Asks nobody
  answered are withdrawn (declined, with a note in the partner's chat) when the main order ships or is declined.
- A UPI reference (UTR) belongs to one payment. One already given at this business, as an order's advance or as a
  payment the agents noted, is refused: the agents ask the buyer for the right one and raise no alert. The buyer
  portal refuses it too.

### Run the deal demo

Run these in this order, just before the demo:

```bash
cd backend
npm run demo:prep -- --reset-demo-orders   # Rohit = 40 looms, clean agent log, earlier test and demo orders gone
npm run dev                # API; agents start with it
npm run agents:watch       # terminal 2: live agent steps ("deal agreed" prints a green banner)
npm run buyer -- "Need 400 cotton sarees by 30 Jan, best price 3000 per piece"   # terminal 3
npm run buyer -- "Can you do 3200? need all by 30 Jan"
npm run buyer -- "3350 for option 1, last price"
# then Accept the order in the app (Orders)
```

What the agents do with these lines (clean DB, 12 Dec): Rohit's 40 looms alone make 129 of the 400 by 30 Jan, so
option 1 adds 5 cluster partners for the other 271 (all 400 on time, ask ₹3,430) and option 2 is own looms only
(all by 11 Mar, ₹3,070). At ₹3,200 they come down to ₹3,380 for option 1 and offer option 2 at the buyer's own
₹3,200 ("works only with the later delivery"), never below it. ₹3,350 is above option 1's floor (₹3,330, cost + 10%),
so it is a deal at ₹3,350 (margin 10.6%). The floor moves a little as the date gets closer (fewer days on own looms):
run `npm run deal:e2e` on the demo morning, then `npm run demo:prep -- --reset-demo-orders`.

`demo:prep` on its own clears only deal orders and Rohit's agent orders that never started (quoted or declined).
`--reset-demo-orders` also removes confirmed and in-production ones, plus the order and payment alerts left by the
e2e checks. It never deletes an order that has a tax invoice or was dispatched: those are listed as kept.

Or `npm run deal:e2e` for the automatic check. It plays Saanjh Studio (+919700000003), or pass `-- --from +91…`, and
does every step above, Accept included. `-- --qty 400 --by "30 Jan" --open 3000 --counter 3200 --final 3350` are the
defaults; its checks come from the agents' own prices, so other numbers work too. It also logs in to the buyer portal
as that buyer (a temporary login if they have none) and checks the order shows no floor or margin.

The order chat is shared: the owner sees everything, the buyer only what was said to them. The agents' plan for the
owner (floor, margin, who weaves what) is an `internal` message, and on Sutra's messages the buyer reads only the
English line (the Hindi line beside it is for the owner). Buyer order view, order-list preview and the buyer's data
export all follow this.

### Checks

| Command | What it does |
| --- | --- |
| `npm run agents:e2e` | One order from WhatsApp to payment through the running API (Neel Textiles), a reused UTR refused |
| `npm run deal:e2e` | The deal above, Accept included (Saanjh Studio), and the buyer portal shows no floor or margin |
| `npm run agents:soak` | Chaos on its **own** API on :4100: haggle and walk away, gibberish, a UTR with no order, two orders from one phone, a reused UTR, a burst of buyers, the API killed mid-run and with messages queued, a price between two options. Checks invariants (no offer ever below the buyer's own price), then deletes everything it made. `-- --ai` uses the real brains, `-- --keep` leaves the data, `-- --clean` only cleans |

The soak never records production, dispatch or khata settlements. "Something was made" resumes every waiting order
of the business, so it would move the demo's order. Run the e2e checks before `demo:prep`, not after.

## Run it

```bash
cd backend
# optional brains: GROQ_API_KEYS=… GEMINI_API_KEYS=… (keyhopper) and/or ANTHROPIC_API_KEY=… in .env
npm run db:push            # AgentThread + AgentStep
npm run demo:prep          # Rohit = 40 looms, clean agent log (keeps all accounts and records)
npm run dev                # API; agents start with it
npm run agents:watch       # terminal 2: live agent steps
npm run buyer -- "Namaste, need 150 silk cotton sarees by 20 Jan please"   # terminal 3: a buyer's WhatsApp
```

With a WhatsApp Cloud API number (`WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_TOKEN`, webhook on a public URL such as
ngrok), the same messages arrive from and go to a real phone. Without it, replies are logged and kept in the order chat.

## Crash safety

A buyer's WhatsApp is stored (`InboundMessage`) before the webhook answers 200, because WhatsApp never resends after
a 200. A message WhatsApp delivers twice (same message id) is stored once. Each order graph runs under a lease
(`AgentLease`) that a heartbeat renews. When the API starts, and every half lease after, it picks up stored messages
and `RUNNING` orders whose lease ran out:
- a message is replayed on the same order, never as a second order, and never applied twice;
- an order cut between two steps carries on from its last LangGraph checkpoint;
- one cut before anything was saved, with no message to replay, is marked failed and the owner gets an alert.

Several API instances can share one database: a live lease is never taken over. `AGENT_LEASE_MS` (default 60000)
sets how soon a dead instance's work is picked up. `npm run agents:soak` kills its own API mid-run to check all this.

The same sweep then does the agents' housekeeping (`agent-chores.ts`, rules in `sweep-rules.ts`), each order re-read
under its lease:
- **Missed owner action:** the app saved Accept or Decline, but the graph still waits at the owner's decision; or
  the owner confirmed the advance, but the graph still waits for it. The graph is resumed with the event it missed,
  once the change is older than `AGENT_GRACE_MS` (default 2 minutes, so a live event always comes first).
- **Advance reminder:** an advance asked `ADVANCE_REMIND_MS` ago (default 2 days) and not claimed or paid gets one
  polite WhatsApp with the same UPI link. Finance logs `reminded advance` before sending, so an order is never
  reminded twice, whichever instance sends it.
- **Old buyer messages:** handled `InboundMessage` rows are deleted after 90 days (DPDP). A buyer's own data export
  includes them, and deleting the account deletes them.

## Known limits

- One business per WhatsApp number (`AGENT_BUSINESS_PHONE`).
- A buyer with two open orders: UTRs and questions go to the latest one.
- Messages after WhatsApp's 24-hour window need approved templates before going live (RULES C3).
- A lost dispatch or delivery event is not caught up yet (only Accept/Decline and the advance are); the owner's
  record in the app is right, the agents' journal stops at the earlier stage.
- The advance reminder goes out about 2 days after the buyer last wrote, outside WhatsApp's 24-hour window: on the
  Cloud API it needs an approved utility template (RULES C3).
