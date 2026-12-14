import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/controller/account/business_account_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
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
import 'package:zolan/view/account/widgets/account_svg_icon.dart';
import 'package:zolan/view/account/widgets/account_avatar.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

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
      appBar: ZlAppBar(showsBack: false, leadingTitle: true, title: context.strings.accountHomeTitle),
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
      ZlIcons.userCircle,
      context.strings.accountPersonalDetailsRow,
      context.strings.accountPersonalDetailsRowBody,
      AccountRoutes.personalDetails,
    ),
    _beneficiaries(),
    _push(
      ZlIcons.idCard,
      context.strings.accountVerificationRow,
      context.strings.accountVerificationRowBody,
      AccountRoutes.verification,
    ),
    _security(),
    _bankAccount(),
    _notification(),
    _push(
      ZlIcons.scroll,
      context.strings.accountActivityRow,
      context.strings.accountActivityRowBody,
      AccountRoutes.activity,
    ),
    _support(),
    _terms(),
    _switchSide(
      ZlIcons.briefcase,
      context.strings.accountSwitchToBusinessRow,
      context.strings.accountSwitchToBusinessRowBody,
      context.strings.accountSwitchToBusinessBody,
    ),
    _logout(),
  ];

  List<_MenuItem> _businessItems() => [
    _push(
      ZlIcons.briefcase,
      context.strings.accountBusinessDetailsRow,
      context.strings.accountBusinessDetailsRowBody,
      AccountRoutes.businessDetails,
    ),
    _beneficiaries(),
    _MenuItem(
      ZlIcons.idCard,
      context.strings.accountVerificationRow,
      context.strings.accountVerificationRowBody,
      ZlVerifyEntry.open,
      badge: _kybBadge(),
    ),
    _bankAccount(),
    _security(),
    _notification(),
    _MenuItem.asset(
      AccountAsset.usersGroup,
      context.strings.accountTeamRow,
      context.strings.accountTeamRowBody,
      (context) => context.push(BusinessRoutes.team),
    ),
    _push(
      ZlIcons.scroll,
      context.strings.accountStatementRow,
      context.strings.accountStatementRowBody,
      AccountRoutes.activity,
    ),
    _support(),
    _terms(),
    _switchSide(
      ZlIcons.user,
      context.strings.accountSwitchToIndividualRow,
      context.strings.accountSwitchToIndividualRowBody,
      context.strings.accountSwitchToIndividualBody,
    ),
    _logout(),
  ];

  Widget? _kybBadge() {
    return switch (_business?.kyb.value?.status) {
      KybStatus.verified => ZlBadge.success(label: context.strings.kybStatusVerified),
      KybStatus.inReview => ZlBadge.pending(label: context.strings.kybStatusUnderReview),
      _ => null,
    };
  }

  _MenuItem _push(ZlIcons icon, String title, String subtitle, String route) =>
      _MenuItem(icon, title, subtitle, (context) => context.push(route));

  _MenuItem _beneficiaries() => _push(
    ZlIcons.users,
    context.strings.accountBeneficiariesRow,
    context.strings.accountBeneficiariesRowBody,
    AccountRoutes.beneficiaries,
  );

  _MenuItem _security() => _push(
    ZlIcons.lock,
    context.strings.accountSecurityRow,
    context.strings.accountSecurityRowBody,
    AccountRoutes.security,
  );

  _MenuItem _bankAccount() => _push(
    ZlIcons.bank,
    context.strings.accountBankAccountRow,
    context.strings.accountBankAccountRowBody,
    AccountRoutes.bankAccounts,
  );

  _MenuItem _notification() => _push(
    ZlIcons.bell,
    context.strings.accountNotificationRow,
    context.strings.accountNotificationRowBody,
    AccountRoutes.notificationSettings,
  );

  _MenuItem _support() => _MenuItem(
    ZlIcons.headset,
    context.strings.accountSupportRow,
    context.strings.accountSupportRowBody,
    (context) => ZlSupport.open(),
  );

  _MenuItem _terms() => _MenuItem(
    ZlIcons.document,
    context.strings.accountTermsAndPrivacyRow,
    context.strings.accountTermsRowBody,
    showLegalSheet,
  );

  // TODO(design): N140 what Switch to Zolan Business and Switch to Zolan Individual do (a log out sheet that says what switching does stands in, the other side is a separate account)
  _MenuItem _switchSide(ZlIcons icon, String title, String subtitle, String sheetBody) =>
      _MenuItem(icon, title, subtitle, (context) => showSwitchAccountSheet(context, title: title, body: sheetBody));

  _MenuItem _logout() => _MenuItem(
    ZlIcons.logout,
    context.strings.accountLogoutRow,
    context.strings.accountLogoutRowBody,
    showLogoutSheet,
    isDestructive: true,
  );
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
  const _MenuItem(ZlIcons this.icon, this.title, this.subtitle, this.onTap, {this.isDestructive = false, this.badge})
    : asset = null;

  const _MenuItem.asset(AccountAsset this.asset, this.title, this.subtitle, this.onTap)
    : icon = null,
      isDestructive = false,
      badge = null;

  final ZlIcons? icon;
  final AccountAsset? asset;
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
            asset: items[i].asset,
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
