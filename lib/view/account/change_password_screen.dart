import 'package:flutter/material.dart';
import 'package:zolan/design/widgets/bar/zl_large_title.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/change_password_controller.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_tap_away.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> with ZlNoticeListener<ChangePasswordScreen> {
  final ChangePasswordController _security = Get.find<ChangePasswordController>();
  final TextEditingController _current = TextEditingController();
  final TextEditingController _next = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  final FocusNode _nextFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    listenForNotices(_security.notice);
    _security.clearPasswordErrors();
    for (final controller in [_current, _next, _confirm]) {
      controller.addListener(_refresh);
    }
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    _nextFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  bool get _isFilled => _current.text.isNotEmpty && _next.text.isNotEmpty && _confirm.text.isNotEmpty;

  Future<void> _submit() async {
    final isChanged = await _security.changePassword(current: _current.text, next: _next.text, confirm: _confirm.text);
    if (!isChanged) return;
    TextInput.finishAutofillContext();
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlTapAway(
      child: ZlScaffold(
        appBar: const ZlAppBar(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
          child: Obx(
            () => AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ZlLargeTitle(context.strings.accountChangePasswordTitle, style: context.type.h4),
                  const SizedBox(height: ZlSpace.s1),
                  Text(context.strings.accountChangePasswordHint, style: context.type.body.copyWith(color: c.inkMuted)),
                  const SizedBox(height: ZlSpace.s6),
                  ZlPasswordField(
                    label: context.strings.accountCurrentPasswordLabel,
                    placeholder: context.strings.accountCurrentPasswordPlaceholder,
                    controller: _current,
                    autofocus: true,
                    error: accountFieldText(context.strings, _security.currentPasswordError.value),
                    autofillHints: const [AutofillHints.password],
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _nextFocus.requestFocus(),
                  ),
                  const SizedBox(height: ZlSpace.field),
                  ZlPasswordField(
                    label: context.strings.accountNewPasswordLabel,
                    placeholder: context.strings.accountNewPasswordPlaceholder,
                    controller: _next,
                    focusNode: _nextFocus,
                    error: accountFieldText(context.strings, _security.newPasswordError.value),
                    autofillHints: const [AutofillHints.newPassword],
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _confirmFocus.requestFocus(),
                  ),
                  const SizedBox(height: ZlSpace.field),
                  ZlPasswordField(
                    label: context.strings.accountConfirmPasswordLabel,
                    placeholder: context.strings.accountConfirmPasswordPlaceholder,
                    controller: _confirm,
                    focusNode: _confirmFocus,
                    error: accountFieldText(context.strings, _security.confirmPasswordError.value),
                    autofillHints: const [AutofillHints.newPassword],
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _isFilled ? _submit() : null,
                  ),
                ],
              ),
            ),
          ),
        ),
        bottom: Obx(
          () => ZlButton(
            label: context.strings.commonContinueLabel,
            isLoading: _security.isSavingPassword.value,
            onPressed: _isFilled ? _submit : null,
          ),
        ),
      ),
    );
  }
}
