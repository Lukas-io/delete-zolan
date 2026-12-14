import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/controller/payment/recipient_form_controller.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/core/validation/zl_validation.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_route_focus.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/design/widgets/zl_upload_box.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';
import 'package:zolan/model/payment/corridor.dart';
import 'package:zolan/model/payment/payment_catalog.dart';
import 'package:zolan/model/payment/payout_currency.dart';
import 'package:zolan/view/payment/widgets/payment_catalog_gate.dart';
import 'package:zolan/view/payment/widgets/payment_or_divider.dart';
import 'package:zolan/view/payment/widgets/payment_page.dart';
import 'package:zolan/view/payment/widgets/payment_sheets.dart';
import 'package:zolan/view/payment/widgets/payment_toggle_row.dart';
import 'package:zolan/view/payment/widgets/recipient_text_field.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class RecipientDetailsScreen extends StatefulWidget {
  const RecipientDetailsScreen({super.key});

  @override
  State<RecipientDetailsScreen> createState() => _RecipientDetailsScreenState();
}

class _RecipientDetailsScreenState extends State<RecipientDetailsScreen> {
  final PaymentController _payment = Get.find<PaymentController>();
  final RecipientFormController _form = Get.find<RecipientFormController>();
  final FocusNode _numberFocus = FocusNode();
  late final List<Worker> _landings;

  void _confirmLanding(bool isBusy) {
    if (!isBusy && _form.accountName.value.isNotEmpty) ZlHaptics.landed();
  }

  @override
  void initState() {
    super.initState();
    _landings = [ever(_form.isResolvingName, _confirmLanding), ever(_form.isReadingQr, _confirmLanding)];
  }

  @override
  void dispose() {
    for (final worker in _landings) {
      worker.dispose();
    }
    _numberFocus.dispose();
    super.dispose();
  }

  ZlValidation _accountNumberCheck(String value) {
    return _form.corridor.accountNumberRule?.validate(value) ?? const ZlValidation.valid();
  }

  ZlValidation _walletIdCheck(String value) {
    return _form.corridor.walletIdRule?.validate(value) ?? const ZlValidation.valid();
  }

  ZlValidation _addressCheck(String value) {
    if (!_form.hasKnownNetwork) return ZlValidation.invalid(context.strings.securityAddressNetworkUnknown);
    return _form.validateAddress(value);
  }

  bool get _areFormatsValid {
    final corridor = _form.corridor;
    return switch (corridor.kind) {
      CorridorKind.wallet => _walletIdCheck(_form.accountId.value.trim()).isValid,
      CorridorKind.bank => _accountNumberCheck(_form.accountNumber.value.trim()).isValid,
      CorridorKind.stablecoin => _addressCheck(_form.valueOf(RecipientField.walletAddress)?.trim() ?? '').isValid,
      _ => true,
    };
  }

  void _focusNumberWhenReady() {
    final isReady = _form.bank.value != null && _form.accountType.value != null;
    if (isReady && _form.accountNumber.value.isEmpty && mounted) ZlRouteFocus.request(context, _numberFocus);
  }

  List<PaymentOption<String>> _optionsOf(RecipientField field) {
    return [
      for (final label in _form.optionsOf(field))
        PaymentOption(label: label, value: label, flagAsset: field == RecipientField.country ? _globe : null),
    ];
  }

  // TODO(design) N35: no flags are drawn for the euro countries, the globe stands in
  static const String _globe = 'assets/flags/globe.svg';

  bool _hasSearch(RecipientField field) => field == RecipientField.bankName || field == RecipientField.state;

  Future<void> _pickCountry(PaymentCatalog catalog) async {
    if (_form.corridor.kind == CorridorKind.euro) return _pick(RecipientField.country);
    final options = catalog.countriesOf(_form.channel);
    final picked = await showPaymentOptionSheet<PayoutCurrency>(
      context,
      title: context.strings.paymentSheetTitle(
        RecipientField.country.name,
        context.strings.paymentFieldLabel(RecipientField.country.name),
      ),
      selected: _form.selectedPayout,
      options: [for (final item in options) PaymentOption(label: item.country, value: item, flagAsset: item.flagAsset)],
    );
    if (picked != null) _form.choosePayout(picked);
  }

  Future<void> _pickCurrency(PaymentCatalog catalog) async {
    final picked = await showPaymentOptionSheet<String>(
      context,
      title: context.strings.paymentSheetTitle(
        RecipientField.currency.name,
        context.strings.paymentFieldLabel(RecipientField.currency.name),
      ),
      selected: _form.selectedPayout.code,
      options: [
        for (final item in catalog.stablecoins)
          PaymentOption(label: item.code, value: item.code, flagAsset: item.flagAsset),
      ],
    );
    if (picked != null) _form.setValue(RecipientField.currency, picked);
  }

