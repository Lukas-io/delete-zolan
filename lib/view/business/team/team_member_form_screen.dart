import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/business/team_controller.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/services/zl_countries.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_large_title.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/design/widgets/zl_option_sheet.dart';
import 'package:zolan/design/widgets/zl_phone_field.dart';
import 'package:zolan/design/widgets/zl_pickers.dart';
import 'package:zolan/design/widgets/zl_select_field.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/model/business/team_member.dart';
import 'package:zolan/model/common/zl_country.dart';
import 'package:zolan/view/business/team/widgets/team_role_picker.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';

class TeamMemberFormScreen extends StatefulWidget {
  const TeamMemberFormScreen({super.key, this.memberId});

  final String? memberId;

  @override
  State<TeamMemberFormScreen> createState() => _TeamMemberFormScreenState();
}

class _TeamMemberFormScreenState extends State<TeamMemberFormScreen> with ZlNoticeListener<TeamMemberFormScreen> {
  final TeamController _team = Get.find<TeamController>();
  late final TeamMember? _member = widget.memberId == null ? null : _team.memberById(widget.memberId!);
  late final TextEditingController _first = TextEditingController(text: _member?.firstName);
  late final TextEditingController _last = TextEditingController(text: _member?.lastName);
  late final TextEditingController _email = TextEditingController(text: _member?.email);
  late final TextEditingController _phone = TextEditingController(text: _member?.phone);
  late final ValueNotifier<ZlCountry> _country = ValueNotifier(ZlCountries.to.byDial(_member?.phoneDialCode));
  late final ValueNotifier<String?> _genderId = ValueNotifier(_member?.genderId);
  late final ValueNotifier<String?> _roleId = ValueNotifier(_member?.roleId);
  final RxBool _isSaving = false.obs;
  late final Listenable _fields = Listenable.merge([_first, _last, _email, _phone, _genderId, _roleId]);

  bool get _isEditing => _member != null;

  bool get _canSubmit =>
      [_first, _last, _email, _phone].every((field) => field.text.trim().isNotEmpty) &&
      _genderId.value != null &&
      _roleId.value != null;

  @override
  void initState() {
    super.initState();
    listenForNotices(_team.notice);
    _team.resetFieldErrors();
  }

  @override
  void dispose() {
    for (final controller in [_first, _last, _email, _phone]) {
      controller.dispose();
    }
    for (final notifier in [_country, _genderId, _roleId]) {
      notifier.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDialCode() async {
    final picked = await showZlCountrySheet(
      context,
      title: context.strings.commonSelectCountry,
      selected: _country.value,
      showsDial: true,
    );
    if (picked != null) _country.value = picked;
  }

  Future<void> _pickGender() async {
    final selected = _team.genders.firstWhereOrNull((option) => option.id == _genderId.value);
    final picked = await showZlOptionSheet<BusinessOption>(
      context,
      title: context.strings.teamGender,
      options: _team.genders,
      selected: selected,
      labelOf: (option) => option.label,
    );
    if (picked != null) _genderId.value = picked.id;
  }

  TeamMember get _draft => TeamMember(
    id: _member?.id ?? '',
    firstName: _first.text.trim(),
    lastName: _last.text.trim(),
    email: _email.text.trim(),
    phoneDialCode: _country.value.dial,
    phone: _phone.text.trim(),
    genderId: _genderId.value!,
    roleId: _roleId.value!,
    status: _member?.status ?? TeamMemberStatus.active,
  );

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    _isSaving.value = true;
    final isSaved = await (_isEditing ? _team.edit(_draft) : _team.add(_draft));
    _isSaving.value = false;
    if (!isSaved) {
      ZlHaptics.error();
      return;
    }
    ZlToast.success(_isEditing ? ZlL10n.strings.teamUpdated : ZlL10n.strings.teamAdded);
    if (mounted) context.pop();
  }

  Widget _textField(
    String label,
    TextEditingController controller,
    String field, {
    TextCapitalization capitalization = TextCapitalization.none,
    TextInputType? keyboardType,
  }) {
    return Obx(
      () => ZlTextField(
        label: label,
        placeholder: label,
        error: _team.fieldErrorOf(field),
        controller: controller,
        sensitivity: ZlFieldSensitivity.personal,
        textCapitalization: capitalization,
        keyboardType: keyboardType,
        textInputAction: TextInputAction.next,
        onChanged: (_) => _team.clearFieldError(field),
      ),
    );
  }

  Widget _spaced(Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: ZlSpace.s4),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      // TODO(design): N69 Add team member draws a progress bar, Edit does not
      appBar: const ZlAppBar(),
      bottom: ListenableBuilder(
        listenable: _fields,
        builder: (context, _) => Obx(
          () => ZlButton(
            label: _isEditing ? context.strings.teamConfirm : context.strings.teamSubmit,
            isLoading: _isSaving.value,
            onPressed: _canSubmit ? _submit : null,
          ),
        ),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ZlLargeTitle(
              _isEditing ? context.strings.teamEditTitle : context.strings.teamAddTitle,
              style: context.type.h4,
            ).zlEnter(context),
            const SizedBox(height: ZlSpace.group),
            _spaced(
              _textField(
                context.strings.teamFirstName,
                _first,
                'firstName',
                capitalization: TextCapitalization.words,
                keyboardType: TextInputType.name,
              ),
            ),
            _spaced(
              _textField(
                context.strings.teamLastName,
                _last,
                'lastName',
                capitalization: TextCapitalization.words,
                keyboardType: TextInputType.name,
              ),
            ),
            _spaced(
              _textField(context.strings.teamEmailAddress, _email, 'email', keyboardType: TextInputType.emailAddress),
            ),
            _spaced(
              ValueListenableBuilder<ZlCountry>(
                valueListenable: _country,
                builder: (context, country, _) => Obx(
                  () => ZlPhoneField(
                    label: context.strings.teamPhoneNumber,
                    placeholder: context.strings.teamPhonePlaceholder,
                    error: _team.fieldErrorOf('phone'),
                    controller: _phone,
                    country: country,
                    onDialTap: _pickDialCode,
                    sensitivity: ZlFieldSensitivity.personal,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => _team.clearFieldError('phone'),
                  ),
                ),
              ),
            ),
            _spaced(
              ValueListenableBuilder<String?>(
                valueListenable: _genderId,
                builder: (context, genderId, _) => ZlSelectField(
                  label: context.strings.teamGender,
                  value: genderId == null ? null : _team.genderLabel(genderId),
                  placeholder: context.strings.teamGender,
                  onTap: _pickGender,
                ),
              ),
            ),
            ValueListenableBuilder<String?>(
              valueListenable: _roleId,
              builder: (context, roleId, _) => Obx(
                () => TeamRolePicker(
                  roles: _team.roles.toList(),
                  selectedId: roleId,
                  onSelected: (id) => _roleId.value = id,
                ),
              ),
            ),
            const SizedBox(height: ZlSpace.s6),
          ],
        ),
      ),
    );
  }
}
