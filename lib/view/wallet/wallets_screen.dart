import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/wallet/wallet_group.dart';

class WalletsScreen extends StatefulWidget {
  const WalletsScreen({super.key});

  @override
  State<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends State<WalletsScreen> {
  static const Map<WalletGroup, List<Currency>> _order = {
    WalletGroup.cash: [Currency.ngn, Currency.usd, Currency.eur, Currency.gbp],
    WalletGroup.stablecoin: [Currency.usdt, Currency.usdc],
  };

  final WalletController _wallets = Get.find<WalletController>();

  @override
  void initState() {
    super.initState();
    _wallets.load(isQuiet: _wallets.wallets.isNotEmpty);
  }

  void _open(Currency currency) => context.pushReplacement(WalletRoutes.walletDetailOf(currency.code));

  @override
  Widget build(BuildContext context) {
    return ZlSheet(
      title: WalletCopy.walletsTitle,
      onClose: context.pop,
      child: Obx(() {
        final state = _wallets.state.value;
        if (state == LoadState.failed) {
          return ZlStateCard(title: WalletCopy.loadFailed, onAction: _wallets.load);
        }
        if (_wallets.wallets.isEmpty) return const SizedBox(height: 240, child: ZlContentSpinner());
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final entry in _order.entries) ...[
              _GroupHeading(entry.key.label),
              for (var i = 0; i < entry.value.length; i++)
                ZlListRow(
                  leading: ZlFlag.currency(entry.value[i], size: ZlSize.flagLeading),
                  title: WalletCopy.walletName(entry.value[i]),
                  subtitle: _wallets.walletOf(entry.value[i]).balance.formatted,
                  showsDivider: i < entry.value.length - 1,
                  onTap: () => _open(entry.value[i]),
                ),
              const SizedBox(height: ZlSpace.s2),
            ],
          ],
        );
      }),
    ).shielded('wallets');
  }
}

class _GroupHeading extends StatelessWidget {
  const _GroupHeading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: ZlSpace.s2, bottom: ZlSpace.s1),
      child: Text(label, style: context.type.bodyMedium),
    );
  }
}
