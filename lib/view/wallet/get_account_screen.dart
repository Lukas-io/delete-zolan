import 'package:flutter/material.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/widgets/bar/zl_large_title.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/wallet/account_request_controller.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/core/validation/zl_bvn.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/wallet/wallet_group.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';
import 'package:zolan/view/wallet/widgets/wallet_art_sheet_body.dart';

class GetAccountScreen extends StatefulWidget {
  const GetAccountScreen({super.key, required this.currency});

  final Currency currency;

  @override
  State<GetAccountScreen> createState() => _GetAccountScreenState();
}

class _GetAccountScreenState extends State<GetAccountScreen> with ZlNoticeListener<GetAccountScreen> {
  late final String _tag = identityHashCode(this).toString();
  final FocusNode _bvnFocus = FocusNode();
  late final AccountRequestController _request = Get.put(
    AccountRequestController(widget.currency, Get.find<WalletController>()),
    tag: _tag,
  );

  @override
  void initState() {
    super.initState();
    listenForNotices(_request.notice);
  }

  @override
  void dispose() {
    _bvnFocus.dispose();
    Get.delete<AccountRequestController>(tag: _tag);
    super.dispose();
  }

  Future<void> _submit() async {
    final created = await _request.createAccount();
    if (created && mounted && widget.currency.needsBvn) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return widget.currency.needsBvn ? _bvnForm() : _requestSheet();
  }

  String? get _bvnError {
    final isEditing = _bvnFocus.hasFocus;
    final validation = _request.bvnValidation;
    if (isEditing || _request.bvn.value.isEmpty || validation.isValid) return null;
    return validation.message;
  }

  Widget _bvnForm() {
    final c = context.colors;
    return ZlScaffold(
      appBar: const ZlAppBar(),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        children: [
          ZlLargeTitle(WalletCopy.bvnTitle, style: context.type.h4),
          const SizedBox(height: ZlSpace.s2),
          Text(WalletCopy.bvnBody, style: context.type.body.copyWith(color: c.inkSubtle)),
          const SizedBox(height: ZlSpace.s6),
          ListenableBuilder(
            listenable: _bvnFocus,
            builder: (context, _) => Obx(
              () => ZlTextField(
                label: WalletCopy.bvnLabel,
                placeholder: WalletCopy.bvnPlaceholder,
                focusNode: _bvnFocus,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                maxLength: ZlBvn.length,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: _request.setBvn,
                onSubmitted: (_) => _request.canSubmit ? _submit() : null,
                autofocus: true,
                error: _bvnError,
              ),
            ),
          ),
        ],
      ).zlEnter(context),
      bottom: Obx(
        () => ZlButton(
          label: WalletCopy.verify,
          onPressed: _request.canSubmit ? _submit : null,
          isLoading: _request.isSubmitting.value,
        ),
      ),
    );
  }

  Widget _requestSheet() {
    return ZlSheet(
      onClose: context.pop,
      child: Obx(
        () => ZlMorph(
          child: ZlHandoff(
            value: _request.isCreated.value,
            sizesToActive: true,
            scales: true,
            child: _request.isCreated.value
                ? WalletArtSheetBody(
                    art: WalletArtKind.success,
                    title: WalletCopy.accountCreatedTitle,
                    body: WalletCopy.accountCreatedBody(widget.currency),
                    primaryLabel: Copy.done,
                    onPrimary: context.pop,
                  )
                : WalletArtSheetBody(
                    art: WalletArtKind.bank,
                    title: WalletCopy.requestAccountTitle(widget.currency),
                    body: WalletCopy.requestAccountBody(widget.currency),
                    primaryLabel: WalletCopy.requestAccountButton,
                    onPrimary: _submit,
                    isPrimaryLoading: _request.isSubmitting.value,
                    bodyMaxWidth: WalletArtSheetBody.narrowBodyWidth,
                  ),
          ),
        ),
      ),
    );
  }
}
