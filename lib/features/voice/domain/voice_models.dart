/// One of the owner's products or materials, offered when Sutra is not sure which item was meant.
class PickOption {
  const PickOption({required this.id, required this.name, required this.nameHi});
  final String id;
  final String name;
  final String nameHi;

  factory PickOption.fromJson(Map<String, dynamic> j) => PickOption(id: j['id'] as String, name: j['name'] as String, nameHi: j['nameHi'] as String);
}

class VoiceActionView {
  const VoiceActionView({
    required this.kind,
    required this.label,
    required this.labelHi,
    this.effect,
    this.effectHi,
    this.warning,
    this.warningHi,
    this.blockedEn,
    this.blockedHi,
    this.index = 0,
    this.guessed = false,
    this.selectedId = '',
    this.options = const [],
  });

  final String kind;
  final String label;
  final String labelHi;
  final String? effect;
  final String? effectHi;
  final String? warning;
  final String? warningHi;
  final String? blockedEn;
  final String? blockedHi;

  /// Position in the entry, for choosing its item.
  final int index;

  /// The item was not clearly named: the owner must choose it before saving.
  final bool guessed;

  /// The item Sutra has now (its best guess when [guessed]).
  final String selectedId;

  /// The items to choose from (empty when there is nothing to choose).
  final List<PickOption> options;

  bool get blocked => blockedEn != null;
  bool get canPick => options.isNotEmpty;

  factory VoiceActionView.fromJson(Map<String, dynamic> j) {
    final blocked = j['blocked'] as Map<String, dynamic>?;
    final pick = j['pick'] as Map<String, dynamic>?;
    final field = pick?['field'] as String?;
    return VoiceActionView(
      kind: j['kind'] as String,
      label: j['label'] as String,
      labelHi: j['labelHi'] as String,
      effect: j['effect'] as String?,
      effectHi: j['effectHi'] as String?,
      warning: j['warning'] as String?,
      warningHi: j['warningHi'] as String?,
      blockedEn: blocked?['en'] as String?,
      blockedHi: blocked?['hi'] as String?,
      index: (j['index'] as num?)?.toInt() ?? 0,
      guessed: j['guessed'] == true,
      selectedId: (field == null ? null : j[field] as String?) ?? '',
      options: [for (final o in (pick?['options'] as List?) ?? const []) PickOption.fromJson(o as Map<String, dynamic>)],
    );
  }
}

class VoicePreview {
  const VoicePreview({required this.entryId, required this.transcript, required this.replyHi, required this.parser, required this.canSave, required this.actions});

  final String entryId;
  final String transcript;
  final String replyHi;
  final String parser;
  final bool canSave;
  final List<VoiceActionView> actions;

  /// Some item still has to be chosen ("which item?") before this can be saved.
  bool get needsChoice => actions.any((a) => a.guessed && a.canPick);

  factory VoicePreview.fromJson(Map<String, dynamic> j) => VoicePreview(
        entryId: j['entryId'] as String,
        transcript: j['transcript'] as String,
        replyHi: j['replyHi'] as String,
        parser: j['parser'] as String,
        canSave: j['canSave'] as bool,
        actions: (j['actions'] as List).map((e) => VoiceActionView.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class VoiceResult {
  const VoiceResult({required this.text, required this.textHi, this.invoiceNumber});

  final String text;
  final String textHi;
  final String? invoiceNumber;

  factory VoiceResult.fromJson(Map<String, dynamic> j) => VoiceResult(
        text: j['text'] as String,
        textHi: j['textHi'] as String,
        invoiceNumber: (j['invoice'] as Map<String, dynamic>?)?['number'] as String?,
      );
}

abstract interface class VoiceRepository {
  Future<VoicePreview> preview(String transcript);

  /// The owner chose which item action [index] meant; Sutra remembers the words they used for it.
  Future<VoicePreview> fix(String entryId, int index, String targetId);
  Future<List<VoiceResult>> confirm(String entryId);
}
