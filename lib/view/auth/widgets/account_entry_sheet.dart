import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

enum AccountEntryKind { createAccount, logIn }

enum AccountEntryMethod {
  apple,
  google,
  email;

  bool get isSocial => this != email;
}

void showSocialSignInUnavailable() {
  // TODO(api): Apple and Google sign in have no backend endpoint yet
  ZlToast.show(ZlL10n.strings.authOnboardingSocialUnavailable);
}

Future<AccountEntryMethod?> showAccountEntrySheet(BuildContext context, AccountEntryKind kind) {
  return showZlSheet<AccountEntryMethod>(
    context,
    title: kind == AccountEntryKind.createAccount
        ? context.strings.authOnboardingCreateAccountSheetTitle
        : context.strings.authOnboardingLogInSheetTitle,
    hasClose: false,
    builder: (sheetContext) =>
        _AccountEntryOptions(kind: kind, onSelected: (method) => Navigator.of(sheetContext).pop(method)),
  );
}

class _AccountEntryOptions extends StatelessWidget {
  const _AccountEntryOptions({required this.kind, required this.onSelected});

  final AccountEntryKind kind;
  final ValueChanged<AccountEntryMethod> onSelected;

  static const String _googleAsset = 'assets/images/auth/google.svg';

  bool get _isLogIn => kind == AccountEntryKind.logIn;

  void _choose(AccountEntryMethod method) {
    if (_isLogIn && method.isSocial) {
      showSocialSignInUnavailable();
      return;
    }
    onSelected(method);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ZlButton(
          label: _isLogIn
              ? context.strings.authOnboardingLogInWithApple
              : context.strings.authOnboardingContinueWithApple,
          variant: ZlButtonVariant.gray,
          leading: ZlIcons.apple,
          onPressed: () => _choose(AccountEntryMethod.apple),
        ),
        const SizedBox(height: ZlSpace.s4),
        ZlButton(
          label: _isLogIn
              ? context.strings.authOnboardingLogInWithGoogle
              : context.strings.authOnboardingContinueWithGoogle,
          variant: ZlButtonVariant.gray,
          leadingWidget: SvgPicture.asset(_googleAsset, width: ZlSize.iconBar, height: ZlSize.iconBar),
          onPressed: () => _choose(AccountEntryMethod.google),
        ),
        const SizedBox(height: ZlSpace.s4),
        ZlButton(
          label: _isLogIn
              ? context.strings.authOnboardingLogInWithEmail
              : context.strings.authOnboardingContinueWithEmail,
          variant: ZlButtonVariant.gray,
          leading: ZlIcons.mail,
          onPressed: () => _choose(AccountEntryMethod.email),
        ),
      ],
    );
  }
}
