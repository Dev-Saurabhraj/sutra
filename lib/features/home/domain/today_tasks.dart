import '../../../core/format/formatters.dart';
import '../../../core/l10n/app_strings.dart';
import '../../orders/domain/order_models.dart';
import 'home_models.dart';

enum TaskKind { orders, lowStock, wagesOverdue, gst, advance, receive, wagesDue, pay, alert }

/// One thing worth doing today, with the screen that does it. The home page lists these instead of making
/// the owner read every card and work out what matters.
class TodayTask {
  const TodayTask({required this.kind, required this.title, required this.action, required this.route, this.tab = false, this.station, this.urgent = false, this.alertId});

  final TaskKind kind;
  final T title;

  /// The verb on the button: "Answer", "Reorder", "Pay".
  final T action;
  final String route;

  /// A bottom-bar tab (switch to it) rather than a screen that opens on top.
  final bool tab;

  /// Which stop of the goods thread to open (index into the five stations).
  final int? station;
  final bool urgent;

  /// Set when the task comes from an alert, so opening it marks the alert read.
  final String? alertId;
}

/// Alert kinds the numbered tasks below already cover (showing both would repeat the same thing).
const _coveredAlerts = {'ORDER', 'LOW_STOCK', 'GST'};

/// What needs doing, most pressing first: buyers waiting, material running out, late wages, tax errors, money to collect.
/// A helper (munim) only sees goods and orders; money stays with the owner.
/// [orders] are the open orders (new and running): an advance asked and not paid yet holds up production.
List<TodayTask> todayTasks(HomeSummary h, {required bool helper, List<Order> orders = const []}) {
  final k = h.kpis;
  final tasks = <TodayTask>[
    if (k.newRequests > 0)
      TodayTask(
        kind: TaskKind.orders,
        urgent: true,
        title: T('${k.newRequests} नई माँग आई है, ख़रीदार जवाब का इंतज़ार कर रहा है', '${k.newRequests} new order request${k.newRequests == 1 ? '' : 's'} waiting for your answer'),
        action: const T('जवाब दें', 'Answer'),
        route: '/orders',
      ),
    if (h.flow.rawLow > 0 && !h.flow.isTrader)
      TodayTask(
        kind: TaskKind.lowStock,
        urgent: true,
        title: T('${h.flow.rawLow} कच्चा माल कम है', '${h.flow.rawLow} raw material${h.flow.rawLow == 1 ? ' is' : 's are'} running low'),
        action: const T('मँगवाएँ', 'Reorder'),
        // the owner gets the ready purchase order; a helper only sees the goods (ordering spends money)
        route: helper ? '/inventory' : '/purchase-plan',
        tab: helper,
        station: helper ? 1 : null,
      ),
  ];
  if (helper) return tasks;

  final l = h.labour;
  return [
    ...tasks,
    if (l.overdue > 0)
      TodayTask(
        kind: TaskKind.wagesOverdue,
        urgent: true,
        title: T('${Fmt.inr(l.overdue)} मज़दूरी देने की तारीख़ निकल गई', '${Fmt.inr(l.overdue)} in wages is past its pay-by date'),
        action: const T('दें', 'Pay'),
        route: '/labour',
        tab: true,
      ),
    if (h.gst.registered && h.gst.issues > 0)
      TodayTask(
        kind: TaskKind.gst,
        title: T('GST में ${h.gst.issues} चीज़ें ठीक करनी हैं', '${h.gst.issues} GST issue${h.gst.issues == 1 ? '' : 's'} to fix'),
        action: const T('ठीक करें', 'Fix'),
        route: '/gst',
      ),
    // money waiting before work starts (a claimed advance already has its own "check your UPI" alert)
    for (final o in orders)
      if (o.advance?.status == AdvanceStatus.requested)
        TodayTask(
          kind: TaskKind.advance,
          title: T(
            '${o.buyer?.business ?? o.code} से ${Fmt.inr(o.advance!.amount)} एडवांस अभी नहीं आया (${o.code})',
            '${Fmt.inr(o.advance!.amount)} advance from ${o.buyer?.business ?? o.code} not paid yet (${o.code})',
          ),
          action: const T('देखें', 'See'),
          route: '/order/${o.code}',
        ),
    if (k.toReceive > 0)
      TodayTask(
        kind: TaskKind.receive,
        title: T('${Fmt.inr(k.toReceive)} लेने हैं', '${Fmt.inr(k.toReceive)} to collect'),
        action: const T('याद दिलाएँ', 'Remind'),
        route: '/khata',
        tab: true,
      ),
    if (l.wageDue > l.overdue && l.wageDue > 0)
      TodayTask(
        kind: TaskKind.wagesDue,
        title: T('${Fmt.inr(l.wageDue - l.overdue)} मज़दूरी बनी है', '${Fmt.inr(l.wageDue - l.overdue)} in wages earned so far'),
        action: const T('देखें', 'See'),
        route: '/labour',
        tab: true,
      ),
    if (k.toPay > 0)
      TodayTask(
        kind: TaskKind.pay,
        title: T('${Fmt.inr(k.toPay)} देने हैं', '${Fmt.inr(k.toPay)} to pay'),
        action: const T('देखें', 'See'),
        route: '/khata',
        tab: true,
      ),
    for (final a in h.alerts)
      if (a.route != null && !_coveredAlerts.contains(a.kind))
        TodayTask(kind: TaskKind.alert, title: T(a.titleHi, a.title), action: const T('खोलें', 'Open'), route: a.route!, alertId: a.id),
  ];
}
