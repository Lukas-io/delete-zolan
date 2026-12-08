import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zolan/core/copy/auth_onboarding_copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

enum AccountEntryKind { createAccount, logIn }

Future<bool> showAccountEntrySheet(BuildContext context, AccountEntryKind kind) async {
  final isEmail = await showZlSheet<bool>(
    context,
    title: kind == AccountEntryKind.createAccount
        ? AuthOnboardingCopy.createAccountSheetTitle
        : AuthOnboardingCopy.logInSheetTitle,
    hasClose: false,
    builder: (sheetContext) => _AccountEntryOptions(kind: kind, onEmail: () => Navigator.of(sheetContext).pop(true)),
  );
  return isEmail ?? false;
}

class _AccountEntryOptions extends StatelessWidget {
  const _AccountEntryOptions({required this.kind, required this.onEmail});

  final AccountEntryKind kind;
  final VoidCallback onEmail;

  static const String _googleAsset = 'assets/images/auth/google.svg';

  bool get _isLogIn => kind == AccountEntryKind.logIn;

  void _socialUnavailable() {
    // TODO(api): Apple and Google sign in have no backend endpoint yet
    ZlToast.show(AuthOnboardingCopy.socialUnavailable);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ZlButton(
          label: _isLogIn ? AuthOnboardingCopy.logInWithApple : AuthOnboardingCopy.continueWithApple,
          variant: ZlButtonVariant.gray,
          leading: ZlIcons.apple,
          onPressed: _socialUnavailable,
        ),
        const SizedBox(height: ZlSpace.s4),
        ZlButton(
          label: _isLogIn ? AuthOnboardingCopy.logInWithGoogle : AuthOnboardingCopy.continueWithGoogle,
          variant: ZlButtonVariant.gray,
          leadingWidget: SvgPicture.asset(_googleAsset, width: ZlSize.iconBar, height: ZlSize.iconBar),
          onPressed: _socialUnavailable,
        ),
        const SizedBox(height: ZlSpace.s4),
        ZlButton(
          label: _isLogIn ? AuthOnboardingCopy.logInWithEmail : AuthOnboardingCopy.continueWithEmail,
          variant: ZlButtonVariant.gray,
          leading: ZlIcons.mail,
          onPressed: onEmail,
        ),
      ],
    );
  }
}
