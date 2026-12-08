import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/services/zl_document_picker.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/zl_notice.dart';
import 'package:zolan/model/kyc/kyc_form.dart';
import 'package:zolan/model/kyc/kyc_level.dart';

class KycFlowController extends GetxController with ZlLoads, ZlNotices {
  KycFlowController(this.kind, this._users, this._session);

  final KycLevelKind kind;
  final UserRepository _users;
  final SessionController _session;
  final ZlDocumentPicker _picker = const ZlDocumentPicker();

  final Rx<LoadState> state = LoadState.idle.obs;
  final Rxn<KycFormSpec> spec = Rxn<KycFormSpec>();
  final RxInt step = 0.obs;
  final RxMap<String, Object> answers = <String, Object>{}.obs;
  final RxBool isSaving = false.obs;
  final RxBool isSubmitted = false.obs;

  bool get showsProgress => spec.value?.showsProgress ?? false;

  List<KycPage> get pages => [
    for (final page in spec.value?.pages ?? const <KycPage>[])
      if (answers.isMet(page.shownWhen)) page,
  ];

  KycPage get page => pages[step.value];

  bool get isLast => step.value == pages.length - 1;

  double get progress => (step.value + 1) / pages.length;

  List<KycField> get visibleFields => [
    for (final field in page.fields)
      if (answers.isMet(field.shownWhen)) field,
  ];

  bool get canContinue => !isSaving.value && visibleFields.every((field) => field.isAnswered(answers));

  @override
  void onReady() {
    super.onReady();
    load();
  }

  Future<void> load() => trackLoad(state, () => _users.getKycForm(kind), apply: _applySpec);

  void _applySpec(KycFormSpec next) {
    spec.value = next;
    for (final page in next.pages) {
      for (final field in page.fields) {
        final initial = field.initial;
        if (initial != null) answers.putIfAbsent(field.id, () => initial);
      }
    }
  }

  String? textOf(String id) => answers.textOf(id);

  List<String> listOf(String id) => answers.listOf(id);

  String labelOf(KycField field) {
    final source = field.labelFromField;
    return (source == null ? null : textOf(source)) ?? field.label;
  }

  void setText(String id, String value) {
    if (value.trim().isEmpty) {
      answers.remove(id);
    } else {
      answers[id] = value;
    }
  }

  void setYesNo(String id, bool isYes) => answers[id] = isYes ? ZlL10n.strings.kycYes : ZlL10n.strings.kycNo;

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
    return value is List<String> ? value.join(', ') : value as String?;
  }

  Future<void> pickUpload(KycField field) async {
    try {
      final upload = await _picker.pick();
      if (upload != null) answers[field.id] = upload;
    } on Object {
      notify(ZlNoticeKind.failure, detail: ZlL10n.strings.kycUploadFailed);
    }
  }

  void removeUpload(KycField field) => answers.remove(field.id);

  bool back() {
    if (step.value == 0) return false;
    step.value--;
    return true;
  }

  Future<void> next() async {
    if (!canContinue) return;
    if (!isLast) {
      step.value++;
      return;
    }
    isSaving.value = true;
    try {
      _session.updateKyc(await _users.submitKyc(kind, Map.of(answers)));
      isSubmitted.value = true;
    } on ZlApiException catch (error) {
      notifyFailure(error);
    } finally {
      isSaving.value = false;
    }
  }
}