  Future<void> _pick(RecipientField field) async {
    final picked = await showPaymentOptionSheet<String>(
      context,
      title: context.strings.paymentSheetTitle(field.name, context.strings.paymentFieldLabel(field.name)),
      selected: _form.valueOf(field),
      hasSearch: _hasSearch(field),
      options: _optionsOf(field),
    );
    if (picked == null) return;
    _form.setValue(field, picked);
    _focusNumberWhenReady();
  }

  Widget? _leadingOf(RecipientField field) {
    final isEuroCountry = _form.corridor.kind == CorridorKind.euro && field == RecipientField.country;
    if (isEuroCountry) {
      return _form.valueOf(field) == null ? null : const ZlFlag(asset: _globe, size: ZlSize.flagRow);
    }
    if (field == RecipientField.country || field == RecipientField.currency) {
      return ZlFlag(asset: _form.selectedPayout.flagAsset, size: ZlSize.flagRow);
    }
    return null;
  }

  VoidCallback _tapOf(PaymentCatalog catalog, RecipientField field) {
    return switch (field) {
      RecipientField.country => () => _pickCountry(catalog),
      RecipientField.currency => () => _pickCurrency(catalog),
      _ => () => _pick(field),
    };
  }

  Widget _selectField(PaymentCatalog catalog, RecipientField field) {
    return Obx(
      () => ZlSelectField(
        label: context.strings.paymentFieldLabel(field.name),
        value: _form.valueOf(field),
        placeholder: context.strings.paymentFieldPlaceholder(
          field.name,
          _form.corridor.kind.name,
          context.strings.paymentFieldLabel(field.name),
        ),
        leading: _leadingOf(field),
        onTap: _tapOf(catalog, field),
      ),
    );
  }

  bool _isLastText(RecipientField field) => _form.corridor.fields.lastWhere((item) => !item.isSelect) == field;

  Widget _textField(RecipientField field) {
    final isLast = _isLastText(field);
    return switch (field) {
      RecipientField.accountNumber => RecipientTextField(
        field: field,
        form: _form,
        focusNode: _numberFocus,
        isLast: isLast,
        validate: _accountNumberCheck,
        maxLength: _form.corridor.accountNumberRule?.maxLength,
        trailingBuilder: (context) =>
            _form.isResolvingName.value ? ZlSpinner(color: context.colors.inkSubtle, size: ZlSize.iconField) : null,
      ),
      RecipientField.walletId => RecipientTextField(
        field: field,
        form: _form,
        isLast: isLast,
        label: context.strings.paymentIdLabel(_payment.channel.name),
        placeholder: context.strings.paymentIdPlaceholder(_payment.channel.name),
        validate: _walletIdCheck,
      ),
      RecipientField.walletAddress => RecipientTextField(
        field: field,
        form: _form,
        isLast: isLast,
        validate: _addressCheck,
      ),
      _ => RecipientTextField(field: field, form: _form, isLast: isLast),
    };
  }

  Widget _fieldOf(PaymentCatalog catalog, RecipientField field) {
    return field.isSelect ? _selectField(catalog, field) : _textField(field);
  }

  @override
  Widget build(BuildContext context) {
    return PaymentCatalogGate(form: _form, builder: _content);
  }

  Widget _content(PaymentCatalog catalog) {
    return PaymentPage(
      title: context.strings.paymentDetailsTitle,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Obx(
            () => PaymentToggleRow(
              label: context.strings.paymentSaveBeneficiary,
              isOn: _form.savesRecipient.value,
              onChanged: _form.setSavesRecipient,
            ),
          ),
          const SizedBox(height: ZlSpace.s2),
          Obx(
            () => ZlButton(
              label: context.strings.commonContinueLabel,
              onPressed: _form.canContinueDetails && _areFormatsValid
                  ? () => context.push(PaymentRoutes.amountOf(_payment.channel.code))
                  : null,
            ),
          ),
        ],
      ),
      children: [
        Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final field in _form.corridor.fields) ...[
                _fieldOf(catalog, field),
                const SizedBox(height: ZlSpace.field),
              ],
            ],
          ),
        ),
        if (_form.corridor.kind == CorridorKind.wallet) ...[
          const PaymentOrDivider(),
          const SizedBox(height: ZlSpace.s4),
          ZlUploadBox(
            prompt: context.strings.paymentUploadQr,
            hint: context.strings.paymentUploadQrHint,
            onPick: _form.readQrCode,
          ),
        ],
        const SizedBox(height: ZlSpace.s4),
      ],
    );
  }
}
