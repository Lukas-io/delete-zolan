import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/home/kyc_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/home_copy.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_notice.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/account/kyc_status.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _kyc.load());
  }

  void _close() {
    if (context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = _kyc.state.value;
      final status = _kyc.status.value;
      final isReady = state == LoadState.loaded;
      return ZlScaffold(
        appBar: const ZlAppBar(),
        bottom: isReady ? _action(status) : null,
        body: ZlHandoff(
          value: isReady ? status : state,
          child: switch (state) {
            LoadState.loaded => _content(status),
            LoadState.failed => ZlStateCard(onAction: _kyc.load),
            _ => const ZlContentSpinner(),
          },
        ),
      );
    });
  }

  Widget _action(KycStatus status) {
    if (status != KycStatus.unverified) return ZlButton(label: Copy.done, onPressed: _close);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Obx(() {
          final message = _kyc.error.value;
          if (message == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: ZlSpace.s3),
            child: ZlNotice(message: message, tone: ZlNoticeTone.danger),
          );
        }),
        Obx(() => ZlButton(label: HomeCopy.verify, isLoading: _kyc.isSubmitting.value, onPressed: _kyc.submit)),
      ],
    );
  }

  Widget _content(KycStatus status) {
    final c = context.colors;
    final (title, body) = switch (status) {
      KycStatus.unverified => (HomeCopy.verifyTitle, HomeCopy.verifyBody),
      KycStatus.pending => (KycStatus.pending.label, HomeCopy.kycPendingBody),
      KycStatus.verified => (HomeCopy.kycVerifiedTitle, HomeCopy.kycVerifiedBody),
    };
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
            Text(body, textAlign: TextAlign.center, style: context.type.bodyMedium.copyWith(color: c.inkMuted)),
          ],
        ).zlEnter(context),
      ),
    );
  }
}
