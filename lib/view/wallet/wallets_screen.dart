import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:get/get.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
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

  List<Currency> _ranked(List<Currency> currencies) =>
      Wallet.ranked(currencies.map(_wallets.walletOf)).map((wallet) => wallet.currency).toList();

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
        final isLoading = _wallets.wallets.isEmpty;
        return ZlMorph(
          child: ZlHandoff(
            value: isLoading,
            sizesToActive: true,
            child: isLoading ? const SizedBox(height: 240, child: ZlContentSpinner()) : _list(),
          ),
        );
      }),
    ).shielded('wallets');
  }

  Widget _list() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var group = 0; group < _order.length; group++) ...[
          if (group > 0) const SizedBox(height: ZlSpace.group),
          _GroupHeading(_order.keys.elementAt(group).label),
          for (final currency in _ranked(_order.values.elementAt(group)))
            _WalletRow(
              currency: currency,
              balance: _wallets.walletOf(currency).balance.formatted,
              showsDivider: !(group == _order.length - 1 && currency == _ranked(_order.values.elementAt(group)).last),
              onTap: () => _open(currency),
            ),
        ],
      ],
    );
  }
}

class _GroupHeading extends StatelessWidget {
  const _GroupHeading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(label, style: context.type.bodyBold);
  }
}

class _WalletRow extends StatelessWidget {
  const _WalletRow({required this.currency, required this.balance, required this.showsDivider, required this.onTap});

  final Currency currency;
  final String balance;
  final bool showsDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final name = WalletCopy.walletName(currency);
    return Semantics(
      button: true,
      label: '$name, $balance',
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
                ZlFlag.currency(currency, size: ZlSize.flagLeading),
                const SizedBox(width: ZlSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodyBold),
                      Text(
                        balance,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.type.bodyMedium.copyWith(color: c.inkSubtle),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: ZlSpace.s3),
                ZlIcon(ZlIcons.chevronRight, color: c.inkPlaceholder),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
