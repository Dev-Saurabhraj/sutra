import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../design/tokens.dart';

/// The shelves of the "everything" screen, in the order a maker's day runs.
enum FeatureGroup {
  daily(T('रोज़ का काम', 'Every day'), SutraColors.neel),
  money(T('पैसा', 'Money'), SutraColors.sindoor),
  selling(T('बेचना और ऑर्डर', 'Selling and orders'), SutraColors.haldiDeep),
  team(T('कारीगर और काम', 'Team and capacity'), SutraColors.neelDeep),
  tax(T('GST और काग़ज़', 'GST and paperwork'), SutraColors.sindoorDeep),
  growth(T('आगे बढ़ें', 'Grow'), SutraColors.neel),
  setup(T('मेरा ऐप', 'My app'), SutraColors.inkSoft);

  const FeatureGroup(this.title, this.color);
  final T title;
  final Color color;
}

/// Who is holding the phone and what kind of business it is: decides which features are offered.
class FeatureAudience {
  const FeatureAudience({this.helper = false, this.trader = false, this.gstRegistered = true, this.inCluster = false});
  final bool helper;
  final bool trader;
  final bool gstRegistered;
  final bool inCluster;
}

/// One thing the app can do, described the way a maker would ask for it: what it is for and how to do it in three steps.
class AppFeature {
  const AppFeature({
    required this.id,
    required this.group,
    required this.icon,
    required this.title,
    required this.what,
    required this.steps,
    required this.route,
    this.tab = false,
    this.ownerOnly = true,
    this.makerOnly = false,
    this.gstOnly = false,
    this.hideInCluster = false,
    this.keywords = '',
  });

  final String id;
  final FeatureGroup group;
  final IconData icon;
  final T title;

  /// One plain line: the problem it solves.
  final T what;
  final List<T> steps;
  final String route;

  /// A bottom-bar tab (switch to it) rather than a task that opens on top.
  final bool tab;

  /// Hidden in helper (munim) mode.
  final bool ownerOnly;
  final bool makerOnly;
  final bool gstOnly;
  final bool hideInCluster;

  /// Extra words people search with ("udhaar", "bill", "salary").
  final String keywords;

  bool offeredTo(FeatureAudience a) =>
      !(a.helper && ownerOnly) && !(a.trader && makerOnly) && !(gstOnly && !a.gstRegistered) && !(hideInCluster && a.inCluster);

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final hay = '${title.hi} ${title.en} ${what.hi} ${what.en} $keywords'.toLowerCase();
    return q.split(RegExp(r'\s+')).every(hay.contains);
  }
}

