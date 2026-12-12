import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../domain/agent_desk.dart';

/// The AI team card's words. Short: the card is read at a glance, often on a projector.
abstract final class AgentText {
  static const title = T('Sutra की AI टीम', 'Sutra’s AI team');
  static String live(int n, bool hindi) => hindi ? '$n चालू' : '$n live';
  static const idle = T('WhatsApp पर ऑर्डर आते ही टीम काम शुरू करेगी', 'The team starts the moment a WhatsApp order comes in');
  static const working = T('काम चल रहा है', 'Working');
  static const ai = T('AI', 'AI');
  static const rules = T('नियम', 'rules');
  static const aiSay = T('AI ने पढ़ा', 'read by AI');
  static const rulesSay = T('नियम से', 'by the rules');
  static const allOrders = T('सारे ऑर्डर', 'All orders');
  static String needsYouCount(int n, bool hindi) => hindi ? '$n में आपकी हाँ चाहिए' : '$n need your OK';
  static const dealReady = T('सौदा तैयार · देखें और हाँ करें', 'Deal ready · review and OK');

  static String orderLine(DeskFocus f, AppStrings s) =>
      [f.buyer, '${f.qty} ${s.pick(f.productHi, f.product)}'].whereType<String>().join(' · ');

  /// The order's journey, one word a stop.
  static const journey = [
    T('पढ़ा', 'Read'),
    T('मोलभाव', 'Bargain'),
    T('आपकी हाँ', 'Your OK'),
    T('एडवांस', 'Advance'),
    T('बनना', 'Making'),
    T('पैसा', 'Paid'),
  ];

  /// What the agents wait for, when it is not the owner.
  static T? waitingFor(String? stage) => switch (stage) {
        'NEGOTIATION' => const T('ख़रीदार के जवाब का इंतज़ार', 'Waiting for the buyer'),
        'ADVANCE' => const T('एडवांस का इंतज़ार', 'Waiting for the advance'),
        'PRODUCTION' => const T('माल बनने का इंतज़ार', 'Waiting for production'),
        'DISPATCH' => const T('भेजने का इंतज़ार', 'Waiting for dispatch'),
        'PAYMENT' => const T('भुगतान का इंतज़ार', 'Waiting for payment'),
        _ => null,
      };

  static T ended(DeskEnd e) => switch (e) {
        DeskEnd.closed => const T('हिसाब बंद', 'CLOSED'),
        DeskEnd.noDeal => const T('सौदा नहीं', 'NO DEAL'),
        DeskEnd.failed => const T('रुका', 'STOPPED'),
      };

  static T agent(AgentRole r) => switch (r) {
        AgentRole.orchestrator => const T('संचालक', 'Orchestrator'),
        AgentRole.sales => const T('बिक्री', 'Sales'),
        AgentRole.production => const T('उत्पादन', 'Production'),
        AgentRole.inventory => const T('स्टोर', 'Inventory'),
        AgentRole.finance => const T('हिसाब', 'Finance'),
      };

  static IconData icon(AgentRole r) => switch (r) {
        AgentRole.orchestrator => Icons.hub_rounded,
        AgentRole.sales => Icons.forum_rounded,
        AgentRole.production => Icons.precision_manufacturing_rounded,
        AgentRole.inventory => Icons.inventory_2_rounded,
        AgentRole.finance => Icons.currency_rupee_rounded,
      };

  /// A journal step in the owner's words. Unknown steps show as written, so a new step is never hidden.
  static String step(String action, AppStrings s) {
    final t = _steps[action];
    return t == null ? action : s.tr(t);
  }

  static const _steps = {
    'new WhatsApp': T('नया WhatsApp आया', 'New WhatsApp in'),
    'read WhatsApp': T('ऑर्डर पढ़ा', 'Read the order'),
    'opened order': T('ऑर्डर और प्रोफ़ॉर्मा बनाया', 'Opened order + proforma'),
    'could not open order': T('ऑर्डर नहीं बन पाया', 'Could not open the order'),
    'planned production': T('मशीनों पर योजना बनाई', 'Planned on own machines'),
    'asked cluster': T('क्लस्टर से ख़ाली मशीनें पूछीं', 'Asked the cluster for free machines'),
    'checked materials': T('कच्चा माल जाँचा', 'Checked materials'),
    'checked price': T('लागत और मुनाफ़ा जाँचा', 'Checked cost and margin'),
    'priced options': T('दो दाम तय किए', 'Priced two options'),
    'offered deal': T('ख़रीदार को दाम भेजे', 'Sent offers to the buyer'),
    'read reply': T('ख़रीदार का जवाब पढ़ा', 'Read the buyer’s reply'),
    'countered': T('मोलभाव: नया दाम भेजा', 'Bargained: new offer'),
    'deal agreed': T('सौदा पक्का', 'Deal agreed'),
    'walked away': T('न्यूनतम से नीचे, सौदा छोड़ा', 'Below the floor: walked away'),
    'asked owner': T('आपसे हाँ पूछी', 'Asked you to OK it'),
    'whatsapp → buyer': T('ख़रीदार को WhatsApp भेजा', 'WhatsApp sent to the buyer'),
    'shared work': T('साथी कारीगरों को काम भेजा', 'Sent partners their work'),
    'purchase order sent': T('सप्लायर को माल का ऑर्डर भेजा', 'Ordered materials'),
    'asked advance': T('एडवांस का UPI लिंक भेजा', 'Sent the advance UPI link'),
    'no advance': T('बिना एडवांस काम शुरू', 'Started without an advance'),
    'advance claimed': T('ख़रीदार: एडवांस भेजा · आप जाँचें', 'Buyer says advance paid · check'),
    'refused UTR': T('पुराना UTR लौटाया', 'Refused a reused UTR'),
    'reminded advance': T('एडवांस की याद दिलाई', 'Reminded about the advance'),
    'production on': T('काम शुरू', 'Production started'),
    'floor update': T('काम आगे बढ़ा', 'Production moved on'),
    'ready to ship': T('माल तैयार · भेजिए', 'Ready to ship'),
    'invoiced': T('टैक्स बिल बनाया', 'Tax invoice made'),
    'e-way bill': T('ई-वे बिल जाँचा', 'E-way bill checked'),
    'payment claimed': T('ख़रीदार: पैसा भेजा · आप जाँचें', 'Buyer says paid · check'),
    'delivered': T('माल पहुँचा', 'Delivered'),
    'books closed': T('हिसाब बंद', 'Books closed'),
    'order closed': T('ऑर्डर पूरा', 'Order closed'),
    'closed': T('आपने मना किया', 'You declined'),
    'failed': T('रुका · ऑर्डर देखें', 'Stopped · check the order'),
  };
}
