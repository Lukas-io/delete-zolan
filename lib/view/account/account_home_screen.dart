import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/controller/account/business_account_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/copy/kyb_copy.dart';
import 'package:zolan/core/guards/zl_verify_entry.dart';
import 'package:zolan/core/router/business_routes.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/core/services/zl_support.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_large_title.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/model/business/kyb_state.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/view/account/legal_sheet.dart';
import 'package:zolan/view/account/logout_sheet.dart';
import 'package:zolan/view/account/widgets/account_rows.dart';
import 'package:zolan/view/account/widgets/account_avatar.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';

class AccountHomeScreen extends StatefulWidget {
  const AccountHomeScreen({super.key, this.isBusiness = false});

  final bool isBusiness;

  @override
  State<AccountHomeScreen> createState() => _AccountHomeScreenState();
}

class _AccountHomeScreenState extends State<AccountHomeScreen> with ZlNoticeListener<AccountHomeScreen> {
  final AccountController _account = Get.find<AccountController>();
  final SessionController _session = Get.find<SessionController>();

  BusinessAccountController? get _business => widget.isBusiness ? Get.find<BusinessAccountController>() : null;

  @override
  void initState() {
    super.initState();
    listenForNotices(_account.notice);
    final business = _business;
    if (business != null) listenForNotices(business.notice);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _account.refreshProfile();
      business?.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(showsBack: false, leadingTitle: true, title: AccountCopy.homeTitle),
      body: Obx(() {
        final profile = _session.user.value;
        final business = _business?.profile.value;
        return ListView(
          padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, ZlSpace.s2, ZlSpace.gutter, ZlSpace.s6),
          children: [
            _Header(
              profile: profile,
              name: business?.businessName ?? profile?.fullName ?? '',
              email: business?.email ?? profile?.email ?? '',
            ).zlEnter(context),
            const SizedBox(height: ZlSpace.s4),
            _Menu(items: widget.isBusiness ? _businessItems() : _personalItems()).zlEnter(context, index: 1),
          ],
        );
      }),
    );
  }

  List<_MenuItem> _personalItems() => [
    _push(
      ZlIcons.user,
      AccountCopy.personalDetailsRow,
      AccountCopy.personalDetailsRowBody,
      AccountRoutes.personalDetails,
    ),
    _beneficiaries(),
    _push(ZlIcons.idCard, AccountCopy.verificationRow, AccountCopy.verificationRowBody, AccountRoutes.verification),
    _security(),
    _bankAccount(),
    _notification(),
    _push(ZlIcons.scroll, AccountCopy.activityRow, AccountCopy.activityRowBody, AccountRoutes.activity),
    _support(),
    _terms(),
    _switchSide(ZlIcons.briefcase, AccountCopy.switchToBusinessRow, AccountCopy.switchToBusinessRowBody),
    _logout(),
  ];

  List<_MenuItem> _businessItems() => [
    _push(
      ZlIcons.briefcase,
      AccountCopy.businessDetailsRow,
      AccountCopy.businessDetailsRowBody,
      AccountRoutes.businessDetails,
    ),
    _beneficiaries(),
    _MenuItem(
      ZlIcons.idCard,
      AccountCopy.verificationRow,
      AccountCopy.verificationRowBody,
      ZlVerifyEntry.open,
      badge: _kybBadge(),
    ),
    _bankAccount(),
    _security(),
    _notification(),
    _push(ZlIcons.users, AccountCopy.teamRow, AccountCopy.teamRowBody, BusinessRoutes.team),
    _push(ZlIcons.scroll, AccountCopy.statementRow, AccountCopy.statementRowBody, AccountRoutes.activity),
    _support(),
    _terms(),
    _switchSide(ZlIcons.user, AccountCopy.switchToIndividualRow, AccountCopy.switchToIndividualRowBody),
    _logout(),
  ];

  Widget? _kybBadge() {
    return switch (_business?.kyb.value?.status) {
      KybStatus.verified => const ZlBadge.success(label: KybCopy.statusVerified),
      KybStatus.inReview => const ZlBadge.pending(label: KybCopy.statusUnderReview),
      _ => null,
    };
  }

  _MenuItem _push(ZlIcons icon, String title, String subtitle, String route) =>
      _MenuItem(icon, title, subtitle, (context) => context.push(route));

  _MenuItem _beneficiaries() =>
      _push(ZlIcons.users, AccountCopy.beneficiariesRow, AccountCopy.beneficiariesRowBody, AccountRoutes.beneficiaries);

  _MenuItem _security() =>
      _push(ZlIcons.lock, AccountCopy.securityRow, AccountCopy.securityRowBody, AccountRoutes.security);

  _MenuItem _bankAccount() =>
      _push(ZlIcons.bank, AccountCopy.bankAccountRow, AccountCopy.bankAccountRowBody, AccountRoutes.bankAccounts);

  _MenuItem _notification() => _push(
    ZlIcons.bell,
    AccountCopy.notificationRow,
    AccountCopy.notificationRowBody,
    AccountRoutes.notificationSettings,
  );

  _MenuItem _support() =>
      _MenuItem(ZlIcons.headset, AccountCopy.supportRow, AccountCopy.supportRowBody, (context) => ZlSupport.open());

  _MenuItem _terms() =>
      _MenuItem(ZlIcons.document, AccountCopy.termsAndPrivacyRow, AccountCopy.termsRowBody, showLegalSheet);

  // TODO(design): N140 what Switch to Zolan Business and Switch to Zolan Individual do (the log out sheet stands in, the other side is a separate account)
  _MenuItem _switchSide(ZlIcons icon, String title, String subtitle) =>
      _MenuItem(icon, title, subtitle, showLogoutSheet);

  _MenuItem _logout() =>
      _MenuItem(ZlIcons.logout, AccountCopy.logoutRow, AccountCopy.logoutRowBody, showLogoutSheet, isDestructive: true);
}

class _Header extends StatelessWidget {
  const _Header({required this.profile, required this.name, required this.email});

  final UserProfile? profile;
  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        AccountAvatar(profile: profile),
        const SizedBox(height: ZlSpace.s4),
        SizedBox(
          width: double.infinity,
          child: ZlLargeTitle(name, align: ZlLargeTitleAlign.center, style: context.type.h5),
        ),
        const SizedBox(height: 2),
        Text(
          email,
          textAlign: TextAlign.center,
          style: context.type.body.copyWith(color: c.inkSubtle),
        ),
      ],
    );
  }
}

class _MenuItem {
  const _MenuItem(this.icon, this.title, this.subtitle, this.onTap, {this.isDestructive = false, this.badge});

  final ZlIcons icon;
  final String title;
  final String subtitle;
  final void Function(BuildContext context) onTap;
  final bool isDestructive;
  final Widget? badge;
}

class _Menu extends StatelessWidget {
  const _Menu({required this.items});

  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          AccountMenuRow(
            icon: items[i].icon,
            title: items[i].title,
            subtitle: items[i].subtitle,
            isDestructive: items[i].isDestructive,
            hasDestructiveTitle: items[i].isDestructive,
            badge: items[i].badge,
            showsDivider: i < items.length - 1,
            onTap: () => items[i].onTap(context),
          ),
      ],
    );
  }
}
