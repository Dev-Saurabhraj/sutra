import '../../../core/l10n/app_strings.dart';

/// Home is read at a glance: labels are one to three words. The longer `...Say` phrases are what TalkBack reads
/// for a button whose visible label is short. The AI team card keeps its own words (`AgentText`).
abstract final class HomeText {
  static const todo = T('आज के काम', 'Today');
  static const allClear = T('सब ठीक है', 'All clear');
  static const allClearStamp = T('ठीक', 'OK');
  static const more = T('और देखें', 'Show more');
  static const less = T('कम दिखाएँ', 'Show less');

  // the row at the foot of home
  static const speakTitle = T('बोलिए', 'Speak');
  static const speakSay = T('बोलकर लिखें', 'Speak to record');
  static const billPhoto = T('बिल फ़ोटो', 'Bill photo');
  static const billSay = T('बिल की फ़ोटो लें', 'Take a bill photo');
  static const all = T('सब काम', 'All');
  static const everything = T('सब काम देखें', 'See everything');
  static const hear = T('सुनें: आज का हाल', 'Listen to today');
  static const listen = T('सुनें', 'Listen');
}
