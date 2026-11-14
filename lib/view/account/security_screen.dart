import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/security_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_switch.dart';
import 'package:zolan/view/account/widgets/account_rows.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final security = Get.find<SecurityController>();
    final brand = context.colors.brand;
    return ZlScaffold(
      appBar: const ZlAppBar(title: AccountCopy.securityTitle),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          AccountSimpleRow(
            title: AccountCopy.changePassword,
            leading: ZlIcon(ZlIcons.lock, color: brand),
            onTap: () => context.push(AccountRoutes.changePassword),
          ).zlEnter(context),
          Obx(
            () => AccountSimpleRow(
              title: AccountCopy.loginWithPin,
              leading: ZlIcon(ZlIcons.key, color: brand),
              trailing: ZlSwitch(
                label: AccountCopy.loginWithPin,
                isOn: security.pinLoginEnabled.value,
                onChanged: security.setPinLogin,
              ),
              onTap: () => security.setPinLogin(!security.pinLoginEnabled.value),
            ),
          ).zlEnter(context, index: 1),
          AccountSimpleRow(
            title: AccountCopy.changePin,
            leading: ZlIcon(ZlIcons.dialpad, color: brand),
            onTap: () => context.push(AccountRoutes.changePin),
          ).zlEnter(context, index: 2),
        ],
      ),
    );
  }
}
