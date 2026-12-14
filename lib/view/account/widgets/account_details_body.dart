import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/account/next_of_kin.dart';
import 'package:zolan/view/account/widgets/account_avatar.dart';
import 'package:zolan/view/account/widgets/photo_sheet.dart';

class AccountDetailsBody extends StatelessWidget {
  const AccountDetailsBody({super.key, required this.sections});

  final List<Widget> sections;

  @override
  Widget build(BuildContext context) {
    final profile = Get.find<SessionController>().user.value;
    if (profile == null) return const SizedBox.shrink();
    return ListView(
      padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, ZlSpace.s2, ZlSpace.gutter, ZlSpace.s6),
      children: [
        Center(
          child: AccountAvatar(
            profile: profile,
            semanticLabel: context.strings.accountChangePhotoLabel,
            onEdit: () => showPhotoSheet(context, Get.find<AccountController>()),
          ),
        ).zlEnter(context),
        const SizedBox(height: ZlSpace.s6),
        for (var i = 0; i < sections.length; i++) sections[i].zlEnter(context, index: i + 1),
        const SizedBox(height: ZlSpace.s4),
        Center(
          child: ZlPressable.text(
            onTap: () => context.push(AccountRoutes.deleteAccount),
            child: Padding(
              padding: const EdgeInsets.all(ZlSpace.s3),
              child: Text(
                context.strings.accountDeleteRow,
                style: context.type.bodyMedium.copyWith(color: context.colors.dangerAction),
              ),
            ),
          ),
        ).zlEnter(context, index: sections.length + 1),
      ],
    );
  }
}

class AccountDetailsSection extends StatelessWidget {
  const AccountDetailsSection({super.key, required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ZlSpace.group),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: context.type.smallMedium.copyWith(color: context.colors.inkMuted)),
          const SizedBox(height: ZlSpace.s1),
          ...rows,
        ],
      ),
    );
  }
}

class AccountDetailsTapRow extends StatelessWidget {
  const AccountDetailsTapRow({super.key, required this.label, required this.value, required this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: onTap != null,
      label: '$label, $value',
      excludeSemantics: true,
      child: ZlPressable.row(
        onTap: onTap,
        child: ZlDetailRow(
          label: label,
          showsDivider: true,
          valueWidget: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: context.type.bodyMedium.copyWith(color: c.ink),
                ),
              ),
              const SizedBox(width: ZlSpace.s1),
              ZlIcon(ZlIcons.chevronRight, size: ZlSize.iconField, color: c.inkPlaceholder),
            ],
          ),
        ),
      ),
    );
  }
}

class AccountContactSection extends StatelessWidget {
  const AccountContactSection({super.key, required this.email, required this.phone, required this.nextOfKin});

  final String email;
  final String phone;
  final NextOfKin? nextOfKin;

  @override
  Widget build(BuildContext context) {
    return AccountDetailsSection(
      title: context.strings.accountContactSection,
      rows: [
        ZlDetailRow(label: context.strings.accountEmailAddress, value: email, showsDivider: true),
        ZlDetailRow(label: context.strings.accountPhoneNumber, value: phone, showsDivider: true),
        AccountDetailsTapRow(
          label: context.strings.accountNextOfKin,
          value: nextOfKin?.fullName ?? context.strings.accountNotSet,
          onTap: () => context.push(AccountRoutes.editNextOfKin),
        ),
      ],
    );
  }
}
