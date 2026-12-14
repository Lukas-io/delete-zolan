import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/rates/rates_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_insets.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_chip.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/rates/rate_currency.dart';
import 'package:zolan/view/rates/widgets/rate_sections.dart';

Future<RateCurrency?> showRateCurrencySheet(BuildContext context) {
  return showZlSheet<RateCurrency>(
    context,
    title: context.strings.ratesSendToWhichCurrency,
    builder: (sheetContext) => _RateCurrencySheetBody(onPicked: (currency) => sheetContext.pop(currency)),
  );
}

class _RateCurrencySheetBody extends StatefulWidget {
  const _RateCurrencySheetBody({required this.onPicked});

  final ValueChanged<RateCurrency> onPicked;

  @override
  State<_RateCurrencySheetBody> createState() => _RateCurrencySheetBodyState();
}

class _RateCurrencySheetBodyState extends State<_RateCurrencySheetBody> {
  static const double _heightFactor = 0.78;
  static const double _chromeHeight = 100;

  final RatesController _rates = Get.find<RatesController>();
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  double _bodyHeight(BuildContext context) {
    final target = MediaQuery.sizeOf(context).height * _heightFactor;
    return math.min(target, ZlInsets.sheetMaxHeight(context)) - _chromeHeight;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _bodyHeight(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: ZlSpace.s2),
          ZlTextField(
            controller: _search,
            placeholder: context.strings.ratesSearchPlaceholder,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.search,
            autocorrect: false,
            enableSuggestions: false,
            showsClear: true,
            onChanged: (_) => setState(() {}),
            leading: ZlIcon(ZlIcons.search, size: ZlSize.iconField, color: context.colors.inkPlaceholder),
          ),
          const SizedBox(height: ZlSpace.s4),
          Expanded(child: SingleChildScrollView(child: Obx(() => _content(context)))),
        ],
      ),
    );
  }

  Widget _content(BuildContext context) {
    final search = _search.text;
    final sections = _rates.sections(only: null, search: search);
    final recents = search.trim().isEmpty ? _rates.recents : const <RateCurrency>[];
    final selected = _rates.receive.value;
    if (sections.isEmpty) {
      // TODO(design) N47: no result state for the currency search
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (recents.isNotEmpty) ...[
          Text(context.strings.ratesRecent, style: context.type.bodyMedium.copyWith(color: context.colors.inkSubtle)),
          const SizedBox(height: ZlSpace.s2),
          Wrap(
            spacing: ZlSpace.s2,
            runSpacing: ZlSpace.s2,
            children: [
              for (final currency in recents)
                ZlChip(
                  label: currency.code,
                  leading: ZlFlag(asset: currency.flagAsset),
                  style: currency.code == selected?.code ? ZlChipStyle.selected : ZlChipStyle.outlined,
                  onTap: () => widget.onPicked(currency),
                ),
            ],
          ),
          const SizedBox(height: ZlSpace.s4),
        ],
        RateSections(sections: sections, onTap: widget.onPicked),
      ],
    );
  }
}
