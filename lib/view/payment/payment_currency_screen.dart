import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payout_currency.dart';
import 'package:zolan/view/payment/widgets/payment_search_field.dart';

class PaymentCurrencyScreen extends StatefulWidget {
  const PaymentCurrencyScreen({super.key, required this.channel});

  final PaymentChannel channel;

  @override
  State<PaymentCurrencyScreen> createState() => _PaymentCurrencyScreenState();
}

class _PaymentCurrencyScreenState extends State<PaymentCurrencyScreen> {
  final PaymentController _payment = Get.find<PaymentController>();
  String _query = '';

  List<PayoutCurrency> get _visible {
    final needle = _query.trim().toLowerCase();
    return [
      for (final item in PayoutCurrency.values)
        if (needle.isEmpty ||
            item.code.toLowerCase().contains(needle) ||
            item.name.toLowerCase().contains(needle))
          item,
    ];
  }

  void _pick(PayoutCurrency currency) {
    _payment.choosePayout(currency);
    context.push(PaymentRoutes.recipientDetailsOf(widget.channel.code));
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return ZlScaffold(
      appBar: const ZlAppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Semantics(
              header: true,
              child: Text(PaymentCopy.currencyTitle, style: context.type.h4),
            ).zlEnter(context),
          ),
          const SizedBox(height: ZlSpace.group),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: PaymentSearchField(
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          const SizedBox(height: ZlSpace.s5),
          Expanded(
            child: visible.isEmpty
                ? const Center(
                    child: ZlEmptyState(
                      title: PaymentCopy.noCurrencyTitle,
                      body: PaymentCopy.noCurrencyBody,
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.only(
                      left: ZlSpace.gutter,
                      right: ZlSpace.gutter,
                      bottom: ZlSpace.s6,
                    ),
                    children: [
                      Text(
                        PaymentCopy.popularCurrency,
                        style: context.type.bodyMedium,
                      ),
                      const SizedBox(height: ZlSpace.s3),
                      for (var i = 0; i < visible.length; i++)
                        ZlListRow(
                          title: visible[i].code,
                          subtitle: visible[i].name,
                          leading: ZlFlag(
                            asset: visible[i].flagAsset,
                            size: ZlSize.flagLeading,
                          ),
                          showsChevron: false,
                          onTap: () => _pick(visible[i]),
                        ).zlEnter(context, index: i),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