/// Every feature of the maker's app in one list. A new screen is offered to users by adding one entry here:
/// the "everything" screen, search, the how-to guides and the "new" marks all read from it.
abstract final class FeatureCatalog {
  static const all = <AppFeature>[
    AppFeature(
      id: 'voice',
      group: FeatureGroup.daily,
      icon: Icons.mic_rounded,
      title: T('बोलकर लिखें', 'Speak to record'),
      what: T('टाइप नहीं करना: बोलिए, Sutra बही में लिख देगा।', 'No typing: say it and Sutra writes it in the book.'),
      steps: [
        T('नीचे बीच का चरखा दबाएँ।', 'Tap the charkha in the middle of the bottom bar.'),
        T('बोलें: “आज 6 बने, 4 जयपुर भेजे”।', 'Say: “made 6 today, sent 4 to Jaipur”.'),
        T('पर्ची पढ़ें और “हाँ, लिखो” दबाएँ। स्टॉक, बिल और खाता अपने आप बदलेंगे।', 'Read the slip and tap “Yes, write”. Stock, bill and khata update by themselves.'),
      ],
      route: '/voice',
      tab: true,
      ownerOnly: false,
      keywords: 'mic bolna awaz voice charkha entry',
    ),
    AppFeature(
      id: 'bill',
      group: FeatureGroup.daily,
      icon: Icons.photo_camera_outlined,
      title: T('बिल की फ़ोटो', 'Snap a bill'),
      what: T('सप्लायर के बिल की फ़ोटो लें: माल, दाम और GST अपने आप चढ़ेंगे।', 'Photograph a supplier bill: goods, rates and GST are entered for you.'),
      steps: [
        T('बिल की साफ़ फ़ोटो लें या गैलरी से चुनें।', 'Take a clear photo of the bill, or pick one from the gallery.'),
        T('Sutra ने जो पढ़ा वह देखें; ग़लत हो तो वहीं ठीक करें।', 'Check what Sutra read; fix anything that is wrong.'),
        T('“सेव करें” दबाएँ: स्टॉक बढ़ेगा और देना खाते में आएगा।', 'Tap save: stock goes up and the amount to pay lands in khata.'),
      ],
      route: '/bill',
      keywords: 'photo camera kharid purchase supplier itc scan',
    ),
    AppFeature(
      id: 'goods',
      group: FeatureGroup.daily,
      icon: Icons.inventory_2_outlined,
      title: T('माल और स्टॉक', 'Goods and stock'),
      what: T('कितना कच्चा माल है, क्या बना, क्या बिका: एक धागे पर।', 'How much raw material, what was made, what was sold: on one thread.'),
      steps: [
        T('धागे पर जगह चुनें: सप्लायर, कच्चा माल, बनाना, तैयार या ग्राहक।', 'Pick a stop on the thread: supplier, raw, making, ready or client.'),
        T('किसी माल को दबाएँ: माल आया, बनाया, बेचा या गिनती।', 'Tap an item: stock in, made, sold or count.'),
        T('लाल निशान यानी माल कम है; वहीं से सप्लायर को WhatsApp करें।', 'A red mark means it is running low; reorder on WhatsApp from there.'),
      ],
      route: '/inventory',
      tab: true,
      ownerOnly: false,
      keywords: 'stock inventory maal kaccha raw ready becha sold bana made reorder supplier client grahak',
    ),
    AppFeature(
      id: 'brief',
      group: FeatureGroup.daily,
      icon: Icons.wb_twilight_rounded,
      title: T('सुबह का हिसाब', 'Morning summary'),
      what: T('हर सुबह 8 बजे: कल की बिक्री, किससे पैसे लेने हैं, क्या कम है, आज क्या करना है।', 'Every morning at 8: yesterday\'s sales, who owes you, what is low, what to do today.'),
      steps: [
        T('सुबह 8 बजे के बाद ऐप खोलें: “सुबह का हिसाब” अलर्ट मिलेगा।', 'Open the app after 8 AM: a “Morning summary” alert is waiting.'),
        T('“सुनें” दबाएँ: पूरा हिसाब बोलकर सुनाया जाएगा।', 'Tap “Listen” to hear the whole summary.'),
        T('किसी लाइन को दबाएँ तो वही काम खुलेगा; चाहें तो WhatsApp पर घर वालों को भेजें।', 'Tap a line to do that task; share it on WhatsApp with family if you like.'),
      ],
      route: '/brief',
      keywords: 'summary subah report daily roz hisab morning',
    ),
    AppFeature(
      id: 'purchase-plan',
      group: FeatureGroup.daily,
      icon: Icons.playlist_add_check_rounded,
      title: T('क्या मँगवाना है?', 'What should I order?'),
      what: T('जो माल ख़त्म होने वाला है, उसका ऑर्डर हर सप्लायर के लिए तैयार मिलता है।', 'An order is drafted for each supplier for everything about to run out.'),
      steps: [
        T('Sutra पिछले 28 दिन के इस्तेमाल से देखता है कि क्या कम पड़ेगा।', 'Sutra looks at the last 28 days of use to see what will run short.'),
        T('हर सप्लायर के कार्ड पर मात्रा देखें, चाहें तो बदलें।', 'Check the quantities on each supplier card, change them if needed.'),
        T('“WhatsApp पर ऑर्डर भेजें” दबाएँ: एक ही संदेश में पूरा ऑर्डर।', 'Tap “Send order on WhatsApp”: the whole order in one message.'),
      ],
      route: '/purchase-plan',
      makerOnly: true,
      keywords: 'order reorder mangwana supplier kharid purchase kam low stock',
    ),
    AppFeature(
      id: 'khata',
      group: FeatureGroup.money,
      icon: Icons.menu_book_outlined,
      title: T('खाता: लेना-देना', 'Khata: who owes what'),
      what: T('किससे पैसे लेने हैं, किसे देने हैं, और कौन देर कर रहा है।', 'Who owes you, whom you owe, and who is late.'),
      steps: [
        T('ऊपर लेना और देना की कुल रक़म दिखती है।', 'The totals to receive and to pay are on top.'),
        T('“याद दिलाएँ” दबाएँ: WhatsApp संदेश UPI लिंक के साथ तैयार मिलेगा।', 'Tap “Remind”: a WhatsApp message with a UPI link is ready to send.'),
        T('पैसा आ जाए तो “चुकता” दबाएँ।', 'When the money arrives, tap “Settle”.'),
      ],
      route: '/khata',
      tab: true,
      keywords: 'udhaar udhar baki payment lena dena reminder upi ledger bahi',
    ),
    AppFeature(
      id: 'profit',
      group: FeatureGroup.money,
      icon: Icons.savings_outlined,
      title: T('कितना कमाया?', 'How much did I make?'),
      what: T('महीने का असली मुनाफ़ा: बिक्री में से माल, मज़दूरी और किराया-बिजली जैसे ख़र्च घटाकर।', 'The month\'s real profit: sales minus material, wages and costs like rent and power.'),
      steps: [
        T('“ख़र्च लिखें” दबाएँ और किराया, बिजली, भाड़ा जैसे ख़र्च लिखें। या बोलें: “बिजली का 1200 दिया”।', 'Tap “Add a cost” for rent, power, freight. Or say: “paid 1200 for electricity”.'),
        T('बड़ा नंबर आपका इस महीने का मुनाफ़ा है; नीचे हर ₹100 का हिसाब।', 'The big number is this month\'s profit; below, where every ₹100 went.'),
        T('पिछले महीनों को ऊपर से चुनकर मिलाएँ।', 'Pick earlier months at the top to compare.'),
      ],
      route: '/profit',
      keywords: 'munafa profit kamai kharcha kharch expense rent kiraya bijli loss ghata',
    ),
    AppFeature(
      id: 'prices',
      group: FeatureGroup.money,
      icon: Icons.trending_up_rounded,
      title: T('माल के दाम', 'Material prices'),
      what: T('कोई सप्लायर दाम बढ़ाए तो तुरंत पता चले; सबसे सस्ता कौन है।', 'Know at once when a supplier raises a rate, and who is cheapest.'),
      steps: [
        T('हर बिल से दाम अपने आप लिखे जाते हैं।', 'Every bill records its rate by itself.'),
        T('यहाँ हर माल का अभी का दाम और पिछले दाम देखें।', 'See the current and earlier rates for each material here.'),
        T('5% से ज़्यादा बढ़े तो अलर्ट आएगा।', 'You get an alert when a rate rises by 5% or more.'),
      ],
      route: '/prices',
      keywords: 'rate daam mehnga sasta supplier compare',
    ),
    AppFeature(
      id: 'early-pay',
      group: FeatureGroup.money,
      icon: Icons.bolt_rounded,
      title: T('पैसा जल्दी पाएँ', 'Get paid early'),
      what: T('बड़े ख़रीदार का बिल अटका है? देखें किन बिलों पर पैसा पहले मिल सकता है।', 'A big buyer is slow to pay? See which invoices could be paid early.'),
      steps: [
        T('Sutra वे बिल चुनता है जो TReDS पर चल सकते हैं।', 'Sutra picks the invoices that qualify for TReDS.'),
        T('अंदाज़न कितना कटेगा, यह देखें।', 'See roughly what it would cost.'),
        T('दिए गए सरकारी प्लेटफ़ॉर्म के लिंक से आगे बढ़ें।', 'Continue on the official platforms linked there.'),
      ],
      route: '/early-pay',
      keywords: 'treds invoice finance loan discount jaldi paisa',
    ),
    AppFeature(
      id: 'orders',
      group: FeatureGroup.selling,
      icon: Icons.shopping_bag_outlined,
      title: T('ऑर्डर', 'Orders'),
      what: T('ख़रीदार की माँग आए तो सच्चा जवाब: कितना, कब तक दे पाएँगे।', 'When a buyer asks, an honest answer: how many, by when.'),
      steps: [
        T('नई माँग खोलें: Sutra बताएगा तारीख़ तक कितना बन सकता है।', 'Open a new request: Sutra shows how much can be ready by the date.'),
        T('दाम लागत से नीचे हो तो चेतावनी दिखेगी। मानें या मना करें।', 'A warning shows if the price is below cost. Accept or decline.'),
        T('माल भेजते समय “भेजा” दबाएँ: बिल अपने आप बनेगा।', 'Tap “Dispatch” when you send the goods: the bill is made for you.'),
      ],
      route: '/orders',
      keywords: 'order maang buyer kharidar dispatch bheja quote chat',
    ),
    AppFeature(
      id: 'catalog',
      group: FeatureGroup.selling,
      icon: Icons.auto_stories_outlined,
      title: T('मेरा कैटलॉग', 'My catalog'),
      what: T('अपने माल की फ़ोटो डालें ताकि बड़े ख़रीदार सीधे आपसे ख़रीदें।', 'Add photos of your goods so big buyers buy from you directly.'),
      steps: [
        T('माल चुनें और उसकी फ़ोटो लें।', 'Pick a product and take its photo.'),
        T('अपने शब्दों में बताएँ; Sutra ख़रीदार के लिए अंग्रेज़ी में लिखेगा।', 'Describe it in your words; Sutra writes it in English for buyers.'),
        T('दाम रखें (लागत से ऊपर) और “दिखाएँ” दबाएँ।', 'Set a price above cost and publish.'),
      ],
      route: '/catalog',
      keywords: 'photo product listing bazaar online dukan story publish',
    ),
    AppFeature(
      id: 'ondc',
      group: FeatureGroup.selling,
      icon: Icons.hub_outlined,
      title: T('ONDC पर बेचें', 'Sell on ONDC'),
      what: T('सरकारी ऑनलाइन बाज़ार के लिए आपका माल कितना तैयार है।', 'How ready your goods are for the government-backed online network.'),
      steps: [
        T('हर माल के आगे देखें क्या कमी है (फ़ोटो, HSN, दाम)।', 'See what each product still needs (photo, HSN, price).'),
        T('कमी पूरी करें।', 'Fill the gaps.'),
        T('तैयार कैटलॉग अपने सेलर ऐप को भेजें।', 'Send the ready catalog to your seller app.'),
      ],
      route: '/ondc',
      keywords: 'online network beckn ecommerce sell',
    ),
    AppFeature(
      id: 'team',
      group: FeatureGroup.team,
      icon: Icons.groups_2_outlined,
      title: T('कारीगर और मज़दूरी', 'Team and wages'),
      what: T('हाज़िरी, किसकी कितनी मज़दूरी बनी, पेशगी और कब देनी है।', 'Attendance, who has earned what, advances, and when to pay.'),
      steps: [
        T('चेहरा दबाकर आज की हाज़िरी लगाएँ: पूरा, आधा या छुट्टी।', 'Tap a face to mark today: full, half or absent.'),
        T('“दें” दबाएँ: पेशगी क़ानून के हिसाब से अपने आप कटेगी।', 'Tap “Pay”: the advance is adjusted lawfully for you.'),
        T('पर्ची WhatsApp पर कारीगर को भेजें।', 'Send the wage slip to the worker on WhatsApp.'),
      ],
      route: '/labour',
      tab: true,
      keywords: 'labour karigar mazdoori wages salary hajiri attendance peshgi advance worker slip',
    ),
    AppFeature(
      id: 'capacity',
      group: FeatureGroup.team,
      icon: Icons.event_busy_outlined,
      title: T('छुट्टी के दिन', 'Days off'),
      what: T('त्योहार, शादी या बिजली कटौती लिखें ताकि ख़रीदार से झूठा वादा न हो।', 'Mark festivals, weddings or power cuts so you never over-promise.'),
      steps: [
        T('कैलेंडर पर दिन चुनें।', 'Pick the days on the calendar.'),
        T('कारण चुनें और कितनी मशीनें बंद रहेंगी।', 'Choose the reason and how many machines stop.'),
        T('जो ऑर्डर देर होंगे, Sutra तुरंत बताएगा।', 'Sutra tells you at once which orders would be late.'),
      ],
      route: '/capacity',
      makerOnly: true,
      keywords: 'holiday chhutti festival tyohar shaadi bijli calendar machine',
    ),
    AppFeature(
      id: 'gst',
      group: FeatureGroup.tax,
      icon: Icons.receipt_long_outlined,
      title: T('GST का हिसाब', 'GST summary'),
      what: T('इस महीने कितना टैक्स बनता है और CA के लिए तैयार फ़ाइल।', 'What tax this month comes to, and a ready file for your CA.'),
      steps: [
        T('महीना या तिमाही चुनें।', 'Choose the month or quarter.'),
        T('“ठीक करें” की सूची देखें: ग़लत GSTIN, छूटा HSN।', 'Check the “to fix” list: wrong GSTIN, missing HSN.'),
        T('CSV या GSTR-1 फ़ाइल CA को भेजें। भरना CA का काम है।', 'Share the CSV or GSTR-1 file with your CA, who files it.'),
      ],
      route: '/gst',
      keywords: 'tax gstr return itc invoice bill ca export',
    ),
    AppFeature(
      id: '2b',
      group: FeatureGroup.tax,
      icon: Icons.fact_check_outlined,
      title: T('ITC मिलान (2B)', 'ITC check (2B)'),
      what: T('किन ख़रीद बिलों का टैक्स वापस मिलेगा और किनका अटक सकता है।', 'Which purchase bills will give tax credit, and which may not.'),
      steps: [
        T('GST पोर्टल से GSTR-2B फ़ाइल डाउनलोड करें।', 'Download the GSTR-2B file from the GST portal.'),
        T('वह फ़ाइल यहाँ चुनें।', 'Pick that file here.'),
        T('जिस सप्लायर ने बिल नहीं भरा, उसे याद दिलाएँ।', 'Remind any supplier who has not filed your bill.'),
      ],
      route: '/gst/2b',
      gstOnly: true,
      keywords: 'gstr2b reconcile itc credit supplier',
    ),
    AppFeature(
      id: 'schemes',
      group: FeatureGroup.growth,
      icon: Icons.account_balance_outlined,
      title: T('सरकारी योजनाएँ', 'Government schemes'),
      what: T('कौन-सी योजना आपके काम की हो सकती है, सरकारी लिंक के साथ।', 'Schemes you may qualify for, with the official links.'),
      steps: [
        T('Sutra आपके कारोबार से मिलती योजनाएँ दिखाता है।', 'Sutra lists schemes that fit your business.'),
        T('हर योजना के नीचे पढ़ें: क्यों मिल सकती है।', 'Read under each one why you may qualify.'),
        T('सरकारी साइट खोलकर आवेदन करें।', 'Open the official site to apply.'),
      ],
      route: '/schemes',
      keywords: 'yojana loan subsidy udyam vishwakarma mudra sarkari',
    ),
    AppFeature(
      id: 'clusters',
      group: FeatureGroup.growth,
      icon: Icons.diversity_3_outlined,
      title: T('समूह से जुड़ें', 'Join a cluster'),
      what: T('अपने इलाक़े के समूह से जुड़ें: बड़े ऑर्डर बँटकर मिलते हैं, माल साथ ख़रीदने से सस्ता।', 'Join your local cluster: share big orders and buy material together for less.'),
      steps: [
        T('अपने पास के समूह देखें।', 'See the clusters near you.'),
        T('“जुड़ना है” दबाएँ।', 'Tap “Ask to join”.'),
        T('समूह के सचिव के मानते ही आप जुड़ जाएँगे।', 'You are in as soon as the secretary approves.'),
      ],
      route: '/clusters',
      hideInCluster: true,
      keywords: 'samuh cooperative fpo group society',
    ),
    AppFeature(
      id: 'profile',
      group: FeatureGroup.setup,
      icon: Icons.person_outline_rounded,
      title: T('मेरी जानकारी और सेटिंग', 'My details and settings'),
      what: T('भाषा, मुनीम मोड, CA को पहुँच, डेटा डाउनलोड और लॉगआउट।', 'Language, helper mode, CA access, data download and log out.'),
      steps: [
        T('भाषा बदलें: हिंदी या English।', 'Switch language: Hindi or English.'),
        T('मुनीम मोड: फ़ोन किसी और को दें, पैसे छिपे रहेंगे।', 'Helper mode: hand over the phone, money stays hidden.'),
        T('CA का फ़ोन नंबर डालें ताकि वे आपका GST देख सकें।', 'Add your CA\'s phone number so they can see your GST.'),
      ],
      route: '/profile',
      tab: true,
      keywords: 'language bhasha munim helper pin ca logout privacy delete account settings',
    ),
  ];

  static AppFeature? byId(String id) {
    for (final f in all) {
      if (f.id == id) return f;
    }
    return null;
  }

  static List<AppFeature> offered(FeatureAudience a, {String query = ''}) => [for (final f in all) if (f.offeredTo(a) && f.matches(query)) f];

  /// The first things a new maker should try, in order.
  static const starter = ['voice', 'goods', 'bill', 'khata', 'profit'];
}
