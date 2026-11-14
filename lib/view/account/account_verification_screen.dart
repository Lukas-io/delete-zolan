import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/model/account/verification_item.dart';
import 'package:zolan/view/account/widgets/account_rows.dart';
import 'package:zolan/view/account/widgets/account_svg_icon.dart';

class AccountVerificationScreen extends StatefulWidget {
  const AccountVerificationScreen({super.key});

  @override
  State<AccountVerificationScreen> createState() => _AccountVerificationScreenState();
}

class _AccountVerificationScreenState extends State<AccountVerificationScreen> {
  final AccountController _account = Get.find<AccountController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _account.refreshProfile());
  }

  Widget _icon(BuildContext context, VerificationKind kind) {
    final color = context.colors.brand;
    return switch (kind) {
      VerificationKind.id => ZlIcon(ZlIcons.idCard, color: color),
      VerificationKind.bvn => AccountSvgIcon(AccountAsset.bvn, color: color),
      VerificationKind.address => ZlIcon(ZlIcons.location, color: color),
    };
  }

  String _title(VerificationKind kind) => switch (kind) {
    VerificationKind.id => AccountCopy.idVerification,
    VerificationKind.bvn => AccountCopy.bvnVerification,
    VerificationKind.address => AccountCopy.addressVerification,
  };

  Widget _badge(VerificationStatus status) => switch (status) {
    VerificationStatus.done => const ZlBadge.success(label: AccountCopy.statusDone),
    VerificationStatus.inReview => const ZlBadge.pending(label: AccountCopy.statusInReview),
    VerificationStatus.notVerified => const ZlBadge(label: AccountCopy.statusNotVerified, tone: ZlBadgeTone.neutral),
  };

  VoidCallback? _onTap(VerificationItem item) {
    if (item.kind != VerificationKind.id || item.status != VerificationStatus.notVerified) return null;
    return () => context.push(HomeRoutes.kyc);
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(title: AccountCopy.verificationTitle),
      body: Obx(() {
        final items = _account.verification;
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            for (var i = 0; i < items.length; i++)
              AccountSimpleRow(
                title: _title(items[i].kind),
                leading: _icon(context, items[i].kind),
                trailing: _badge(items[i].status),
                onTap: _onTap(items[i]),
              ).zlEnter(context, index: i),
          ],
        );
      }),
    );
  }
}
