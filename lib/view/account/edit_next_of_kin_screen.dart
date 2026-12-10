import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/account/next_of_kin.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';

// TODO(design): N57 the phone prefix picker, validation errors are drawn by the mock under each field
class EditNextOfKinScreen extends StatefulWidget {
  const EditNextOfKinScreen({super.key});

  @override
  State<EditNextOfKinScreen> createState() => _EditNextOfKinScreenState();
}

class _EditNextOfKinScreenState extends State<EditNextOfKinScreen> with ZlNoticeListener<EditNextOfKinScreen> {
  final AccountController _account = Get.find<AccountController>();
  final NextOfKin? _current = Get.find<SessionController>().user.value?.nextOfKin;
  late final TextEditingController _first = TextEditingController(text: _current?.firstName);
  late final TextEditingController _last = TextEditingController(text: _current?.lastName);
  late final TextEditingController _email = TextEditingController(text: _current?.email);
  late final TextEditingController _phone = TextEditingController(text: _current?.phone);
  late final TextEditingController _address = TextEditingController(text: _current?.address);
  late final ValueNotifier<String?> _relationship = ValueNotifier(_current?.relationship);
  final RxBool _isSaving = false.obs;
  late final Listenable _fields = Listenable.merge([_first, _last, _email, _phone, _address, _relationship]);

  @override
  void initState() {
    super.initState();
    listenForNotices(_account.notice);
  }

  @override
  void dispose() {
    for (final controller in [_first, _last, _email, _phone, _address]) {
      controller.dispose();
    }
    _relationship.dispose();
    super.dispose();
  }

  bool get _canSave =>
      [_first, _last, _email, _phone, _address].every((field) => field.text.trim().isNotEmpty) &&
      _relationship.value != null;

  List<String> _relationships(BuildContext context) {
    final strings = context.strings;
    return [
      strings.accountRelationshipSpouse,
      strings.accountRelationshipParent,
      strings.accountRelationshipChild,
      strings.accountRelationshipSibling,
      strings.accountRelationshipRelative,
      strings.accountRelationshipFriend,
      strings.accountRelationshipOther,
    ];
  }

  Future<void> _pickRelationship() async {
    final picked = await showZlSheet<String>(
      context,
      title: context.strings.accountRelationship,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in _relationships(context))
            ZlPressable.row(
              onTap: () => Navigator.of(sheetContext).pop(option),
              child: SizedBox(
                height: ZlSize.field + ZlSpace.s4,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(option, style: sheetContext.type.bodyMedium),
                ),
              ),
            ),
        ],
      ),
    );
    if (picked != null) _relationship.value = picked;
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    _isSaving.value = true;
    final isSaved = await _account.saveNextOfKin(
      NextOfKin(
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        email: _email.text.trim(),
        relationship: _relationship.value!,
        phone: _phone.text.trim(),
        address: _address.text.trim(),
      ),
    );
    _isSaving.value = false;
    if (isSaved && mounted) context.pop();
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    TextInputType? type,
    TextInputAction action = TextInputAction.next,
    ZlFieldSensitivity sensitivity = ZlFieldSensitivity.personal,
    TextCapitalization capitalization = TextCapitalization.words,
    String? placeholder,
    String? errorField,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ZlSpace.s4),
      child: Obx(
        () => ZlTextField(
          label: label,
          placeholder: placeholder ?? label,
          controller: controller,
          sensitivity: sensitivity,
          keyboardType: type,
          textInputAction: action,
          textCapitalization: capitalization,
          error: errorField == null ? null : _account.fieldErrorOf(errorField),
          onChanged: errorField == null ? null : (_) => _account.clearFieldError(errorField),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.accountNextOfKin),
      bottom: ListenableBuilder(
        listenable: _fields,
        builder: (context, _) => Obx(
          () => ZlButton(
            label: context.strings.commonSave,
            isLoading: _isSaving.value,
            onPressed: _canSave ? _save : null,
          ),
        ),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(context.strings.accountFirstName, _first),
            _field(context.strings.accountLastName, _last),
            _field(
              context.strings.accountEmailLabel,
              _email,
              type: TextInputType.emailAddress,
              capitalization: TextCapitalization.none,
              errorField: 'email',
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: ZlSpace.s4),
              child: ValueListenableBuilder<String?>(
                valueListenable: _relationship,
                builder: (context, value, _) => ZlSelectField(
                  label: context.strings.accountRelationship,
                  value: value,
                  placeholder: context.strings.accountRelationshipPlaceholder,
                  onTap: _pickRelationship,
                ),
              ),
            ),
            _field(
              context.strings.accountPhoneNumber,
              _phone,
              type: TextInputType.phone,
              capitalization: TextCapitalization.none,
              errorField: 'phone',
            ),
            _field(
              context.strings.accountAddress,
              _address,
              type: TextInputType.streetAddress,
              action: TextInputAction.done,
            ),
          ],
        ),
      ),
    );
  }
}
