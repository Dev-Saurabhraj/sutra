import '../../../core/l10n/app_strings.dart';

/// Home is read at a glance: labels are one to three words. The longer `...Say` phrases are what TalkBack reads
/// for a button whose visible label is short.
abstract final class HomeText {
  static const todo = T('आज के काम', 'Today');
  static const allClear = T('सब ठीक है', 'All clear');
  static const allClearStamp = T('ठीक', 'OK');
  static const more = T('और देखें', 'Show more');
  static const less = T('कम दिखाएँ', 'Show less');

  static const sold = T('बेचा', 'Sold');
  static const made = T('बनाया', 'Made');
  static const stockIn = T('माल आया', 'Stock in');
  static const rollCall = T('हाज़िरी', 'Roll call');
  static const khata = T('खाता', 'Khata');
  static const soldSay = T('बिक्री लिखें', 'Record a sale');
  static const madeSay = T('बना माल लिखें', 'Record what you made');
  static const stockInSay = T('आया माल लिखें', 'Record stock that came in');
  static const expenseSay = T('ख़र्च लिखें', 'Record a cost');
  static const khataSay = T('खाता खोलें', 'Open the khata');
  static const rollCallSay = T('हाज़िरी लगाएँ', 'Take the roll call');
  static const pickSold = T('क्या बेचा?', 'What did you sell?');
  static const pickMade = T('क्या बनाया?', 'What did you make?');
  static const pickStockIn = T('कौन-सा माल आया?', 'Which material came in?');
  static const nothingToPick = T('पहले “माल” में जाकर जोड़ें', 'Add it under “Goods” first');
  static const inStock = T('स्टॉक में', 'in stock');

  static const business = T('मेरा कारोबार', 'My business');
  static const money = T('लेना', 'To receive');
  static const toPay = T('देना', 'To pay');
  static const goods = T('तैयार माल', 'Ready goods');
  static const team = T('आज हाज़िर', 'Present today');
  static const addTeam = T('कारीगर', 'Workers');
  static const orders = T('नई माँग', 'New orders');
  static const gstDue = T('GST देना', 'GST to pay');
  static const monthProfit = T('इस महीने मुनाफ़ा', 'Profit this month');
  static const monthLoss = T('इस महीने घाटा', 'Loss this month');
  static const expense = T('ख़र्च', 'Cost');
  static const everything = T('सब काम देखें', 'See everything');

  // the two everyday hero buttons
  static const speakTitle = T('बोलिए', 'Speak');
  static const speakSay = T('बोलकर लिखें', 'Speak to record');
  static const billPhoto = T('बिल फ़ोटो', 'Bill photo');
  static const billSay = T('बिल की फ़ोटो लें', 'Take a bill photo');
  static const hear = T('सुनें: आज का हाल', 'Listen to today');
  static const listen = T('सुनें', 'Listen');

  // Sutra's AI desk: the order agents at work
  static const deskTitle = T('Sutra का AI दफ़्तर', 'Sutra’s AI desk');
  static const deskEmpty = T('WhatsApp ऑर्डर यहाँ आएँगे', 'WhatsApp orders show here');
  static const deskAll = T('सारे ऑर्डर', 'All orders');
  static const deskNeedsYou = T('हाँ चाहिए', 'need your OK');
  static String deskRunning(int n, bool hindi) => hindi ? '$n चालू' : '$n live';
  static const deskHaggling = T('मोलभाव जारी', 'Bargaining');
  static const deskPaidClosed = T('पैसा मिला · पूरा', 'Paid · closed');
  static const deskNoDeal = T('सौदा नहीं हुआ', 'No deal');
  static const deskClosed = T('पूरा हुआ', 'Closed');
  static const deskStopped = T('रुका · खोलकर देखें', 'Stopped · open it');
  static const deskDealReady = T('सौदा तैयार · हाँ करें', 'Deal ready · OK it');
  static String deskAdvanceAsked(String amount, bool hindi) => hindi ? '$amount एडवांस बाकी' : '$amount advance due';
  static String deskAdvanceClaimed(String amount, bool hindi) => hindi ? '$amount एडवांस आया? UPI देखें' : '$amount advance sent? Check UPI';
}
