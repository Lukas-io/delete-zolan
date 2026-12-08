import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:zolan/controller/account/two_factor_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/model/account/two_factor_setup.dart';
import 'package:zolan/view/account/two_factor/two_factor_key_field.dart';
import 'package:zolan/view/auth/widgets/auth_scaffold.dart';

class TwoFactorScanScreen extends StatelessWidget {
  const TwoFactorScanScreen({super.key});

  static const double _qrSize = 200;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TwoFactorController>();
    final TwoFactorSetup? setup = controller.setup.value;
    if (setup == null) return const SizedBox.shrink();
    return AuthScaffold(
      title: context.strings.twoFactorScanTitle,
      subtitle: Text(context.strings.twoFactorScanBody),
      bottom: ZlButton(
        label: context.strings.twoFactorContinueLabel,
        onPressed: () => context.push(AccountRoutes.twoFactorCode),
      ),
      children: [
        TwoFactorKeyField(secret: setup.secret, controller: controller),
        const SizedBox(height: ZlSpace.s6),
        Text(
          context.strings.twoFactorOrScan,
          textAlign: TextAlign.center,
          style: context.type.bodyBold.copyWith(color: context.colors.ink),
        ),
        const SizedBox(height: ZlSpace.s6),
        Center(
          child: QrImageView(
            data: setup.otpauthUri,
            size: _qrSize,
            padding: EdgeInsets.zero,
            semanticsLabel: context.strings.twoFactorOrScan,
          ),
        ),
      ],
    );
  }
}
