import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/auth_onboarding_copy.dart';
import 'package:zolan/core/copy/copy.dart';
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

class AccountTypeScreen extends StatelessWidget {
  const AccountTypeScreen({super.key});

  void _select(SessionController session, AccountType type) {
    if (session.accountType.value == type) return;
    ZlHaptics.selectionChanged();
    session.accountType.value = type;
  }

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return ZlScaffold(
      appBar: ZlAppBar(onBack: () => context.pop()),
      bottom: Obx(
        () => ZlButton(
          label: Copy.continueLabel,
          onPressed: session.accountType.value == null ? null : () => context.push(AuthRoutes.signup),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        child: Obx(() {
          final selected = session.accountType.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AuthOnboardingCopy.pickerTitle, style: context.type.h3),
              const SizedBox(height: ZlSpace.s6),
              _AccountTypeCard(
                icon: ZlIcons.user,
                title: AuthOnboardingCopy.individualTitle,
                body: AuthOnboardingCopy.individualBody,
                notes: const [_CardNote(ZlIcons.shield, AuthOnboardingCopy.individualNote)],
                isSelected: selected == AccountType.individual,
                onTap: () => _select(session, AccountType.individual),
              ),
              const SizedBox(height: ZlSpace.s4),
              _AccountTypeCard(
                icon: ZlIcons.bank,
                title: selected == AccountType.business
                    ? AuthOnboardingCopy.businessSelectedTitle
                    : AuthOnboardingCopy.businessTitle,
                body: selected == AccountType.business
                    ? AuthOnboardingCopy.businessSelectedBody
                    : AuthOnboardingCopy.businessBody,
                notes: const [
                  _CardNote(ZlIcons.shield, AuthOnboardingCopy.businessVerificationNote),
                  _CardNote(ZlIcons.users, AuthOnboardingCopy.businessTeamNote),
                ],
                isSelected: selected == AccountType.business,
                onTap: () => _select(session, AccountType.business),
              ),
              const SizedBox(height: ZlSpace.s6),
              ZlLinkText(
                text: AuthOnboardingCopy.pickerHintLead,
                link: AuthOnboardingCopy.businessTitle,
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
              Expanded(child: Text(note.text, style: context.type.smallMedium.copyWith(color: c.inkSubtle))),
            ],
          ),
        ],
      ],
    );
  }
}
