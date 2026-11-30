import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/core/services/zl_support.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_large_title.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/view/account/legal_sheet.dart';
import 'package:zolan/view/account/logout_sheet.dart';
import 'package:zolan/view/account/widgets/account_rows.dart';
import 'package:zolan/view/account/widgets/account_avatar.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';

class AccountHomeScreen extends StatefulWidget {
  const AccountHomeScreen({super.key});

  @override
  State<AccountHomeScreen> createState() => _AccountHomeScreenState();
}

class _AccountHomeScreenState extends State<AccountHomeScreen> with ZlNoticeListener<AccountHomeScreen> {
  final AccountController _account = Get.find<AccountController>();
  final SessionController _session = Get.find<SessionController>();

  @override
  void initState() {
    super.initState();
    listenForNotices(_account.notice);
    WidgetsBinding.instance.addPostFrameCallback((_) => _account.refreshProfile());
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(showsBack: false, leadingTitle: true, title: AccountCopy.homeTitle),
      body: Obx(() {
        final profile = _session.user.value;
        return ListView(
          padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, ZlSpace.s2, ZlSpace.gutter, ZlSpace.s6),
          children: [
            _Header(profile: profile).zlEnter(context),
            const SizedBox(height: ZlSpace.s4),
            const _Menu().zlEnter(context, index: 1),
          ],
        );
      }),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.profile});

  final UserProfile? profile;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        AccountAvatar(profile: profile),
        const SizedBox(height: ZlSpace.s4),
        SizedBox(
          width: double.infinity,
          child: ZlLargeTitle(profile?.fullName ?? '', align: ZlLargeTitleAlign.center, style: context.type.h5),
        ),
        const SizedBox(height: 2),
        Text(
          profile?.email ?? '',
          textAlign: TextAlign.center,
          style: context.type.body.copyWith(color: c.inkSubtle),
        ),
      ],
    );
  }
}

class _MenuItem {
  const _MenuItem(this.icon, this.title, this.subtitle, this.onTap, {this.isDestructive = false});

  final ZlIcons icon;
  final String title;
  final String subtitle;
  final void Function(BuildContext context) onTap;
  final bool isDestructive;
}

class _Menu extends StatelessWidget {
  const _Menu();

  static void _open(BuildContext context, String route) => context.push(route);

  static final List<_MenuItem> _items = [
    _MenuItem(
      ZlIcons.user,
      AccountCopy.personalDetailsRow,
      AccountCopy.personalDetailsRowBody,
      (context) => _open(context, AccountRoutes.personalDetails),
    ),
    _MenuItem(
      ZlIcons.users,
      AccountCopy.beneficiariesRow,
      AccountCopy.beneficiariesRowBody,
      (context) => _open(context, AccountRoutes.beneficiaries),
    ),
    _MenuItem(
      ZlIcons.idCard,
      AccountCopy.verificationRow,
      AccountCopy.verificationRowBody,
      (context) => _open(context, AccountRoutes.verification),
    ),
    _MenuItem(
      ZlIcons.lock,
      AccountCopy.securityRow,
      AccountCopy.securityRowBody,
      (context) => _open(context, AccountRoutes.security),
    ),
    _MenuItem(
      ZlIcons.bank,
      AccountCopy.bankAccountRow,
      AccountCopy.bankAccountRowBody,
      (context) => _open(context, AccountRoutes.bankAccounts),
    ),
    _MenuItem(
      ZlIcons.bell,
      AccountCopy.notificationRow,
      AccountCopy.notificationRowBody,
      (context) => _open(context, AccountRoutes.notificationSettings),
    ),
    _MenuItem(
      ZlIcons.scroll,
      AccountCopy.activityRow,
      AccountCopy.activityRowBody,
      (context) => _open(context, AccountRoutes.activity),
    ),
    _MenuItem(ZlIcons.headset, AccountCopy.supportRow, AccountCopy.supportRowBody, (context) => ZlSupport.open()),
    _MenuItem(ZlIcons.document, AccountCopy.termsAndPrivacyRow, AccountCopy.termsRowBody, showLegalSheet),
    _MenuItem(ZlIcons.logout, AccountCopy.logoutRow, AccountCopy.logoutRowBody, showLogoutSheet),
    _MenuItem(
      ZlIcons.trash,
      AccountCopy.deleteRow,
      AccountCopy.deleteRowBody,
      (context) => _open(context, AccountRoutes.deleteAccount),
      isDestructive: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < _items.length; i++)
          AccountMenuRow(
            icon: _items[i].icon,
            title: _items[i].title,
            subtitle: _items[i].subtitle,
            isDestructive: _items[i].isDestructive,
            hasDestructiveTitle: _items[i].isDestructive,
            showsDivider: i < _items.length - 1,
            onTap: () => _items[i].onTap(context),
          ),
      ],
    );
  }
}
