import 'package:flutter/material.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/widgets/bar/zl_large_title.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/change_password_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_tap_away.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';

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
                  ZlLargeTitle(AccountCopy.changePasswordTitle, style: context.type.h4),
                  const SizedBox(height: ZlSpace.s1),
                  Text(AccountCopy.changePasswordHint, style: context.type.body.copyWith(color: c.inkMuted)),
                  const SizedBox(height: ZlSpace.s6),
                  ZlPasswordField(
                    label: AccountCopy.currentPasswordLabel,
                    placeholder: AccountCopy.currentPasswordPlaceholder,
                    controller: _current,
                    autofocus: true,
                    error: accountFieldText(_security.currentPasswordError.value),
                    autofillHints: const [AutofillHints.password],
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: ZlSpace.field),
                  ZlPasswordField(
                    label: AccountCopy.newPasswordLabel,
                    placeholder: AccountCopy.newPasswordPlaceholder,
                    controller: _next,
                    error: accountFieldText(_security.newPasswordError.value),
                    autofillHints: const [AutofillHints.newPassword],
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: ZlSpace.field),
                  ZlPasswordField(
                    label: AccountCopy.confirmPasswordLabel,
                    placeholder: AccountCopy.confirmPasswordPlaceholder,
                    controller: _confirm,
                    error: accountFieldText(_security.confirmPasswordError.value),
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
            label: Copy.continueLabel,
            isLoading: _security.isSavingPassword.value,
            onPressed: _isFilled ? _submit : null,
          ),
        ),
      ),
    );
  }
}
