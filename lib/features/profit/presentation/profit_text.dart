import '../../../core/l10n/app_strings.dart';

abstract final class ProfitText {
  static const title = T('कितना कमाया?', 'How much did I make?');
  static const profit = T('मुनाफ़ा', 'Profit');
  static const loss = T('घाटा', 'Loss');
  static const soFar = T('अब तक', 'so far');
  static const sales = T('बिक्री', 'Sales');
  static const material = T('बिके माल में लगा कच्चा माल', 'Material in what you sold');
  static const materialTrader = T('ख़रीदा माल', 'Goods bought');
  static const wages = T('मज़दूरी', 'Wages');
  static const costs = T('ख़र्च', 'Running costs');
  static const keep = T('आपके पास बचा', 'You keep');
  static const ofEvery100 = T('हर ₹100 की बिक्री में', 'of every ₹100 of sales');
  static const vsLast = T('पिछले महीने से', 'vs last month');
  static const bought = T('इस महीने कच्चा माल ख़रीदा', 'Material bought this month');
  static const boughtNote = T('यह स्टॉक में है, घाटा नहीं। बिकने पर गिना जाएगा।', 'It sits in stock, not a loss. It is counted when sold.');
  static const addExpense = T('ख़र्च लिखें', 'Add a cost');
  static const expenses = T('इस महीने के ख़र्च', "This month's costs");
  static const noExpenses = T('अभी कोई ख़र्च नहीं लिखा। किराया, बिजली, भाड़ा लिखें तो मुनाफ़ा सही दिखेगा।', 'No costs yet. Add rent, electricity and transport so the profit is real.');
  static const voiceTip = T('बोलकर भी लिख सकते हैं: “बिजली का 1200 दिया”', 'You can also say it: “paid 1200 for electricity”');
  static const what = T('किस चीज़ का ख़र्च?', 'What was it for?');
  static const amount = T('कितने रुपये?', 'How much?');
  static const note = T('नोट (चाहें तो)', 'Note (optional)');
  static const when = T('कब दिया', 'Paid on');
  static const today = T('आज', 'Today');
  static const yesterday = T('कल', 'Yesterday');
  static const save = T('लिख लो', 'Save');
  static const saved = T('ख़र्च लिख लिया', 'Cost saved');
  static const removed = T('ख़र्च हटाया', 'Cost removed');
  static const undo = T('वापस', 'Undo');
  static const howCounted = T('मुनाफ़ा = बिक्री − बिके माल का कच्चा माल − मज़दूरी − ख़र्च। GST इसमें नहीं गिना जाता।',
      'Profit = sales − material in goods sold − wages − running costs. GST is not counted.');
  static const byVoice = T('बोलकर', 'by voice');
}
