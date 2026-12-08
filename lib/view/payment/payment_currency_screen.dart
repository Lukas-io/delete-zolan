import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/controller/payment/recipient_form_controller.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_large_title.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/model/payment/corridor.dart';
import 'package:zolan/model/payment/payout_currency.dart';
import 'package:zolan/model/payment/payment_catalog.dart';
import 'package:zolan/view/payment/widgets/payment_catalog_gate.dart';
import 'package:zolan/view/payment/widgets/payment_search_field.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class PaymentCurrencyScreen extends StatefulWidget {
  const PaymentCurrencyScreen({super.key});

  @override
  State<PaymentCurrencyScreen> createState() => _PaymentCurrencyScreenState();
}

class _PaymentCurrencyScreenState extends State<PaymentCurrencyScreen> {
  final PaymentController _payment = Get.find<PaymentController>();
  final RecipientFormController _form = Get.find<RecipientFormController>();
  String _query = '';

  Map<CorridorGroup, List<PayoutCurrency>> _visible(PaymentCatalog catalog) {
    final needle = _query.trim().toLowerCase();
    final groups = <CorridorGroup, List<PayoutCurrency>>{};
    catalog.groups.forEach((group, currencies) {
      final matches = [
        for (final item in currencies)
          if (needle.isEmpty ||
              item.code.toLowerCase().contains(needle) ||
              item.name.toLowerCase().contains(needle) ||
              item.country.toLowerCase().contains(needle))
            item,
      ];
      if (matches.isNotEmpty) groups[group] = matches;
    });
    return groups;
  }

  void _pick(PayoutCurrency currency) {
    ZlHaptics.selectionChanged();
    _form.choosePayout(currency);
    context.push(PaymentRoutes.recipientDetailsOf(_payment.channel.code));
  }

  List<Widget> _group(CorridorGroup group, List<PayoutCurrency> currencies) {
    return [
      Text(
        context.strings.paymentGroupTitle(group.name),
        style: context.type.bodyMedium.copyWith(color: context.colors.inkSubtle),
      ),
      const SizedBox(height: ZlSpace.s2),
      for (final currency in currencies)
        ZlListRow(
          title: currency.code,
          subtitle: currency.name,
          leading: ZlFlag(asset: currency.flagAsset, size: ZlSize.flagLeading),
          showsChevron: false,
          onTap: () => _pick(currency),
        ),
      const SizedBox(height: ZlSpace.s4),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return PaymentCatalogGate(form: _form, builder: _content);
  }

  Widget _content(PaymentCatalog catalog) {
    final visible = _visible(catalog);
    return ZlScaffold(
      appBar: const ZlAppBar(),
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ZlLargeTitle(context.strings.paymentCurrencyTitle, style: context.type.h4).zlEnter(context),
                  const SizedBox(height: ZlSpace.group),
                  PaymentSearchField(
                    placeholder: context.strings.paymentCurrencySearchPlaceholder,
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  const SizedBox(height: ZlSpace.s5),
                ],
              ),
            ),
          ),
          if (visible.isEmpty)
            // TODO(design) N37: the No result frame reuses the recipient empty copy, this body is a stand-in
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: ZlEmptyState(
                  title: context.strings.paymentNoCurrencyTitle,
                  body: context.strings.paymentNoCurrencyBody,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.only(left: ZlSpace.gutter, right: ZlSpace.gutter, bottom: ZlSpace.s6),
              sliver: SliverList.list(
                children: [for (final entry in visible.entries) ..._group(entry.key, entry.value)],
              ),
            ),
        ],
      ),
    );
  }
}
