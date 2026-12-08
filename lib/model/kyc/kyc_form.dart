import 'package:zolan/model/kyc/kyc_level.dart';
import 'package:zolan/model/kyc/kyc_upload.dart';

enum KycFieldKind { single, multi, text, yesNo, upload, checklist }

class KycOption {
  const KycOption(this.label, {this.flagAsset});

  final String label;
  final String? flagAsset;
}

class KycCondition {
  const KycCondition(this.fieldId, this.equals);

  final String fieldId;
  final String equals;
}

class KycField {
  const KycField({
    required this.id,
    required this.label,
    required this.kind,
    this.sheetTitle = '',
    this.options = const [],
    this.placeholder = '',
    this.initial,
    this.labelFromField,
    this.shownWhen,
  });

  final String id;
  final String label;
  final KycFieldKind kind;
  final String sheetTitle;
  final List<KycOption> options;
  final String placeholder;
  final String? initial;
  final String? labelFromField;
  final KycCondition? shownWhen;

  KycOption? optionOf(String? label) {
    for (final option in options) {
      if (option.label == label) return option;
    }
    return null;
  }

  bool isAnswered(KycAnswers answers) {
    return switch (kind) {
      KycFieldKind.upload => answers.uploadOf(id) != null,
      KycFieldKind.checklist => answers.listOf(id).length == options.length,
      KycFieldKind.multi => answers.listOf(id).isNotEmpty,
      _ => (answers.textOf(id) ?? '').trim().isNotEmpty,
    };
  }
}

class KycPage {
  const KycPage({required this.title, required this.fields, this.body, this.actionLabel, this.shownWhen});

  final String title;
  final String? body;
  final String? actionLabel;
  final List<KycField> fields;
  final KycCondition? shownWhen;
}

class KycFormSpec {
  const KycFormSpec({required this.kind, required this.pages, this.showsProgress = false});

  final KycLevelKind kind;
  final List<KycPage> pages;
  final bool showsProgress;
}

typedef KycAnswers = Map<String, Object>;

extension KycAnswerReads on KycAnswers {
  String? textOf(String id) => this[id] as String?;

  List<String> listOf(String id) => (this[id] as List<String>?) ?? const [];

  KycUpload? uploadOf(String id) => this[id] as KycUpload?;

  bool isMet(KycCondition? condition) => condition == null || textOf(condition.fieldId) == condition.equals;
}
