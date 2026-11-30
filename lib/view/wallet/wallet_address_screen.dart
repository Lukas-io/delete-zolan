import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:zolan/controller/wallet/wallet_address_controller.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/core/validation/zl_crypto_address.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/model/common/crypto_network.dart';
import 'package:zolan/view/wallet/widgets/account_details_body.dart';

class WalletAddressScreen extends StatelessWidget {
  const WalletAddressScreen({super.key});

  static const double _qrSize = 200;
  static const double _qrBadge = 48;

  Future<void> _pickNetwork(BuildContext context, WalletAddressController controller) {
    return showZlSheet<void>(
      context,
      title: WalletCopy.selectNetwork,
      builder: (sheetContext) => Obx(
        () => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < controller.networks.length; i++)
              _NetworkRow(
                network: controller.networks[i],
                isSelected: controller.networks[i] == controller.network.value,
                showsDivider: i < controller.networks.length - 1,
                onTap: () {
                  controller.selectNetwork(controller.networks[i]);
                  sheetContext.pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WalletAddressController>();
    final c = context.colors;
    final currency = controller.currency;
    final check = ZlCryptoAddress.validate(address: controller.address, network: controller.network.value?.label);
    return ZlScaffold(
      appBar: ZlAppBar(title: WalletCopy.addAddressTitle(currency)),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        children: [
          const SizedBox(height: ZlSpace.s4),
          if (!check.isValid)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: ZlSpace.s6),
              child: Text(
                check.message ?? '',
                textAlign: TextAlign.center,
                style: context.type.body.copyWith(color: c.danger),
              ),
            )
          else ...[
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  QrImageView(
                    data: controller.address,
                    size: _qrSize,
                    padding: EdgeInsets.zero,
                    eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: c.ink),
                    dataModuleStyle: QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: c.ink),
                  ),
                  ZlFlag.currency(currency, size: _qrBadge),
                ],
              ),
            ),
            const SizedBox(height: ZlSpace.s4),
            Text(
              controller.address,
              textAlign: TextAlign.center,
              style: context.type.body.copyWith(color: c.inkSubtle),
            ),
          ],
          const SizedBox(height: ZlSpace.s6),
          Obx(
            () => ZlSelectField(value: controller.network.value?.name, onTap: () => _pickNetwork(context, controller)),
          ),
          const SizedBox(height: ZlSpace.s4),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: c.line),
              borderRadius: BorderRadius.circular(ZlRadius.card),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s4),
              child: Column(
                children: [
                  const ZlDetailRow(label: WalletCopy.minimumDeposit, value: WalletCopy.minimumDepositValue),
                  const ZlDetailRow(label: WalletCopy.transactionFee, value: WalletCopy.transactionFeeValue),
                  ZlDetailRow(label: WalletCopy.rate, value: WalletCopy.rateValue(currency)),
                  const ZlDetailRow(label: WalletCopy.duration, value: WalletCopy.durationValue, showsDivider: false),
                ],
              ),
            ),
          ),
        ],
      ),
      bottom: ZlButton(
        label: WalletCopy.copyAddress,
        variant: ZlButtonVariant.gray,
        onPressed: check.isValid
            ? () => copyToClipboard(WalletCopy.walletAddress, controller.address, toast: WalletCopy.addressCopied)
            : null,
      ),
    ).shielded('wallet_address');
  }
}

class _NetworkRow extends StatelessWidget {
  const _NetworkRow({required this.network, required this.isSelected, required this.showsDivider, required this.onTap});

  final CryptoNetwork network;
  final bool isSelected;
  final bool showsDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: isSelected,
      label: network.name,
      excludeSemantics: true,
      child: ZlPressable.row(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: showsDivider ? Border(bottom: BorderSide(color: c.line)) : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: ZlSpace.s4),
            child: Row(
              children: [
                Expanded(child: Text(network.name, style: context.type.bodyMedium)),
                _Radio(isSelected: isSelected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.isSelected});

  static const double _size = 20;
  static const double _dot = 8;

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: isSelected ? c.brand : c.line),
      ),
      child: isSelected
          ? Container(
              width: _dot,
              height: _dot,
              decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
            )
          : null,
    );
  }
}
