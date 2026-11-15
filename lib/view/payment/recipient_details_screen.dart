import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/core/validation/zl_cny_payout.dart';
import 'package:zolan/core/validation/zl_nuban.dart';
import 'package:zolan/core/validation/zl_validation.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_route_focus.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_directory.dart';
import 'package:zolan/model/payment/payout_currency.dart';
import 'package:zolan/view/payment/widgets/payment_page.dart';
import 'package:zolan/view/payment/widgets/payment_sheets.dart';
import 'package:zolan/view/payment/widgets/payment_toggle_row.dart';
import 'package:zolan/view/payment/widgets/payment_upload_box.dart';

class RecipientDetailsScreen extends StatefulWidget {
  const RecipientDetailsScreen({super.key, required this.channel});

  final PaymentChannel channel;

  @override
  State<RecipientDetailsScreen> createState() => _RecipientDetailsScreenState();
}

class _RecipientDetailsScreenState extends State<RecipientDetailsScreen> {
  final PaymentController _payment = Get.find<PaymentController>();
  late final TextEditingController _number = TextEditingController(
    text: _payment.accountNumber.value,
  );
  late final TextEditingController _name = TextEditingController(
    text: _payment.accountName.value,
  );
  late final TextEditingController _id = TextEditingController(
    text: _payment.accountId.value,
  );
  final FocusNode _numberFocus = FocusNode();
  final FocusNode _idFocus = FocusNode();
  final List<Worker> _workers = [];

  bool get _isBank => widget.channel == PaymentChannel.bank;

  @override
  void initState() {
    super.initState();
    _workers.addAll([
      ever<String>(_payment.accountName, (value) => _sync(_name, value)),
      ever<String>(_payment.accountId, (value) => _sync(_id, value)),
    ]);
  }

  @override
  void dispose() {
    for (final worker in _workers) {
      worker.dispose();
    }
    _numberFocus.dispose();
    _idFocus.dispose();
    _number.dispose();
    _name.dispose();
    _id.dispose();
    super.dispose();
  }

  ZlValidation _accountNumberCheck(String value) {
    return switch (_payment.payout.value) {
      PayoutCurrency.ngn => ZlNuban.validate(value),
      PayoutCurrency.cny => ZlCnyPayout.validateAccount(value),
      _ => const ZlValidation.valid(),
    };
  }

  int get _accountNumberLimit => switch (_payment.payout.value) {
    PayoutCurrency.ngn => ZlNuban.length,
    _ => ZlCnyPayout.maxAccountLength,
  };

  String? _errorOf(FocusNode focus, String value, ZlValidation validation) {
    if (focus.hasFocus || value.isEmpty || validation.isValid) return null;
    return validation.message;
  }

  bool get _areFormatsValid {
    if (!_isBank) return ZlCnyPayout.validateWalletId(_payment.accountId.value.trim()).isValid;
    return _accountNumberCheck(_payment.accountNumber.value.trim()).isValid;
  }

  void _sync(TextEditingController controller, String value) {
    if (controller.text != value) controller.text = value;
  }

  Future<void> _pickCountry() async {
    final options = _isBank
        ? PayoutCurrency.values
        : const [PayoutCurrency.cny];
    final picked = await showPaymentOptionSheet<PayoutCurrency>(
      context,
      title: Copy.selectCountry,
      selected: _payment.payout.value,
      options: [
        for (final item in options)
          PaymentOption(
            label: item.country,
            value: item,
            flagAsset: item.flagAsset,
          ),
      ],
    );
    if (picked != null) _payment.choosePayout(picked);
  }

  void _focusNumberWhenReady() {
    final isReady = _payment.bank.value != null && _payment.accountType.value != null;
    if (isReady && _number.text.isEmpty && mounted) ZlRouteFocus.request(context, _numberFocus);
  }

  Future<void> _pickBank() async {
    final picked = await showPaymentOptionSheet<String>(
      context,
      title: PaymentCopy.selectBankTitle,
      selected: _payment.bank.value,
      hasSearch: true,
      options: [
        for (final bank in _payment.banks)
          PaymentOption(label: bank, value: bank),
      ],
    );
    if (picked == null) return;
    _payment.chooseBank(picked);
    _focusNumberWhenReady();
  }

