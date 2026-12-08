import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/payment/recipient_form_controller.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/payment/payment_catalog.dart';

class PaymentCatalogGate extends StatelessWidget {
  const PaymentCatalogGate({super.key, required this.form, required this.builder});

  final RecipientFormController form;
  final Widget Function(PaymentCatalog catalog) builder;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final catalog = form.catalog.value;
      if (catalog != null) return builder(catalog);
      final isFailed = form.catalogState.value == LoadState.failed;
      return ZlScaffold(
        appBar: const ZlAppBar(),
        body: isFailed ? ZlStateCard(onAction: form.loadCatalog) : const ZlContentSpinner(),
      );
    });
  }
}
