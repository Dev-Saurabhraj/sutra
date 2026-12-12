import '../../../core/l10n/app_strings.dart';

abstract final class GuideText {
  static const navAll = T('सब काम', 'All');
  static const title = T('Sutra से क्या-क्या होता है?', 'What can Sutra do?');
  static const search = T('खोजें: उधार, बिल, मज़दूरी…', 'Search: khata, bill, wages…');
  static const nothing = T('इस नाम का कुछ नहीं मिला', 'Nothing matches that');
  static const isNew = T('नया', 'New');
  static const howTo = T('कैसे करें?', 'How does it work?');
  static const open = T('खोलें', 'Open');
  static const tryIt = T('अभी करके देखें', 'Try it now');
  static const tried = T('आज़माए', 'tried');
  static const replayTour = T('ऐप का परिचय दोबारा देखें', 'See the introduction again');

  // welcome tour
  static const skip = T('छोड़ें', 'Skip');
  static const next = T('आगे', 'Next');
  static const start = T('शुरू करें', 'Start');
  static const tour1 = T('बस बोलिए', 'Just say it');
  static const tour1Body = T('नीचे बीच का चरखा दबाएँ और बोलें “आज 6 बने, 4 बेचे”। Sutra बही में लिख देगा।', 'Tap the charkha at the bottom and say “made 6, sold 4”. Sutra writes it in your book.');
  static const tour2 = T('बिल की फ़ोटो लीजिए', 'Photograph the bill');
  static const tour2Body = T('सप्लायर का बिल आए तो फ़ोटो लें। माल, दाम और GST अपने आप चढ़ जाएँगे।', 'When a supplier bill arrives, take a photo. Goods, rates and GST are entered for you.');
  static const tour3 = T('आपकी AI टीम', 'Your AI team');
  static const tour3Body = T('WhatsApp पर ऑर्डर आए तो Sutra की टीम सब संभालती है: पढ़ना, दाम, मोलभाव, माल, एडवांस। घर के पन्ने पर सबसे ऊपर उन्हें काम करते देखें; आपको बस हाँ कहनी है।', 'When an order comes on WhatsApp, Sutra’s team handles it: reading, pricing, bargaining, materials, the advance. Watch them work at the top of home; you only say yes.');
  static const tour4 = T('सब काम एक जगह', 'Everything in one place');
  static const tour4Body = T('नीचे “सब काम” दबाएँ। हर काम के आगे “?” है: तीन क़दम में सीखें, चाहें तो सुनें।', 'Tap “All” at the bottom. Every feature has a “?”: learn it in three steps, or listen.');

  // getting started
  static const starter = T('पहले ये 5 काम सीखें', 'Learn these 5 first');
  static const starterSub = T('हर एक में एक मिनट लगेगा', 'About a minute each');
  static const starterDone = T('शाबाश! आपने मुख्य काम सीख लिए।', 'Well done! You know the basics.');
  static const hide = T('हटाएँ', 'Hide');
}
