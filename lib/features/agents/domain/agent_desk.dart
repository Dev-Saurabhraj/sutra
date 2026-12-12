/// AG3: the order agents at work, as the owner's home page shows them (`GET /agents/desk`).
library;

enum AgentRole {
  orchestrator('ORCHESTRATOR'),
  sales('SALES'),
  production('PRODUCTION'),
  inventory('INVENTORY'),
  finance('FINANCE');

  const AgentRole(this.wire);
  final String wire;

  static AgentRole? of(String wire) {
    for (final r in values) {
      if (r.wire == wire) return r;
    }
    return null;
  }
}

/// How an order the agents finished ended.
enum DeskEnd { closed, noDeal, failed }

class AgentState {
  const AgentState({required this.role, required this.busy, this.lastAction});
  final AgentRole role;

  /// Took a step in the last few seconds.
  final bool busy;
  final String? lastAction;
}

class DeskStep {
  const DeskStep({required this.id, required this.role, required this.action, required this.ai, required this.at});
  final String id;
  final AgentRole role;

  /// The journal's name for the step ("asked cluster"); the app words it for the owner.
  final String action;

  /// A model read the words (true) or the rules decided (false). RULES C7.
  final bool ai;
  final DateTime at;
}

/// The order the card follows: the live one touched last, else the last one finished.
class DeskFocus {
  const DeskFocus({
    required this.order,
    required this.buyer,
    required this.qty,
    required this.product,
    required this.productHi,
    required this.live,
    required this.waiting,
    required this.stage,
    required this.stop,
    required this.ended,
    required this.needsYou,
    required this.steps,
  });

  final String order;
  final String? buyer;
  final int qty;
  final String product;
  final String productHi;

  /// The agents are still on it (running a step, or waiting for someone).
  final bool live;

  /// Paused until someone acts (the buyer, the owner, the floor); false while a step is running.
  final bool waiting;

  /// What the agents wait for (NEGOTIATION, OWNER_DECISION, ADVANCE …), null while they work.
  final String? stage;

  /// Where on the journey it is: 0 read · 1 bargain · 2 your OK · 3 advance · 4 making · 5 paid; [journeyStops] = over.
  final int stop;
  final DeskEnd? ended;

  /// Waiting for the owner's Accept or Decline.
  final bool needsYou;

  /// Its latest steps, oldest first.
  final List<DeskStep> steps;
}

const journeyStops = 6;

class AgentDesk {
  const AgentDesk({required this.live, required this.needsYou, required this.agents, required this.focus});

  final int live;
  final int needsYou;
  final List<AgentState> agents;
  final DeskFocus? focus;

  bool get anyBusy => agents.any((a) => a.busy);

  factory AgentDesk.fromJson(Map<String, dynamic> j) {
    final f = j['focus'] as Map<String, dynamic>?;
    return AgentDesk(
      live: j['live'] as int,
      needsYou: j['needsYou'] as int,
      agents: [
        for (final a in (j['agents'] as List).cast<Map<String, dynamic>>())
          if (AgentRole.of(a['agent'] as String) case final role?) AgentState(role: role, busy: a['busy'] as bool, lastAction: a['lastAction'] as String?),
      ],
      focus: f == null ? null : _focus(f),
    );
  }

  static DeskFocus _focus(Map<String, dynamic> f) => DeskFocus(
        order: f['order'] as String,
        buyer: f['buyer'] as String?,
        qty: f['qty'] as int,
        product: f['product'] as String,
        productHi: f['productHi'] as String,
        live: f['status'] == 'RUNNING' || f['status'] == 'WAITING',
        waiting: f['status'] == 'WAITING',
        stage: f['stage'] as String?,
        stop: f['at'] as int,
        ended: switch (f['ended'] as String?) { 'CLOSED' => DeskEnd.closed, 'NO_DEAL' => DeskEnd.noDeal, 'FAILED' => DeskEnd.failed, _ => null },
        needsYou: f['needsYou'] as bool,
        steps: [
          for (final s in (f['steps'] as List).cast<Map<String, dynamic>>())
            if (AgentRole.of(s['agent'] as String) case final role?)
              DeskStep(id: s['id'] as String, role: role, action: s['action'] as String, ai: s['ai'] as bool, at: DateTime.parse(s['at'] as String)),
        ],
      );
}

abstract interface class AgentDeskRepository {
  Future<AgentDesk> desk();
}
