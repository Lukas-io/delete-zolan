import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/auth_onboarding_copy.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/account/account_type.dart';

class AccountTypeScreen extends StatelessWidget {
  const AccountTypeScreen({super.key});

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
                note: AuthOnboardingCopy.individualNote,
                isSelected: selected == AccountType.individual,
                onTap: () => session.accountType.value = AccountType.individual,
              ),
              const SizedBox(height: ZlSpace.s4),
              _AccountTypeCard(
                icon: ZlIcons.bank,
                title: AuthOnboardingCopy.businessTitle,
                body: AuthOnboardingCopy.businessBody,
                isSelected: selected == AccountType.business,
                onTap: () => session.accountType.value = AccountType.business,
              ),
              const SizedBox(height: ZlSpace.s6),
              _Hint(),
            ],
          ).zlEnter(context);
        }),
      ),
    );
  }
}

class _AccountTypeCard extends StatelessWidget {
  const _AccountTypeCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.isSelected,
    required this.onTap,
    this.note,
  });

  final ZlIcons icon;
  final String title;
  final String body;
  final String? note;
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
              if (note != null) ...[
                const SizedBox(height: ZlSpace.s3),
                Divider(height: ZlSize.hairline, thickness: ZlSize.hairline, color: c.line),
                const SizedBox(height: ZlSpace.s3),
                Row(
                  children: [
                    ZlIcon(ZlIcons.shield, size: ZlSize.iconNote, color: c.inkSubtle),
                    const SizedBox(width: ZlSpace.s2),
                    Expanded(
                      child: Text(note!, style: context.type.smallMedium.copyWith(color: c.inkSubtle)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Text.rich(
      textAlign: TextAlign.center,
      TextSpan(
        style: context.type.bodyMedium.copyWith(color: c.inkSubtle),
        children: [
          const TextSpan(text: AuthOnboardingCopy.pickerHintLead),
          TextSpan(
            text: AuthOnboardingCopy.businessTitle,
            style: context.type.bodyBold.copyWith(color: c.brandPressed),
          ),
        ],
      ),
    );
  }
}
