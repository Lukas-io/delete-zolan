import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/design/motion/zl_morph.dart';
import 'package:zolan/controller/wallet/account_request_controller.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_radio_row.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/wallet/account_terms.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';
import 'package:zolan/view/wallet/widgets/wallet_art_sheet_body.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/format/money_format.dart';

class GetAccountScreen extends StatefulWidget {
  const GetAccountScreen({super.key});

  @override
  State<GetAccountScreen> createState() => _GetAccountScreenState();
}

class _GetAccountScreenState extends State<GetAccountScreen> with ZlNoticeListener<GetAccountScreen> {
  static const double _loadingHeight = 240;

  final AccountRequestController _request = Get.find<AccountRequestController>();

  @override
  void initState() {
    super.initState();
    listenForNotices(_request.notice);
  }

  Future<void> _pickType(AccountTerms terms) {
    return showZlSheet<void>(
      context,
      title: context.strings.walletSelectType,
      builder: (sheetContext) => Obx(
        () => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < terms.types.length; i++)
              ZlRadioRow(
                label: terms.types[i],
                isSelected: terms.types[i] == _request.type.value,
                showsDivider: i < terms.types.length - 1,
                onTap: () {
                  _request.selectType(terms.types[i]);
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
    return ZlSheet(
      onClose: context.pop,
      child: Obx(() {
        final terms = _request.terms.value;
        final step = _request.isCreated.value
            ? _RequestStep.created
            : terms == null
            ? (_request.state.value == LoadState.failed ? _RequestStep.failed : _RequestStep.loading)
            : _RequestStep.form;
        return ZlMorph(
          child: ZlHandoff(value: step, sizesToActive: true, scales: true, child: _body(step, terms)),
        );
      }),
    );
  }

  Widget _body(_RequestStep step, AccountTerms? terms) {
    final currency = _request.currency;
    return switch (step) {
      _RequestStep.loading => const SizedBox(height: _loadingHeight, child: ZlContentSpinner()),
      _RequestStep.failed => ZlStateCard(onAction: _request.load),
      _RequestStep.created => WalletArtSheetBody(
        art: WalletArtKind.success,
        title: context.strings.walletAccountCreatedTitle,
        body: context.strings.walletAccountCreatedBody(currency.code),
        primaryLabel: context.strings.commonDone,
        onPrimary: context.pop,
      ),
      _RequestStep.form => Obx(
        () => WalletArtSheetBody(
          art: WalletArtKind.bank,
          title: context.strings.walletRequestAccountTitle(currency.code),
          body: context.strings.walletRequestAccountBody(currency.code),
          primaryLabel: context.strings.walletRequestAccountButton(currency.code),
          onPrimary: _request.canSubmit ? _request.createAccount : null,
          isPrimaryLoading: _request.isSubmitting.value,
          bodyMaxWidth: WalletArtSheetBody.narrowBodyWidth,
          content: _form(terms!),
        ),
      ),
    };
  }

  Widget? _form(AccountTerms terms) {
    if (!terms.hasTypes && !terms.hasFees) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (terms.hasTypes)
          ZlSelectField(
            value: _request.type.value,
            placeholder: context.strings.walletSelectType,
            onTap: () => _pickType(terms),
          ),
        if (terms.hasTypes && terms.hasFees) const SizedBox(height: ZlSpace.s4),
        if (terms.hasFees)
          ZlDetailCard(
            rows: [
              ZlDetailRow(
                label: context.strings.walletMaintenanceFee,
                value: context.strings.walletMaintenanceFeeValue(ZlFormat.symbolAmount(terms.maintenanceFee!)),
              ),
              ZlDetailRow(
                label: context.strings.walletTransactionFee,
                value: context.strings.walletFeeRangeValue(
                  ZlFormat.wholeOrFraction(terms.minFeePercent!),
                  ZlFormat.wholeOrFraction(terms.maxFeePercent!),
                ),
                showsDivider: false,
              ),
            ],
          ),
      ],
    );
  }
}

enum _RequestStep { loading, failed, form, created }
