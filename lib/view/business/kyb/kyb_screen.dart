import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/business/kyb_controller.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_step_pager.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_progress_bar.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/business/kyb_state.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/business/kyb/kyb_address_step.dart';
import 'package:zolan/view/business/kyb/kyb_documents_step.dart';
import 'package:zolan/view/business/kyb/kyb_overview_view.dart';
import 'package:zolan/view/business/kyb/kyb_owners_step.dart';
import 'package:zolan/view/business/kyb/kyb_profile_step.dart';
import 'package:zolan/view/business/kyb/kyb_verified_sheet.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';

class KybScreen extends StatefulWidget {
  const KybScreen({super.key});

  @override
  State<KybScreen> createState() => _KybScreenState();
}

class _KybScreenState extends State<KybScreen> with ZlNoticeListener<KybScreen> {
  final KybController _kyb = Get.find<KybController>();
  late final Worker _statusWatch;
  KybStatus? _lastStatus;

  @override
  void initState() {
    super.initState();
    listenForNotices(_kyb.notice);
    _statusWatch = ever<KybState?>(_kyb.kyb, _onKyb);
  }

  @override
  void dispose() {
    _statusWatch.dispose();
    super.dispose();
  }

  void _onKyb(KybState? state) {
    if (state == null) return;
    final wasInReview = _lastStatus == KybStatus.inReview;
    _lastStatus = state.status;
    if (wasInReview && state.status == KybStatus.verified && mounted) showKybVerifiedSheet(context);
  }

  void _leave() {
    if (context.canPop()) context.pop();
  }

  void _back() {
    if (!_kyb.back()) _leave();
  }

  Future<void> _continue() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final isSubmitted = await _kyb.next();
    if (!isSubmitted) {
      if (_kyb.hasFieldErrors) ZlHaptics.error();
      return;
    }
    ZlHaptics.success();
    ZlToast.success(ZlL10n.strings.kybSubmitted);
  }

  Widget _step() {
    return switch (_kyb.stepId) {
      KybStepIds.businessInfo => KybProfileStep(kyb: _kyb),
      KybStepIds.address => KybAddressStep(kyb: _kyb),
      KybStepIds.documents => KybDocumentsStep(kyb: _kyb),
      _ => KybOwnersStep(kyb: _kyb),
    };
  }

  Widget _flow() {
    return ZlScaffold(
      appBar: ZlAppBar(
        onBack: _back,
        bottom: ZlProgressBar(value: _kyb.progress),
      ),
      bottom: ZlButton(
        label: _kyb.isLastStep ? context.strings.kybSubmit : context.strings.kybContinueLabel,
        isLoading: _kyb.isSaving.value,
        onPressed: _kyb.canContinue ? _continue : null,
      ),
      body: ZlStepPager(
        turn: ZlPageTurn.step,
        index: _kyb.stepIndex.value,
        child: KeyedSubtree(key: ValueKey(_kyb.stepId), child: _step()),
      ),
    );
  }

  Widget _overview(KybState state) {
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.kybVerificationTitle, onBack: _leave),
      body: KybOverviewView(state: state),
    );
  }

  Widget _loading() {
    return ZlScaffold(
      appBar: ZlAppBar(onBack: _leave),
      body: const ZlContentSpinner(),
    );
  }

  Widget _failed() {
    return ZlScaffold(
      appBar: ZlAppBar(onBack: _leave),
      body: ZlStateCard(title: context.strings.kybLoadFailed, onAction: _kyb.load),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = _kyb.kyb.value;
      final loadState = _kyb.loadState.value;
      if (loadState == LoadState.failed && state == null) return _failed();
      if (state == null) return _loading();
      final isFlow = state.status.isOpenForEditing;
      return PopScope(
        canPop: !isFlow || _kyb.isFirstStep,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _back();
        },
        child: ZlSwap(value: isFlow, scaleFrom: 0.98, child: isFlow ? _flow() : _overview(state)),
      );
    });
  }
}
