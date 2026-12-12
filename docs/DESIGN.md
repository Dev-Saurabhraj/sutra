# "Bahi": the Sutra design language

Sutra replaces a paper **bahi-khata**: the red cloth-bound ledger that most Indian shops still use. It also carries
the name *sutra*, meaning thread. So the app looks like a well-kept ledger stitched together with thread. It does not
look like a generic SaaS dashboard or an "AI app".

The website (`thread/`) set the palette and type. The app keeps them and adds the ledger-and-thread language below.

## 1. What we avoid (and what we do instead)

| Avoid | Why | Instead |
|---|---|---|
| Purple/blue gradients, glassmorphism, neon glows | Reads as a template "AI app" | Flat paper, ink and dyed-thread colours |
| ✨ sparkles, robot icons, "AI-powered" badges | Users don't care how it works; it feels gimmicky | "Sutra ने पढ़ा" (Sutra read it) in plain words |
| Chat-bubble assistant screens | Our users don't chat with software | Voice → a ledger slip (*parchi*) to confirm |
| Generic progress bars and donut charts | Abstract | **Spools** that unwind as stock runs out |
| Pill-shaped status chips everywhere | Generic | **Rubber stamps**: slightly rotated, inked, uppercase |
| Floating action button | Generic Material look | The **charkha** voice button, centred in the woven nav |

## 2. Colour (from the website)

| Token | Hex | Use |
|---|---|---|
| `sindoor` (brand) | `#B4441F` | Primary actions, ledger margin rule, stamps for money owed |
| `sindoorDeep` | `#8F3416` | Pressed states, headings on paper |
| `sindoorWash` | `#FBEDE7` | Highlight wash |
| `neel` (teal) | `#0F766E` | Voice, "OK" states, received money |
| `neelWash` | `#E6F4F2` | Voice backgrounds |
| `haldi` (gold) | `#E9C46A` | Thread accents, zari highlights, warnings |
| `ink` | `#1F2937` | Text |
| `inkSoft` | `#6B7280` | Secondary text |
| `rule` | `#E7E2DC` | Ledger lines and borders |
| `paper` | `#FAF7F2` | App background |
| `card` | `#FFFDF9` | Ledger page |
| `kumkum` | `#B91C1C` | Critical stamps only |

A dark theme is deferred to Phase 6. Paper-white reads better outdoors in sunlight, where our users work.

## 3. Type

- **Fraunces** (serif, 600–700): screen titles and big numbers. It gives the ledger-ink feel.
- **Inter**: body text and UI.
- **Noto Sans Devanagari**: all Hindi text, sized one step larger than the Latin text next to it.
- Numbers use tabular figures and Indian grouping: ₹1,23,456.

## 4. Signature components

| Component | Description |
|---|---|
| **ThreadStripe** | A 4 px woven stripe (sindoor · haldi · neel · haldi) under headers and between sections. It comes from the website's `.thread` class. |
| **LedgerCard** | A page of the bahi: card colour, faint horizontal ruled lines, and a double **red margin rule** on the left. Lists live inside it. |
| **Stamp** | A status mark that looks like a rubber stamp: uppercase, double border, rotated −4°, ink colour by meaning: पक्का/OK (neel), कम/LOW (haldi-dark), ख़त्म/CRITICAL (kumkum), बाकी/DUE (sindoor). |
| **SpoolGauge** | A thread spool whose wound thread shrinks with days of stock left. It replaces progress bars for stock. |
| **CharkhaMic** | The voice button: a spinning-wheel motif. While listening, the spokes turn and a thread winds around it, so it shows that we are "spinning your words into entries". |
| **WovenNavBar** | The bottom navigation is a woven strip. A **shuttle** (a small boat shape) slides to the active tab. The charkha sits in the middle. |
| **Parchi** | A slip of paper with a perforated top edge. It is used for voice previews and confirmations: "यह लिखूँ?" (Should I write this?) |
| **AmountText** | ₹ amounts in Fraunces. Money coming in is neel, money going out is sindoor. |

### Finding and learning features (`lib/features/guide/`)

