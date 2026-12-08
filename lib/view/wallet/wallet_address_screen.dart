import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/controller/wallet/wallet_address_controller.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/validation/zl_validation.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_copy_action.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_radio_row.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/wallet/deposit_info.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class WalletAddressScreen extends StatelessWidget {
  const WalletAddressScreen({super.key});

  static const double _qrSize = 200;
  static const double _qrBadge = 48;

  Future<void> _pickNetwork(BuildContext context, WalletAddressController controller) {
    return showZlSheet<void>(
      context,
      title: context.strings.walletSelectNetwork,
      builder: (sheetContext) => Obx(() {
        final info = controller.info.value!;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < info.networks.length; i++)
              ZlRadioRow(
                label: info.networks[i].name,
                leading: SvgPicture.asset(info.networks[i].iconAsset, width: ZlSize.iconBar, height: ZlSize.iconBar),
                isSelected: info.networks[i] == info.network,
                showsDivider: i < info.networks.length - 1,
                onTap: () {
                  controller.selectNetwork(info.networks[i]);
                  sheetContext.pop();
                },
              ),
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WalletAddressController>();
    final info = controller.info;
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.walletAddAddressTitle(controller.currency.code)),
      body: Obx(() {
        final state = controller.state.value;
        final deposit = info.value;
        return ZlHandoff(
          value: deposit == null ? state : LoadState.loaded,
          child: deposit != null
              ? _Content(
                  controller: controller,
                  deposit: deposit,
                  onPickNetwork: () => _pickNetwork(context, controller),
                )
              : state == LoadState.failed
              ? ZlStateCard(onAction: controller.retry)
              : const ZlContentSpinner(),
        );
      }),
      bottom: Obx(() {
        final deposit = info.value;
        final isReady = deposit != null && _check(deposit).isValid && !controller.isSwitching.value;
        return ZlCopyAction(
          value: deposit?.address ?? '',
          builder: (context, isCopied, copy) => ZlButton(
            label: isCopied ? context.strings.walletAddressCopied : context.strings.walletCopyAddress,
            leading: isCopied ? ZlIcons.check : null,
            variant: ZlButtonVariant.gray,
            swapsLabel: true,
            onPressed: isReady ? copy : null,
          ),
        );
      }),
    ).shielded('wallet_address');
  }

  static ZlValidation _check(DepositInfo deposit) => deposit.network.addressRule.validate(deposit.address);
}

class _Content extends StatelessWidget {
  const _Content({required this.controller, required this.deposit, required this.onPickNetwork});

  final WalletAddressController controller;
  final DepositInfo deposit;
  final VoidCallback onPickNetwork;

  @override
  Widget build(BuildContext context) {
    final currency = controller.currency;
    final check = WalletAddressScreen._check(deposit);
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
      children: [
        const SizedBox(height: ZlSpace.s4),
        Obx(
          () => AnimatedOpacity(
            opacity: controller.isSwitching.value ? 0.4 : 1,
            duration: ZlMotion.of(context, ZlMotion.quick),
            child: ZlHandoff(
              value: deposit.address,
              sizesToActive: true,
              child: check.isValid
                  ? _Address(currency: currency, address: deposit.address)
                  : _Invalid(message: check.message ?? ''),
            ),
          ),
        ),
        const SizedBox(height: ZlSpace.s6),
        ZlSelectField(
          value: deposit.network.name,
          leading: SvgPicture.asset(deposit.network.iconAsset, width: ZlSize.iconField, height: ZlSize.iconField),
          onTap: onPickNetwork,
        ),
        const SizedBox(height: ZlSpace.s4),
        ZlDetailCard(
          rows: [
            ZlDetailRow(
              label: context.strings.walletMinimumDeposit,
              value: ZlFormat.symbolAmount(deposit.minimumDeposit),
            ),
            ZlDetailRow(
              label: context.strings.walletTransactionFee,
              value: context.strings.walletFeeValue(deposit.feePercent),
            ),
            ZlDetailRow(
              label: context.strings.walletRate,
              value: context.strings.walletRateValue(currency.code, deposit.rate.formatted),
            ),
            ZlDetailRow(
              label: context.strings.walletDuration,
              value: context.strings.walletDurationValue(deposit.maxSeconds),
              showsDivider: false,
            ),
          ],
        ),
      ],
    );
  }
}

class _Address extends StatelessWidget {
  const _Address({required this.currency, required this.address});

  final Currency currency;
  final String address;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            QrImageView(
              data: address,
              size: WalletAddressScreen._qrSize,
              padding: EdgeInsets.zero,
              eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: c.ink),
              dataModuleStyle: QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: c.ink),
            ),
            ZlFlag.currency(currency, size: WalletAddressScreen._qrBadge),
          ],
        ),
        const SizedBox(height: ZlSpace.s4),
        Text(
          address,
          textAlign: TextAlign.center,
          style: context.type.body.copyWith(color: c.inkSubtle),
        ),
      ],
    );
  }
}

class _Invalid extends StatelessWidget {
  const _Invalid({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ZlSpace.s6),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: context.type.body.copyWith(color: context.colors.danger),
      ),
    );
  }
}
