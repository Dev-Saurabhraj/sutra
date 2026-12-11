import '../../../core/l10n/app_strings.dart';

abstract final class HomeText {
  static const todo = T('आज क्या करना है?', 'What needs doing today?');
  static const allClear = T('सब ठीक है। आज कुछ बाकी नहीं।', 'All clear. Nothing is waiting today.');
  static const allClearStamp = T('ठीक', 'OK');
  static const more = T('और देखें', 'Show more');
  static const less = T('कम दिखाएँ', 'Show less');

  static const quick = T('जल्दी लिखें', 'Record quickly');
  static const speak = T('बोलकर', 'Speak');
  static const billPhoto = T('बिल फ़ोटो', 'Bill photo');
  static const sold = T('बेचा', 'Sold');
  static const made = T('बनाया', 'Made');
  static const stockIn = T('माल आया', 'Stock in');
  static const rollCall = T('हाज़िरी', 'Roll call');
  static const khata = T('खाता', 'Khata');
  static const pickSold = T('क्या बेचा?', 'What did you sell?');
  static const pickMade = T('क्या बनाया?', 'What did you make?');
  static const pickStockIn = T('कौन-सा माल आया?', 'Which material came in?');
  static const nothingToPick = T('पहले “माल” में जाकर जोड़ें', 'Add it under “Goods” first');
  static const inStock = T('स्टॉक में', 'in stock');

  static const business = T('मेरा कारोबार', 'My business');
  static const money = T('लेना', 'To receive');
  static const toPay = T('देना', 'To pay');
  static const goods = T('तैयार माल', 'Ready goods');
  static const rawLow = T('कच्चा माल कम', 'raw running low');
  static const stockOk = T('स्टॉक ठीक है', 'Stock is fine');
  static const team = T('आज हाज़िर', 'Present today');
  static const wagesDue = T('मज़दूरी', 'Wages');
  static const addTeam = T('कारीगर जोड़ें', 'Add your workers');
  static const orders = T('नई माँग', 'New requests');
  static const running = T('चल रहे', 'in progress');
  static const thisMonth = T('इस महीने', 'This month');
  static const gstDue = T('GST देना', 'GST to pay');
  static const monthProfit = T('इस महीने मुनाफ़ा', 'Profit this month');
  static const monthLoss = T('इस महीने घाटा', 'Loss this month');
  static const expense = T('ख़र्च', 'Cost');
  static const everything = T('सब काम देखें', 'See everything Sutra does');

  // the two everyday hero buttons
  static const speakTitle = T('बोलिए', 'Speak');
  static const speakHint = T('“आज 6 साड़ी बनी, 4 भेजी”', '“Made 6 sarees, sent 4”');
  static const billHint = T('माल और GST अपने आप', 'Stock and GST, done');

  // Sutra's AI desk: the order agents at work
  static const deskTitle = T('Sutra का AI दफ़्तर', 'Sutra’s AI desk');
  static const deskSub = T('WhatsApp ऑर्डर: प्लान, दाम, मोलभाव, अपने आप', 'WhatsApp orders: planned, priced and bargained for you');
  static const deskEmpty = T(
    'कोई ख़रीदार WhatsApp पर ऑर्डर भेजे, तो Sutra के एजेंट लूम, माल और दाम देखकर जवाब देंगे, और मोलभाव भी करेंगे। आप बस मंज़ूर करें।',
    'When a buyer orders on WhatsApp, Sutra’s agents check looms, stock and price, reply, and even bargain. You just approve.',
  );
  static const deskAll = T('सारे ऑर्डर', 'All orders');
  static const deskNeedsYou = T('आपकी हाँ चाहिए', 'Needs your OK');
  static String deskRunning(int n, bool hindi) => hindi ? '$n पर काम जारी' : '$n live';
  static const deskHaggling = T('ख़रीदार से मोलभाव चल रहा है', 'Bargaining with the buyer');
  static const deskDealReady = T('सौदा तैयार है, आपकी हाँ चाहिए', 'Deal ready · needs your OK');
  static String deskAdvanceAsked(String amount, bool hindi) => hindi ? '$amount एडवांस माँगा · अभी नहीं आया' : 'Advance $amount asked · not paid yet';
  static String deskAdvanceClaimed(String amount, bool hindi) =>
      hindi ? 'ख़रीदार कहता है $amount एडवांस भेजा · UPI देखें' : 'Buyer says $amount advance paid · check your UPI';
}
