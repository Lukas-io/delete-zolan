import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/kyc/kyc_form.dart';

class KycFlowController extends GetxController with ZlNotices {
  KycFlowController(this._users);

  final UserRepository _users;

  final RxInt step = 0.obs;
  final RxMap<String, Object> answers = <String, Object>{}.obs;
  final RxBool isSaving = false.obs;

  KycPage get page => KycForm.pages[step.value];

  bool get isLast => step.value == KycForm.pages.length - 1;

  double get progress => (step.value + 1) / KycForm.pages.length;

  List<KycField> get visibleFields => [
    for (final field in page.fields)
      if (isVisible(field)) field,
  ];

  bool get canContinue => !isSaving.value && visibleFields.every(_isAnswered);

  bool isVisible(KycField field) {
    final parent = field.shownWhenYes;
    return parent == null || answers[parent] == KycForm.yes;
  }

  String? textOf(String id) => answers[id] as String?;

  List<String> listOf(String id) => (answers[id] as List<String>?) ?? const [];

  void setText(String id, String value) {
    if (value.trim().isEmpty) {
      answers.remove(id);
    } else {
      answers[id] = value;
    }
  }

  void setYesNo(String id, bool isYes) => answers[id] = isYes ? KycForm.yes : KycForm.no;

  void toggle(String id, String option) {
    final current = [...listOf(id)];
    current.contains(option) ? current.remove(option) : current.add(option);
    if (current.isEmpty) {
      answers.remove(id);
    } else {
      answers[id] = current;
    }
  }

  String? summaryOf(KycField field) {
    final value = answers[field.id];
    if (value == null) return null;
    return value is List<String> ? value.join(', ') : value as String;
  }

  bool back() {
    if (step.value == 0) return false;
    step.value--;
    return true;
  }

  Future<bool> next() async {
    if (!canContinue) return false;
    if (!isLast) {
      step.value++;
      return false;
    }
    isSaving.value = true;
    try {
      await _users.saveKycAnswers(Map.of(answers));
      return true;
    } on ZlApiException catch (error) {
      notifyFailure(error);
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // TODO(design): N77 Other (please specify) opens no text input, loading and error states, leave confirmation
  bool _isAnswered(KycField field) => answers[field.id] != null;
}
