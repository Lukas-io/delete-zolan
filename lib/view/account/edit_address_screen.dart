import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/common/zl_form_errors.dart';
import 'package:zolan/core/services/zl_document_picker.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/design/widgets/zl_upload_box.dart';
import 'package:zolan/model/account/address_fields.dart';
import 'package:zolan/model/common/zl_notice.dart';
import 'package:zolan/model/kyc/kyc_upload.dart';
import 'package:zolan/view/account/widgets/photo_sheet.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class EditAddressScreen extends StatefulWidget {
  const EditAddressScreen({
    super.key,
    required this.initial,
    required this.onSave,
    required this.notice,
    this.fieldErrors,
  });

  final AddressFields? initial;
  final Future<bool> Function(AddressFields fields) onSave;
  final Rxn<ZlNotice> notice;
  final ZlFormErrors? fieldErrors;

  @override
  State<EditAddressScreen> createState() => _EditAddressScreenState();
}

class _EditAddressScreenState extends State<EditAddressScreen> with ZlNoticeListener<EditAddressScreen> {
  late final AddressFields? _current = widget.initial;
  late final TextEditingController _house = TextEditingController(text: _current?.houseNumber);
  late final TextEditingController _street = TextEditingController(text: _current?.street);
  late final TextEditingController _city = TextEditingController(text: _current?.city);
  late final TextEditingController _state = TextEditingController(text: _current?.state);
  late final TextEditingController _postal = TextEditingController(text: _current?.postalCode);
  final RxBool _isSaving = false.obs;
  late final Rxn<KycUpload> _bill = Rxn<KycUpload>(_current?.bill);
  late final Listenable _fields = Listenable.merge([_house, _street, _city, _state, _postal]);

  @override
  void initState() {
    super.initState();
    listenForNotices(widget.notice);
  }

  @override
  void dispose() {
    for (final controller in [_house, _street, _city, _state, _postal]) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _canSave => [_house, _street, _city, _state, _postal].every((field) => field.text.trim().isNotEmpty);

  Future<void> _pickBill() async {
    // TODO(design): N51 utility bill accepts PDF, JPEG or PNG, only images can be picked for now
    final path = await pickImagePath(ZlDocumentSource.library);
    if (path == null) return;
    _bill.value = KycUpload(name: path.split('/').last, sizeBytes: await File(path).length(), path: path);
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    _isSaving.value = true;
    final isSaved = await widget.onSave(
      AddressFields(
        houseNumber: _house.text.trim(),
        street: _street.text.trim(),
        city: _city.text.trim(),
        state: _state.text.trim(),
        postalCode: _postal.text.trim(),
        bill: _bill.value,
      ),
    );
    _isSaving.value = false;
    if (isSaved && mounted) context.pop();
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    TextInputType? type,
    TextInputAction action = TextInputAction.next,
    Iterable<String>? hints,
    String? errorField,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ZlSpace.s4),
      child: Obx(
        () => ZlTextField(
          label: label,
          placeholder: label,
          controller: controller,
          sensitivity: ZlFieldSensitivity.personal,
          keyboardType: type,
          textInputAction: action,
          autofillHints: hints,
          textCapitalization: TextCapitalization.words,
          error: errorField == null ? null : widget.fieldErrors?.fieldErrorOf(errorField),
          onChanged: errorField == null ? null : (_) => widget.fieldErrors?.clearFieldError(errorField),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.accountChangeAddressTitle),
      bottom: ListenableBuilder(
        listenable: _fields,
        builder: (context, _) => Obx(
          () => ZlButton(
            label: context.strings.accountSaveAddress,
            isLoading: _isSaving.value,
            onPressed: _canSave ? _save : null,
          ),
        ),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(context.strings.accountHouseNumber, _house, hints: const [AutofillHints.streetAddressLine1]),
              _field(context.strings.accountStreetName, _street, hints: const [AutofillHints.streetAddressLine2]),
              _field(context.strings.accountCity, _city, hints: const [AutofillHints.addressCity]),
              _field(context.strings.accountState, _state, hints: const [AutofillHints.addressState]),
              _field(
                context.strings.accountPostalCode,
                _postal,
                type: TextInputType.text,
                action: TextInputAction.done,
                hints: const [AutofillHints.postalCode],
                errorField: 'postalCode',
              ),
              ZlFieldLabel(context.strings.accountUtilityBill),
              const SizedBox(height: ZlSpace.s1),
              Obx(
                () => ZlUploadBox(
                  prompt: context.strings.accountUploadFile,
                  hint: context.strings.accountUploadFormats,
                  onPick: _pickBill,
                  fileName: _bill.value?.name,
                  fileSize: _bill.value?.sizeLabel,
                  onRemove: () => _bill.value = null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
