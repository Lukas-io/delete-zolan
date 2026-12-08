import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/security_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/copy/session_copy.dart';
import 'package:zolan/core/copy/two_factor_copy.dart';
import 'package:zolan/core/copy/lock_copy.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/core/security/zl_biometrics.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_pin_sheet.dart';
import 'package:zolan/design/widgets/zl_switch.dart';
import 'package:zolan/view/account/widgets/account_rows.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final SecurityController _security = Get.find<SecurityController>();

  @override
  void initState() {
    super.initState();
    unawaited(_security.refreshBiometrics());
  }

  Future<void> _togglePinLogin(bool value) async {
    if (value) return _security.setPinLogin(true);
    final isConfirmed = await showZlPinSheet<bool>(
      context,
      title: AccountCopy.pinLoginOffTitle,
      subtitle: AccountCopy.pinLoginOffBody,
      onSubmit: (pin) async {
        if (!await _security.confirmPin(pin)) return const ZlPinSheetResult.retry(SessionCopy.pinIncorrect);
        return const ZlPinSheetResult.done(true);
      },
    );
    if (isConfirmed ?? false) await _security.setPinLogin(false);
  }

  @override
  Widget build(BuildContext context) {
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
              title: LockCopy.logInWithPin,
              leading: ZlIcon(ZlIcons.key, color: brand),
              trailing: ZlSwitch(
                label: LockCopy.logInWithPin,
                isOn: _security.isPinLoginEnabled.value,
                onChanged: _security.isChangingPinLogin.value ? null : _togglePinLogin,
              ),
              onTap: _security.isChangingPinLogin.value
                  ? null
                  : () => _togglePinLogin(!_security.isPinLoginEnabled.value),
            ),
          ).zlEnter(context, index: 1),
          AccountSimpleRow(
            title: AccountCopy.changePin,
            leading: ZlIcon(ZlIcons.dialpad, color: brand),
            onTap: () => context.push(AccountRoutes.changePin),
          ).zlEnter(context, index: 2),
          Obx(() {
            if (!_security.isBiometricAvailable.value) return const SizedBox.shrink();
            final canChange = _security.isPinLoginEnabled.value && !_security.isChangingBiometrics.value;
            return AccountSimpleRow(
              title: _security.biometricTitle,
              leading: ZlIcon(
                _security.biometricKind == ZlBiometricKind.fingerprint ? ZlIcons.fingerprint : ZlIcons.faceId,
                color: brand,
              ),
              trailing: ZlSwitch(
                label: _security.biometricTitle,
                isOn: _security.isBiometricEnabled.value,
                onChanged: canChange ? _security.setBiometricUnlock : null,
              ),
              onTap: canChange ? () => _security.setBiometricUnlock(!_security.isBiometricEnabled.value) : null,
            );
          }).zlEnter(context, index: 3),
          Obx(() {
            final isOn = Get.find<SessionController>().user.value?.isAuthenticatorEnabled ?? false;
            return AccountSimpleRow(
              title: TwoFactorCopy.row,
              leading: ZlIcon(ZlIcons.shield, color: brand),
              trailing: isOn ? Text(TwoFactorCopy.rowOn, style: context.type.bodyMedium.copyWith(color: brand)) : null,
              showsChevron: !isOn,
              onTap: () => context.push(AccountRoutes.twoFactor),
            );
          }).zlEnter(context, index: 4),
          // TODO(off-design): hidden until the new design includes it
          // AccountSimpleRow(
          //   title: LockCopy.devicesRowTitle,
          //   leading: ZlIcon(ZlIcons.phone, color: brand),
          //   showsChevron: true,
          //   onTap: () => context.push(AccountRoutes.devices),
          // ).zlEnter(context, index: 3),
        ],
      ),
    );
  }
}
