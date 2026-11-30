import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/home/kyc_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/home_copy.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_notice.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/core/validation/zl_nin.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/design/widgets/zl_field_sensitivity.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/home/widgets/home_assets.dart';

class KycScreen extends StatefulWidget {
  const KycScreen({super.key});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  static const double _artWidth = 120;
  static const double _artHeight = 110;

  final KycController _kyc = Get.find<KycController>();

  void _close() {
    if (context.canPop()) context.pop();
  }

  // TODO(api): F7 the Dojah widget opens here, the questionnaire follows the identity check
  Future<void> _submit() async {
    if (!await _kyc.submit() || !mounted) return;
    final isDone = await context.push<bool>(HomeRoutes.kycQuestions);
    if (isDone == true && mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = _kyc.state.value;
      final status = _kyc.kyc.value;
      final isReady = state == LoadState.loaded;
      return ZlScaffold(
        appBar: const ZlAppBar(),
        bottom: isReady ? _action(status) : null,
        body: ZlHandoff(
          value: isReady ? (status.canMoveMoney, status.isInReview) : state,
          child: switch (state) {
            LoadState.loaded => _content(status),
            LoadState.failed => ZlStateCard(onAction: _kyc.load),
            _ => const ZlContentSpinner(),
          },
        ),
      );
    });
  }

  Widget _action(KycState status) {
    if (status.canMoveMoney || status.isInReview) return ZlButton(label: Copy.done, onPressed: _close);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ZlTextField(
          label: HomeCopy.ninLabel,
          placeholder: HomeCopy.ninPlaceholder,
          sensitivity: ZlFieldSensitivity.personal,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          maxLength: ZlNin.length,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: _kyc.setNin,
        ),
        const SizedBox(height: ZlSpace.s3),
        Obx(() {
          final message = _kyc.error.value;
          if (message == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: ZlSpace.s3),
            child: ZlNotice(message: message, tone: ZlNoticeTone.danger),
          );
        }),
        Obx(
          () => ZlButton(
            label: HomeCopy.verify,
            isLoading: _kyc.isSubmitting.value,
            onPressed: _kyc.canSubmit ? _submit : null,
          ),
        ),
      ],
    );
  }

  Widget _content(KycState status) {
    final c = context.colors;
    final (title, body) = status.canMoveMoney
        ? (HomeCopy.kycVerifiedTitle, HomeCopy.kycVerifiedBody)
        : status.isInReview
        ? (status.status.label, HomeCopy.kycPendingBody)
        : (HomeCopy.verifyTitle, HomeCopy.verifyBody);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(HomeAssets.verifyAccount, width: _artWidth, height: _artHeight, fit: BoxFit.cover),
            const SizedBox(height: ZlSpace.s6),
            Text(title, textAlign: TextAlign.center, style: context.type.h4),
            const SizedBox(height: ZlSpace.s1),
            Text(
              body,
              textAlign: TextAlign.center,
              style: context.type.bodyMedium.copyWith(color: c.inkMuted),
            ),
          ],
        ).zlEnter(context),
      ),
    );
  }
}
