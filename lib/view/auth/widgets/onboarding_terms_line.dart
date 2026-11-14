import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/copy/auth_copy.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/design/theme/zl_context.dart';

class OnboardingTermsLine extends StatefulWidget {
  const OnboardingTermsLine({super.key});

  static const double width = 246;

  @override
  State<OnboardingTermsLine> createState() => _OnboardingTermsLineState();
}

class _OnboardingTermsLineState extends State<OnboardingTermsLine> {
  late final TapGestureRecognizer _terms = TapGestureRecognizer()..onTap = _openTerms;
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()..onTap = _openPrivacy;

  void _openTerms() => context.push(AccountRoutes.terms);

  void _openPrivacy() => context.push(AccountRoutes.privacy);

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final link = context.type.bodyMedium.copyWith(color: c.brand);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: OnboardingTermsLine.width),
      child: Text.rich(
        textAlign: TextAlign.center,
        TextSpan(
          style: context.type.body.copyWith(color: c.inkSubtle),
          children: [
            const TextSpan(text: AuthOnboardingCopy.termsLead),
            TextSpan(text: AuthOnboardingCopy.terms, style: link, recognizer: _terms),
            const TextSpan(text: AuthOnboardingCopy.termsJoin),
            TextSpan(text: AuthOnboardingCopy.privacyPolicy, style: link, recognizer: _privacy),
          ],
        ),
      ),
    );
  }
}
