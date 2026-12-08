import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/kyc_flow_controller.dart';
import 'package:zolan/core/copy/kyc_copy.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_large_title.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_progress_bar.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/view/home/widgets/kyc_field_view.dart';

class KycScreen extends StatefulWidget {
  const KycScreen({super.key});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> with ZlNoticeListener<KycScreen> {
  final KycFlowController _flow = Get.find<KycFlowController>();

  @override
  void initState() {
    super.initState();
    listenForNotices(_flow.notice);
  }

  void _back() {
    if (!_flow.back() && context.canPop()) context.pop();
  }

  Future<void> _continue() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final isDone = await _flow.next();
    if (!isDone || !mounted) return;
    // TODO(design): N3 submitted, in review, approved and rejected screens, a toast and Home stand in
    ZlHaptics.success();
    ZlToast.success(KycCopy.submitted);
    context.pop(true);
  }

  Widget _content(BuildContext context) {
    final page = _flow.page;
    final fields = _flow.visibleFields;
    final body = page.body;
    return SingleChildScrollView(
      key: ValueKey(_flow.step.value),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZlLargeTitle(page.title, style: context.type.h4).zlEnter(context),
          if (body != null) ...[
            const SizedBox(height: ZlSpace.s1),
            Text(body, style: context.type.body.copyWith(color: context.colors.inkSubtle)).zlEnter(context, index: 1),
          ],
          const SizedBox(height: ZlSpace.s6),
          for (var i = 0; i < fields.length; i++) ...[
            KycFieldView(flow: _flow, field: fields[i]).zlEnter(context, index: i + 2),
            const SizedBox(height: ZlSpace.s4),
          ],
        ],
      ),
    );
  }

  Widget _action() {
    return ZlButton(
      label: _flow.page.actionLabel ?? KycCopy.continueLabel,
      isLoading: _flow.isSaving.value,
      onPressed: _flow.canContinue ? _continue : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Obx(() {
        final state = _flow.state.value;
        return ZlScaffold(
          appBar: _KycAppBar(flow: _flow, onBack: _back),
          bottom: state == LoadState.loaded ? _action() : null,
          body: switch (state) {
            LoadState.loaded => _content(context),
            LoadState.failed => ZlStateCard(onAction: _flow.load),
            _ => const ZlContentSpinner(),
          },
        );
      }),
    );
  }
}

class _KycAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _KycAppBar({required this.flow, required this.onBack});

  final KycFlowController flow;
  final VoidCallback onBack;

  @override
  Size get preferredSize => const Size.fromHeight(ZlSize.topBar);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ZlAppBar(
        onBack: onBack,
        bottom: flow.showsProgress && flow.state.value == LoadState.loaded
            ? Center(child: ZlProgressBar(value: flow.progress, bleed: 0))
            : null,
      ),
    );
  }
}
