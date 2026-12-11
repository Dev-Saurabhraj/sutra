import '../../alerts/domain/alert_models.dart';
import '../../auth/domain/me.dart';
import '../../stock/domain/stock_models.dart';

class Bilingual {
  const Bilingual(this.hi, this.en);
  final String hi;
  final String en;

  factory Bilingual.fromJson(Map<String, dynamic> j) => Bilingual(j['hi'] as String, j['en'] as String);
}

class HomeKpis {
  const HomeKpis({required this.sales30d, required this.invoices30d, required this.stockValue, required this.toReceive, required this.toPay, required this.openOrders, required this.newRequests});

  final double sales30d;
  final int invoices30d;
  final double stockValue;
  final double toReceive;
  final double toPay;
  final int openOrders;
  final int newRequests;

  factory HomeKpis.fromJson(Map<String, dynamic> j) => HomeKpis(
        sales30d: (j['sales30d'] as num).toDouble(),
        invoices30d: (j['invoices30d'] as num).toInt(),
        stockValue: (j['stockValue'] as num).toDouble(),
        toReceive: (j['toReceive'] as num).toDouble(),
        toPay: (j['toPay'] as num).toDouble(),
        openOrders: (j['openOrders'] as num).toInt(),
        newRequests: (j['newRequests'] as num).toInt(),
      );
}

/// Counts for the five stations of the goods thread.
class HomeFlow {
  const HomeFlow({required this.isTrader, required this.suppliers, required this.rawItems, required this.rawLow, required this.making, required this.readyUnits, required this.clients});

  final bool isTrader;
  final int suppliers;
  final int rawItems;
  final int rawLow;
  final double making;
  final int readyUnits;
  final int clients;

  factory HomeFlow.fromJson(Map<String, dynamic> j) => HomeFlow(
        isTrader: j['kind'] == 'TRADER',
        suppliers: (j['suppliers'] as num).toInt(),
        rawItems: (j['rawItems'] as num).toInt(),
        rawLow: (j['rawLow'] as num).toInt(),
        making: (j['making'] as num).toDouble(),
        readyUnits: (j['readyUnits'] as num).toInt(),
        clients: (j['clients'] as num).toInt(),
      );
}

class HomeLabour {
  const HomeLabour({required this.workers, required this.presentToday, required this.wageDue, required this.overdue, required this.advancePending});

  final int workers;
  final int presentToday;
  final double wageDue;
  final double overdue;
  final double advancePending;

  factory HomeLabour.fromJson(Map<String, dynamic> j) => HomeLabour(
        workers: (j['workers'] as num).toInt(),
        presentToday: (j['presentToday'] as num).toInt(),
        wageDue: (j['wageDue'] as num).toDouble(),
        overdue: (j['overdue'] as num).toDouble(),
        advancePending: (j['advancePending'] as num).toDouble(),
      );
}

/// This month's GST in one line: what goes to the government and how many things need fixing.
class HomeGst {
  const HomeGst({required this.scheme, required this.period, required this.due, required this.itc, required this.issues});

  final String scheme;
  final String period;
  final double due;
  final double itc;
  final int issues;

  bool get registered => scheme != 'UNREGISTERED';

  factory HomeGst.fromJson(Map<String, dynamic> j) => HomeGst(
        scheme: j['scheme'] as String,
        period: j['period'] as String,
        due: (j['due'] as num).toDouble(),
        itc: (j['itc'] as num).toDouble(),
        issues: (j['issues'] as num).toInt(),
      );
}

/// This month's profit so far (K3).
class HomeProfit {
  const HomeProfit({required this.month, required this.profit, required this.marginPct, required this.change});
  final String month;
  final double profit;
  final double? marginPct;
  final double? change;

  factory HomeProfit.fromJson(Map<String, dynamic> j) => HomeProfit(
        month: j['month'] as String,
        profit: (j['profit'] as num).toDouble(),
        marginPct: (j['marginPct'] as num?)?.toDouble(),
        change: (j['change'] as num?)?.toDouble(),
      );
}

class HomeSummary {
  const HomeSummary({required this.producer, required this.greeting, required this.spoken, required this.alerts, required this.kpis, required this.flow, required this.labour, required this.gst, required this.materials, this.profit});

  final ProducerProfile producer;
  final Bilingual greeting;
  final Bilingual spoken;
  final List<AlertItem> alerts;
  final HomeKpis kpis;
  final HomeFlow flow;
  final HomeLabour labour;
  final HomeGst gst;
  final List<MaterialHealth> materials;
  final HomeProfit? profit;

  factory HomeSummary.fromJson(Map<String, dynamic> j) => HomeSummary(
        producer: ProducerProfile.fromJson(j['producer'] as Map<String, dynamic>),
        greeting: Bilingual.fromJson(j['greeting'] as Map<String, dynamic>),
        spoken: Bilingual.fromJson(j['spoken'] as Map<String, dynamic>),
        alerts: (j['alerts'] as List).map((e) => AlertItem.fromJson(e as Map<String, dynamic>)).toList(),
        kpis: HomeKpis.fromJson(j['kpis'] as Map<String, dynamic>),
        flow: HomeFlow.fromJson(j['flow'] as Map<String, dynamic>),
        labour: HomeLabour.fromJson(j['labour'] as Map<String, dynamic>),
        gst: HomeGst.fromJson(j['gst'] as Map<String, dynamic>),
        materials: (j['materials'] as List).map((e) => MaterialHealth.fromJson(e as Map<String, dynamic>)).toList(),
        profit: j['profit'] == null ? null : HomeProfit.fromJson(j['profit'] as Map<String, dynamic>),
      );
}

abstract interface class HomeRepository {
  Future<HomeSummary> today();
}
