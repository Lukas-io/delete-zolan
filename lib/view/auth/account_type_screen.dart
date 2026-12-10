import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_link_text.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/account/account_type.dart';
import 'package:zolan/view/auth/widgets/account_entry_sheet.dart';

class AccountTypeScreen extends StatelessWidget {
  const AccountTypeScreen({super.key, required this.method});

  final AccountEntryMethod method;

  void _select(SessionController session, AccountType type) {
    if (session.accountType.value == type) return;
    ZlHaptics.selectionChanged();
    session.accountType.value = type;
  }

  void _continue(BuildContext context) {
    if (method.isSocial) {
      showSocialSignInUnavailable();
      return;
    }
    context.push(AuthRoutes.signup);
  }

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return ZlScaffold(
      appBar: ZlAppBar(onBack: () => context.pop()),
      bottom: Obx(
        () => ZlButton(
          label: context.strings.commonContinueLabel,
          onPressed: session.accountType.value == null ? null : () => _continue(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        child: Obx(() {
          final selected = session.accountType.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.strings.authOnboardingPickerTitle, style: context.type.h3),
              const SizedBox(height: ZlSpace.s6),
              _AccountTypeCard(
                icon: ZlIcons.userCircle,
                title: context.strings.authOnboardingIndividualTitle,
                body: context.strings.authOnboardingIndividualBody,
                notes: [_CardNote(ZlIcons.shield, context.strings.authOnboardingIndividualNote)],
                isSelected: selected == AccountType.individual,
                onTap: () => _select(session, AccountType.individual),
              ),
              const SizedBox(height: ZlSpace.s4),
              _AccountTypeCard(
                icon: ZlIcons.briefcase,
                title: selected == AccountType.business
                    ? context.strings.authOnboardingBusinessSelectedTitle
                    : context.strings.authOnboardingBusinessTitle,
                body: selected == AccountType.business
                    ? context.strings.authOnboardingBusinessSelectedBody
                    : context.strings.authOnboardingBusinessBody,
                notes: [
                  _CardNote(ZlIcons.shield, context.strings.authOnboardingBusinessVerificationNote),
                  _CardNote(ZlIcons.users, context.strings.authOnboardingBusinessTeamNote),
                ],
                isSelected: selected == AccountType.business,
                onTap: () => _select(session, AccountType.business),
              ),
              const SizedBox(height: ZlSpace.s6),
              ZlLinkText(
                text: context.strings.authOnboardingPickerHintLead,
                link: context.strings.authOnboardingBusinessTitle,
                onTap: () => _select(session, AccountType.business),
              ),
            ],
          ).zlEnter(context);
        }),
      ),
    );
  }
}

class _CardNote {
  const _CardNote(this.icon, this.text);

  final ZlIcons icon;
  final String text;
}

class _AccountTypeCard extends StatelessWidget {
  const _AccountTypeCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.notes,
    required this.isSelected,
    required this.onTap,
  });

  final ZlIcons icon;
  final String title;
  final String body;
  final List<_CardNote> notes;
  final bool isSelected;
  final VoidCallback onTap;

  static const double _selectedBorder = 1.5;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: isSelected,
      child: ZlPressable.text(
        onTap: onTap,
        child: AnimatedContainer(
          duration: ZlMotion.of(context, ZlMotion.quick),
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3, vertical: ZlSpace.s4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ZlRadius.md),
            boxShadow: isSelected ? null : context.shadows.small,
            border: Border.all(
              color: isSelected ? c.brand : c.line,
              width: isSelected ? _selectedBorder : ZlSize.hairline,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ZlRowIcon(icon),
                  const SizedBox(width: ZlSpace.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: context.type.bodyBold),
                        Text(body, style: context.type.bodyMedium.copyWith(color: c.inkSubtle)),
                      ],
                    ),
                  ),
                  const SizedBox(width: ZlSpace.s3),
                  ExcludeSemantics(child: ZlCheckbox(isChecked: isSelected)),
                ],
              ),
              AnimatedSize(
                duration: ZlMotion.of(context, ZlMotion.quick),
                curve: ZlMotion.fadeCurve,
                alignment: Alignment.topCenter,
                child: isSelected ? _Notes(notes: notes) : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Notes extends StatelessWidget {
  const _Notes({required this.notes});

  final List<_CardNote> notes;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: ZlSpace.s3),
        Divider(height: ZlSize.hairline, thickness: ZlSize.hairline, color: c.line),
        for (final note in notes) ...[
          const SizedBox(height: ZlSpace.s3),
          Row(
            children: [
              ZlIcon(note.icon, size: ZlSize.iconNote, color: c.inkSubtle),
              const SizedBox(width: ZlSpace.s2),
              Expanded(
                child: Text(note.text, style: context.type.smallMedium.copyWith(color: c.inkSubtle)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
