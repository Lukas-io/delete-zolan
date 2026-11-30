import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/account/user_address.dart';
import 'package:zolan/view/account/widgets/photo_sheet.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';

class EditAddressScreen extends StatefulWidget {
  const EditAddressScreen({super.key});

  @override
  State<EditAddressScreen> createState() => _EditAddressScreenState();
}

class _EditAddressScreenState extends State<EditAddressScreen> with ZlNoticeListener<EditAddressScreen> {
  final AccountController _account = Get.find<AccountController>();
  final UserAddress? _current = Get.find<SessionController>().user.value?.address;
  late final TextEditingController _house = TextEditingController(text: _current?.houseNumber);
  late final TextEditingController _street = TextEditingController(text: _current?.street);
  late final TextEditingController _city = TextEditingController(text: _current?.city);
  late final TextEditingController _state = TextEditingController(text: _current?.state);
  late final TextEditingController _postal = TextEditingController(text: _current?.postalCode);
  final RxBool _isSaving = false.obs;
  final RxnString _billName = RxnString();
  late final Listenable _fields = Listenable.merge([_house, _street, _city, _state, _postal]);

  @override
  void initState() {
    super.initState();
    listenForNotices(_account.notice);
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
    // TODO(design): N75 utility bill accepts PDF, JPEG or PNG, only images can be picked for now
    final path = await pickImagePath(ImageSource.gallery);
    if (path != null) _billName.value = path.split('/').last;
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    _isSaving.value = true;
    final isSaved = await _account.saveAddress(
      UserAddress(
        houseNumber: _house.text.trim(),
        street: _street.text.trim(),
        city: _city.text.trim(),
        state: _state.text.trim(),
        postalCode: _postal.text.trim(),
      ),
    );
    _isSaving.value = false;
    if (isSaved && mounted) context.pop();
  }

  Widget _field(String label, TextEditingController controller, {TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ZlSpace.s4),
      child: ZlTextField(
        label: label,
        placeholder: label,
        controller: controller,
        sensitivity: ZlFieldSensitivity.personal,
        keyboardType: type,
        textCapitalization: TextCapitalization.words,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(title: AccountCopy.changeAddressTitle),
      bottom: ListenableBuilder(
        listenable: _fields,
        builder: (context, _) => Obx(
          () =>
              ZlButton(label: AccountCopy.saveAddress, isLoading: _isSaving.value, onPressed: _canSave ? _save : null),
        ),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(AccountCopy.houseNumber, _house),
            _field(AccountCopy.streetName, _street),
            _field(AccountCopy.city, _city),
            _field(AccountCopy.state, _state),
            _field(AccountCopy.postalCode, _postal, type: TextInputType.text),
            ZlFieldLabel(AccountCopy.utilityBill),
            const SizedBox(height: ZlSpace.s1),
            Obx(() => _UploadBox(fileName: _billName.value, onTap: _pickBill)),
          ],
        ),
      ),
    );
  }
}

class _UploadBox extends StatelessWidget {
  const _UploadBox({required this.fileName, required this.onTap});

  final String? fileName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: AccountCopy.uploadFile,
      excludeSemantics: true,
      child: ZlPressable.row(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: ZlSpace.s5, horizontal: ZlSpace.s4),
          decoration: BoxDecoration(
            color: c.surface1,
            borderRadius: BorderRadius.circular(ZlRadius.md),
            border: Border.all(color: c.control),
          ),
          child: Column(
            children: [
              ZlIcon(ZlIcons.upload, color: c.brand),
              const SizedBox(height: ZlSpace.s2),
              Text(fileName ?? AccountCopy.uploadFile, style: context.type.bodyMedium, maxLines: 1),
              if (fileName == null)
                Text(AccountCopy.uploadFormats, style: context.type.small.copyWith(color: c.inkSubtle)),
            ],
          ),
        ),
      ),
    );
  }
}
