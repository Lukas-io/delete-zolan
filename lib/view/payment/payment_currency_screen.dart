import 'package:flutter/material.dart';
import 'package:zolan/design/widgets/bar/zl_large_title.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/controller/payment/recipient_form_controller.dart';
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
import 'package:zolan/model/payment/payout_currency.dart';
import 'package:zolan/view/payment/widgets/payment_search_field.dart';

class PaymentCurrencyScreen extends StatefulWidget {
  const PaymentCurrencyScreen({super.key});

  @override
  State<PaymentCurrencyScreen> createState() => _PaymentCurrencyScreenState();
}

class _PaymentCurrencyScreenState extends State<PaymentCurrencyScreen> {
  final PaymentController _payment = Get.find<PaymentController>();
  final RecipientFormController _form = Get.find<RecipientFormController>();
  String _query = '';

  List<PayoutCurrency> get _visible {
    final needle = _query.trim().toLowerCase();
    return [
      for (final item in PayoutCurrency.values)
        if (needle.isEmpty || item.code.toLowerCase().contains(needle) || item.name.toLowerCase().contains(needle))
          item,
    ];
  }

  void _pick(PayoutCurrency currency) {
    _form.choosePayout(currency);
    context.push(PaymentRoutes.recipientDetailsOf(_payment.channel.code));
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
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
                  ZlLargeTitle(PaymentCopy.currencyTitle, style: context.type.h4).zlEnter(context),
                  const SizedBox(height: ZlSpace.group),
                  PaymentSearchField(onChanged: (value) => setState(() => _query = value)),
                  const SizedBox(height: ZlSpace.s5),
                ],
              ),
            ),
          ),
          if (visible.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: ZlEmptyState(title: PaymentCopy.noCurrencyTitle, body: PaymentCopy.noCurrencyBody),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.only(left: ZlSpace.gutter, right: ZlSpace.gutter, bottom: ZlSpace.s6),
              sliver: SliverList.list(
                children: [
                  Text(PaymentCopy.popularCurrency, style: context.type.bodyMedium),
                  const SizedBox(height: ZlSpace.s3),
                  for (var i = 0; i < visible.length; i++)
                    ZlListRow(
                      title: visible[i].code,
                      subtitle: visible[i].name,
                      leading: ZlFlag(asset: visible[i].flagAsset, size: ZlSize.flagLeading),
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