  Future<void> _pickAccountType() async {
    final picked = await showPaymentOptionSheet<String>(
      context,
      title: PaymentCopy.selectAccountTypeTitle,
      selected: _payment.accountType.value,
      options: [
        for (final type in PaymentDirectory.accountTypes)
          PaymentOption(label: type, value: type),
      ],
    );
    if (picked == null) return;
    _payment.chooseAccountType(picked);
    _focusNumberWhenReady();
  }

  List<Widget> _bankFields() {
    return [
      Obx(
        () => ZlSelectField(
          label: PaymentCopy.bankName,
          value: _payment.bank.value,
          placeholder: PaymentCopy.bankPlaceholder,
          onTap: _pickBank,
        ),
      ),
      const SizedBox(height: ZlSpace.field),
      Obx(
        () => ZlSelectField(
          label: PaymentCopy.accountType,
          value: _payment.accountType.value,
          placeholder: PaymentCopy.accountTypePlaceholder,
          onTap: _pickAccountType,
        ),
      ),
      const SizedBox(height: ZlSpace.field),
      ListenableBuilder(
        listenable: _numberFocus,
        builder: (context, _) => Obx(() {
          final value = _payment.accountNumber.value.trim();
          return ZlTextField(
            label: PaymentCopy.accountNumber,
            placeholder: PaymentCopy.accountNumberPlaceholder,
            controller: _number,
            focusNode: _numberFocus,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: _accountNumberLimit,
            onChanged: _payment.setAccountNumber,
            error: _errorOf(_numberFocus, value, _accountNumberCheck(value)),
            trailing: _payment.isResolvingName.value
                ? ZlSpinner(
                    color: context.colors.inkSubtle,
                    size: ZlSize.iconField,
                  )
                : null,
          );
        }),
      ),
      const SizedBox(height: ZlSpace.field),
      _nameField(),
    ];
  }

  Widget _nameField() {
    return ZlTextField(
      label: PaymentCopy.accountName,
      placeholder: PaymentCopy.accountNamePlaceholder,
      controller: _name,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      onChanged: _payment.setAccountName,
    );
  }

  List<Widget> _walletFields() {
    return [
      ListenableBuilder(
        listenable: _idFocus,
        builder: (context, _) => Obx(() {
          final value = _payment.accountId.value.trim();
          return ZlTextField(
            label: PaymentCopy.idLabel(widget.channel),
            placeholder: PaymentCopy.idPlaceholder(widget.channel),
            controller: _id,
            focusNode: _idFocus,
            textInputAction: TextInputAction.next,
            onChanged: _payment.setAccountId,
            error: _errorOf(_idFocus, value, ZlCnyPayout.validateWalletId(value)),
          );
        }),
      ),
      const SizedBox(height: ZlSpace.field),
      _nameField(),
      const SizedBox(height: ZlSpace.field),
      const PaymentOrDivider(),
      const SizedBox(height: ZlSpace.field),
      Obx(
        () => PaymentUploadBox(
          onTap: _payment.readQrCode,
          isLoading: _payment.isReadingQr.value,
        ),
      ),
      const SizedBox(height: ZlSpace.s2),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return PaymentPage(
      title: PaymentCopy.detailsTitle,
      bottom: Obx(
        () => ZlButton(
          label: PaymentCopy.continueLabel,
          onPressed: _payment.canContinueDetails && _areFormatsValid
              ? () => context.push(PaymentRoutes.amountOf(widget.channel.code))
              : null,
        ),
      ),
      children: [
        Obx(
          () => ZlSelectField(
            label: PaymentCopy.recipientCountry,
            value: _payment.payout.value.country,
            leading: ZlFlag(
              asset: _payment.payout.value.flagAsset,
              size: ZlSize.flagRow,
            ),
            onTap: _pickCountry,
          ),
        ),
        const SizedBox(height: ZlSpace.field),
        ..._isBank ? _bankFields() : _walletFields(),
        const SizedBox(height: ZlSpace.s2),
        Obx(
          () => PaymentToggleRow(
            label: PaymentCopy.saveBeneficiary,
            isOn: _payment.savesRecipient.value,
            onChanged: _payment.setSavesRecipient,
          ),
        ),
        const SizedBox(height: ZlSpace.s4),
      ],
    );
  }
}