| Piece | Rule |
|---|---|
| **FeatureCatalog** | Every maker feature is one entry: icon, a title the user would say, one line on what it is for, three steps, route, and who may see it. A new screen is offered to users by adding an entry here; the "All" tab, search, guides and "New" stamps read from it. |
| **"All" tab** | Every feature on one page, grouped like a day's work (every day · money · selling · team · GST · grow · my app), searchable with everyday words ("udhaar", "salary"). |
| **"?" (HelpButton)** | On every screen title. Opens the same three-step guide on a parchi, with Listen. |
| **Home** | Sutra's agents first: the **AI team card** (five agents on a thread, lit while they work; the order they are on, its journey as a `StageThread`, its last four steps written in one at a time, each tagged AI or rules; one sindoor button when the deal needs the owner). Then today (≤3 rows, then "Show more"), then one row in thumb reach: Speak · Bill photo · All. Nothing else; quick entries, business numbers and the five-to-learn card live in "All". |
| **Welcome tour** | Four cards, once per phone, replayable from "All" and Profile. |

### Animated illustrations (`lib/design/art/`)

These are drawn in code with `CustomPainter` and loop on a 0..1 clock (`AnimatedArt`). There are no image files, so
they stay crisp at any size, are tiny on low-end phones and work offline. When the OS asks for reduced motion, they show
a still frame.

| Art | Where | What moves |
|---|---|---|
| `LoomPainter` (handloom) | Home hero, onboarding | The shuttle flies across, warp threads lift, cloth rows grow |
| `DiyaPainter` (brass) | 〃 | The flame flickers, the glow breathes, sparks rise |
| `PotteryWheelPainter` | 〃 | The wheel spins, the pot's walls rise |
| `SpinningTopPainter` (toys) | 〃 | The lacquered lattu whirs and wobbles |
| `PickleJarPainter` (food) | 〃 | The jar fills, mango pieces bob |
| `GearsPainter` (machining) | 〃 | Meshed gears turn, a spark at the tool |
| `WorkbenchPainter` (other) | 〃 | A hammer taps the anvil |
| `FlowPipeline` | Goods screen, onboarding | Beads travel the thread supplier → client; stations are tappable |
| `BalanceScale` (tarazu) | Home | Tilts toward to-receive or to-pay and settles with a sway |
| `ThreadProgress` | Onboarding | Finished steps are woven stripes; a needle works the current one |
| `ScanThread` | Snap a bill, catalog photo | A stitching thread runs down the photo while it is read |
| `WovenBar` | GST, catalog | A meter woven like cloth instead of a flat progress bar |
| `ProductionCurve` | Order detail | "Can I deliver?" as yarn spun upward over the days; the buyer's quantity is a dashed line, their date a red post, and a knot is tied where they cross (what you can honestly promise) |
| `StageThread` | Order detail | The order's journey as one thread: woven where it has been, a shuttle resting on the current knot, cut if declined |
| `CostBar` | Order price check, catalog | The price as a woven strip: haldi materials, neel wages, sindoor what you keep; a red cut mark when cost runs past the price |

New illustrations follow the same rules: draw in a 100×100 box, use only palette colours, keep the loop under 5 s,
and show a sensible still frame.

## 5. Motion

- Short and physical: 180–260 ms with ease-out.
- The thread winds onto the charkha while listening, and the shuttle slides across the nav.
- A stamp "thunks" (scales 1.15 → 1.0) when an entry is saved.
- No bouncy springs or confetti.

## 6. Voice and copy

- Speak like a helpful *munim* (accountant), not a robot: "ठीक है, लिख लिया" (OK, written down) and never "Operation successful".
- Address the user with respect: "रोहित जी".
- Every screen title is also a question the user would ask: "क्या कम है?" (What's running low?) "किसका बाकी है?" (Who owes what?)

## 7. Text and alignment

- Ledger rules are drawn under each `LedgerLine`, never as a fixed background grid. A grid cut through rows of different
  heights; that was the bug users saw.
- Devanagari needs room above the line for matras (ि ी ँ). Display text uses line height 1.3 and body text 1.4, both
  with even leading. Never set Hindi text below 1.25.
- Rows have a 56 dp minimum height. Labels may wrap; figures stay on one line.
- Questions are titles; numbers are big; sentences are short.

## 8. Layout

- One column, max width 480 dp. On tablets and desktop it is centred like a ledger on a desk.
- 16 dp page padding, 12 dp gap between cards, 48 dp minimum touch target.
- Primary actions sit in the lower half of the screen.
