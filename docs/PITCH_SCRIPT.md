# Sutra: what to say to the judges (about 8 minutes)

Spoken script: **Open** (30 s), **Live run** (5 min, the clicks are in `DEMO_SCRIPT.md`), **Under the hood**
(2 min), **Close** (20 s). Read figures off the board; every number here is "about".

---

## 1. Open (30 s)

> "This is Rohit. He runs a handloom unit in Chanderi: 40 looms, about 45 people.
> When a boutique sends a bulk order on WhatsApp, four people have to work on it: someone in sales talks to the buyer,
> a planner checks the looms, the store checks yarn, an accountant works out cost and payment. A small unit can't
> afford those four people, so Rohit does it all himself, in his head, in Hindi, late at night.
>
> Sutra gives him that back office as a team of AI agents. They do the work; **Rohit only decides.**"

## 2. Live run (5 min)

Follow the steps in `DEMO_SCRIPT.md`. One line to say at each moment:

| Moment | Say |
|---|---|
| Buyer's WhatsApp arrives | "A boutique wants 400 sarees by 30 January at ₹3,000. Tight date, low price." |
| Beads fly out on the board | "The **Sales** agent reads the message. **Production, Inventory and Finance** then check looms, yarn and cost **in parallel**." |
| Cluster + haggle panel | "His own looms make only about 120 in time, so Production asks the **cluster**: other weavers in Chanderi offer their free looms. Finance prices two options from his real costs. The red post is the **floor**, a 10% margin. The agents never go below it." |
| Buyer counters | "The buyer pushes back. Sales moves toward the buyer step by step, never below the floor, and walks away after three offers." |
| **DEAL AGREED** stamp | "That price is above the floor, so the agents accept it. No human typed a word yet." |
| Phone buzzes in Hindi | "Rohit doesn't read English, and he doesn't need to. The whole deal comes to him in Hindi with **one question: Accept?**" |
| Rohit taps Accept | "One tap, and four agents act: Sales confirms the dates, Finance sends the advance UPI link, Inventory orders the yarn, Production sends **work orders to the partner weavers** in their own app." |
| Advance paid | "Finance matched the payment reference, and it refuses a reference that was already used. But only **Rohit** can say the money arrived. An agent never marks money as received." |
| Saved replay to ORDER CLOSED | "Here's an order that ran all the way: production, dispatch with the GST invoice and e-way bill check, balance paid, books closed. WhatsApp to payment, **Rohit tapped four times.**" |

## 3. Under the hood: how the agents work (2 min)

Point at the board's centre column while you say this.

> **"It's one workflow per order, not a chatbot."**
> Every order is a **LangGraph state graph**: a map of steps, each owned by an agent. There are five agents:
>
> - **Sales**: reads the buyer's message, makes offers, haggles, talks to the buyer.
> - **Production**: plans the order on the real looms, asks the cluster for free looms, tracks pieces made.
> - **Inventory**: what yarn the store lacks, and purchase orders to suppliers.
> - **Finance**: cost, margin, the floor, the advance, the invoice, the e-way bill, payments.
> - **Orchestrator**: puts it all in front of Rohit as **one decision**, then routes whatever happens next.

> **"They work in parallel, then wait."**
> After Sales reads the order, Production, Inventory and Finance run **at the same time**, and Finance merges their
> answers into priced options. Then the graph **pauses**. It waits for the buyer's reply, for Rohit's tap, or for an
> event from the floor, and wakes the right agent when it comes. An order can wait for weeks; nothing is held in
> memory.

> **"AI reads words. The numbers never come from AI."**
> A language model (Groq, Llama) only **understands the buyer's message**, and its answer must fit a strict schema
> or it's thrown away. Prices, dates and margins come from Rohit's own books: recipe cost, loom capacity, other
> orders. If the AI is down, every step falls back to **rules** and the same flow runs. The badge on the board shows
> who decided each step: `groq` or `rules`.

> **"The deal desk has hard limits."**
> The agents bargain in at most three rounds: first the asking price, then halfway, then the floor. The floor is a
> 10% margin, and the agents never go under it. They also never offer **less** than the buyer already offered.

> **"A human stays in charge of what matters."**
> Accepting an order, confirming money, and dispatch are **Rohit's** taps. The agents prepare everything and ask one
> clear question.

> **"It survives a crash."**
> Every WhatsApp message is saved to an **inbox in the database before** an agent touches it. The graph's state is
> checkpointed in **Postgres** after every step. If the server restarts mid-deal, the agents pick up exactly where they
> were. Background chores send one reminder if the advance is late and catch up on anything missed.

> **"Private by design."**
> The buyer never sees Rohit's floor, margin or internal notes: not on WhatsApp, not in the buyer app, not in a data
> export. Every agent step is written to an **audit journal**, which is what you see on this board.

## 4. Close (20 s)

> "WhatsApp to payment, the agents did the back-office work, the cluster shared the load, and Rohit made four
> decisions in his own language. Sutra: **the back office of a growing factory.** Thank you."

---

## Short answers for questions

| Question | Answer |
|---|---|
| Is the AI making up prices? | No. It only reads the buyer's words; prices come from the engine and Rohit's own costs. |
| What if the AI is down or there's no internet? | Every step falls back to rules and the same flow runs. The badge says `rules`. |
| Who holds the money? | Nobody but Rohit. The buyer pays straight to his UPI; only he confirms it arrived. |
| What if the server crashes mid-deal? | Messages are stored before processing and the graph is checkpointed in Postgres; it resumes where it stopped. |
| Why multiple agents, not one prompt? | Each department has its own rules and data. They run in parallel, and each step is auditable on its own. |
| Real WhatsApp? | Same webhook Meta calls. A real number needs WhatsApp Business API approval; the demo uses a stand-in sender. |
| Tech stack? | Flutter app, Node + TypeScript + Express, PostgreSQL with Prisma, LangGraph for the agents, Groq for language. |
