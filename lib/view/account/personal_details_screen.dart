import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/view/account/widgets/account_avatar.dart';
import 'package:zolan/view/account/widgets/photo_sheet.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';

class PersonalDetailsScreen extends StatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> with ZlNoticeListener<PersonalDetailsScreen> {
  final SessionController _session = Get.find<SessionController>();
  final AccountController _account = Get.find<AccountController>();

  @override
  void initState() {
    super.initState();
    listenForNotices(_account.notice);
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(title: AccountCopy.personalDetailsTitle),
      body: Obx(() {
        final profile = _session.user.value;
        if (profile == null) return const SizedBox.shrink();
        return ListView(
          padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, ZlSpace.s2, ZlSpace.gutter, ZlSpace.s6),
          children: [
            Center(
              child: AccountAvatar(
                profile: profile,
                semanticLabel: AccountCopy.changePhotoLabel,
                onEdit: () => showPhotoSheet(context, _account),
              ),
            ).zlEnter(context),
            const SizedBox(height: ZlSpace.s6),
            ..._sections(profile),
            const SizedBox(height: ZlSpace.s4),
            Center(
              child: ZlPressable.text(
                onTap: () => context.push(AccountRoutes.deleteAccount),
                child: Padding(
                  padding: const EdgeInsets.all(ZlSpace.s3),
                  child: Text(
                    AccountCopy.deleteRow,
                    style: context.type.bodyBold.copyWith(color: context.colors.danger),
                  ),
                ),
              ),
            ).zlEnter(context, index: 4),
          ],
        );
      }),
    );
  }

  List<Widget> _sections(UserProfile profile) {
    final kin = profile.nextOfKin;
    return [
      _Section(
        title: AccountCopy.personalSection,
        rows: [
          ZlDetailRow(label: AccountCopy.firstName, value: profile.firstName, showsDivider: true),
          ZlDetailRow(label: AccountCopy.lastName, value: profile.lastName, showsDivider: true),
        ],
      ).zlEnter(context, index: 1),
      _Section(
        title: AccountCopy.addressSection,
        rows: [
          _TapRow(
            label: AccountCopy.address,
            value: profile.address?.line ?? AccountCopy.notSet,
            onTap: () => context.push(AccountRoutes.editAddress),
          ),
          ZlDetailRow(label: AccountCopy.country, value: profile.countryName, showsDivider: true),
        ],
      ).zlEnter(context, index: 2),
      _Section(
        title: AccountCopy.contactSection,
        rows: [
          ZlDetailRow(label: AccountCopy.emailAddress, value: profile.email, showsDivider: true),
          ZlDetailRow(label: AccountCopy.phoneNumber, value: profile.phoneNumber, showsDivider: true),
          _TapRow(
            label: AccountCopy.nextOfKin,
            value: kin?.fullName ?? AccountCopy.notSet,
            onTap: () => context.push(AccountRoutes.editNextOfKin),
          ),
        ],
      ).zlEnter(context, index: 3),
    ];
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows});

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

class _TapRow extends StatelessWidget {
  const _TapRow({required this.label, required this.value, required this.onTap});

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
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
