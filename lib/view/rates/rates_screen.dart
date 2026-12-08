import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/controller/rates/rates_controller.dart';
import 'package:zolan/core/router/rates_routes.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_chip.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/rates/rate_currency.dart';
import 'package:zolan/view/rates/widgets/rate_sections.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class RatesScreen extends StatefulWidget {
  const RatesScreen({super.key});

  @override
  State<RatesScreen> createState() => _RatesScreenState();
}

class _RatesScreenState extends State<RatesScreen> {
  static const double _listMinHeight = 200;

  final RatesController _rates = Get.find<RatesController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _rates.load());
  }

  void _pickRegion(RateRegion? region) {
    if (region == _rates.region.value) return;
    ZlHaptics.selectionChanged();
    _rates.pickRegion(region);
  }

  void _open(RateCurrency currency) => context.push(RatesRoutes.calculatorOf(currency.code));

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.ratesTitle, showsBack: false, leadingTitle: true),
      body: ZlPullRefresh(
        onRefresh: _rates.reload,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: ZlSpace.s4, bottom: ZlSpace.s6),
          children: [
            _regions().zlEnter(context),
            const SizedBox(height: ZlSpace.s4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
              child: _list(),
            ).zlEnter(context, index: 1),
          ],
        ),
      ),
    );
  }

  Widget _regions() {
    return SizedBox(
      height: ZlSize.chip,
      child: Obx(() {
        final selected = _rates.region.value;
        // TODO(api): M6 / draft 36, the API has no region field, the Global, Africa and Asia tabs are client side
        return ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
          children: [
            ZlChip(
              label: context.strings.ratesAll,
              style: selected == null ? ZlChipStyle.active : ZlChipStyle.outlined,
              onTap: () => _pickRegion(null),
            ),
            for (final region in RateRegion.values) ...[
              const SizedBox(width: ZlSpace.s2h),
              ZlChip(
                label: RateSections.titleOf(context, region),
                style: selected == region ? ZlChipStyle.active : ZlChipStyle.outlined,
                onTap: () => _pickRegion(region),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _list() {
    return Obx(() {
      final sections = _rates.sections(only: _rates.region.value);
      final phase = sections.isNotEmpty ? LoadState.loaded : _rates.state.value;
      // TODO(design) N46: list loading and error states
      // TODO(design) N48: stale rates, some rates are weeks old (M6)
      return ZlHandoff(
        value: (phase, _rates.region.value),
        sizesToActive: true,
        scales: true,
        child: switch (phase) {
          LoadState.loaded => RateSections(sections: sections, onTap: _open),
          LoadState.failed => ZlStateCard(onAction: _rates.reload),
          _ => const SizedBox(height: _listMinHeight, child: ZlContentSpinner()),
        },
      );
    });
  }
}
