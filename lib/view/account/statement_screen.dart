import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zolan/controller/account/statement_controller.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/security/zl_temp_files.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_date_picker.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';

class StatementScreen extends StatefulWidget {
  const StatementScreen({super.key});

  @override
  State<StatementScreen> createState() => _StatementScreenState();
}

class _StatementScreenState extends State<StatementScreen> with ZlNoticeListener<StatementScreen> {
  static final DateTime _earliest = DateTime(2020);

  final StatementController _statement = Get.find<StatementController>();
  final TextEditingController _startField = TextEditingController();
  final TextEditingController _endField = TextEditingController();

  @override
  void initState() {
    super.initState();
    listenForNotices(_statement.notice);
  }

  @override
  void dispose() {
    _startField.dispose();
    _endField.dispose();
    super.dispose();
  }

  Future<DateTime?> _pick({required DateTime initial, required DateTime first}) {
    return showZlDatePicker(context, initial: initial, first: first, last: DateTime.now());
  }

  Future<void> _pickStart() async {
    final picked = await _pick(initial: _statement.start.value ?? DateTime.now(), first: _earliest);
    if (picked == null) return;
    _statement.setStart(picked);
    _startField.text = ZlFormat.numericDate(picked);
    if (_statement.end.value == null) _endField.clear();
  }

  Future<void> _pickEnd() async {
    final start = _statement.start.value ?? _earliest;
    final picked = await _pick(initial: _statement.end.value ?? DateTime.now(), first: start);
    if (picked == null) return;
    _statement.setEnd(picked);
    _endField.text = ZlFormat.numericDate(picked);
  }

  Future<void> _download() async {
    final origin = _shareOrigin(context);
    final file = await _statement.export();
    if (file == null) return;
    try {
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], sharePositionOrigin: origin));
    } finally {
      await ZlTempFiles.discard(file);
    }
  }

  Widget _calendar(BuildContext context) =>
      ZlIcon(ZlIcons.calendar, size: ZlSize.iconField, color: context.colors.inkSubtle);

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.accountStatementOfAccount),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        children: [
          ZlTextField(
            label: context.strings.accountStartDate,
            placeholder: context.strings.accountDatePlaceholder,
            controller: _startField,
            leading: _calendar(context),
            onTap: _pickStart,
          ),
          const SizedBox(height: ZlSpace.field),
          ZlTextField(
            label: context.strings.accountEndDate,
            placeholder: context.strings.accountDatePlaceholder,
            controller: _endField,
            leading: _calendar(context),
            onTap: _pickEnd,
          ),
        ],
      ),
      bottom: Obx(
        () => ZlButton(
          label: context.strings.accountDownloadStatement,
          isLoading: _statement.isDownloading.value,
          onPressed: _statement.hasRange ? _download : null,
        ),
      ),
    );
  }

  Rect _shareOrigin(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Rect.fromLTWH(size.width / 2, size.height, 1, 1);
  }
}
