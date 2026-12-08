import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/business_account_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/view/business/kyb/widgets/kyb_pickers.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';

class EditIndustryScreen extends StatefulWidget {
  const EditIndustryScreen({super.key});

  @override
  State<EditIndustryScreen> createState() => _EditIndustryScreenState();
}

class _EditIndustryScreenState extends State<EditIndustryScreen> with ZlNoticeListener<EditIndustryScreen> {
  final BusinessAccountController _business = Get.find<BusinessAccountController>();
  late final RxnString _selectedId = RxnString(_business.profile.value?.industryId);
  final RxBool _isSaving = false.obs;

  @override
  void initState() {
    super.initState();
    listenForNotices(_business.notice);
  }

  List<BusinessOption> get _industries => _business.options.value?.industries ?? const [];

  Future<void> _pick() {
    return pickKybOption(
      context,
      title: context.strings.accountIndustry,
      options: _industries,
      selectedId: _selectedId.value,
      isSearchable: true,
      onPicked: (id) => _selectedId.value = id,
    );
  }

  Future<void> _save() async {
    final id = _selectedId.value;
    if (id == null) return;
    _isSaving.value = true;
    final isSaved = await _business.saveIndustry(id);
    _isSaving.value = false;
    if (isSaved && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.accountChangeIndustryTitle),
      bottom: Obx(
        () => ZlButton(
          label: context.strings.accountSave,
          isLoading: _isSaving.value,
          onPressed: _selectedId.value == null ? null : _save,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        child: Align(
          alignment: Alignment.topCenter,
          child: Obx(
            () => ZlSelectField(
              label: context.strings.accountIndustry,
              placeholder: context.strings.accountSelectPlaceholder,
              value: _selectedId.value == null ? null : BusinessOptions.labelOf(_industries, _selectedId.value),
              onTap: _pick,
            ),
          ),
        ),
      ),
    );
  }
}
