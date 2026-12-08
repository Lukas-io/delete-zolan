import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_chip.dart';
import 'package:zolan/design/widgets/zl_divider.dart';
import 'package:zolan/design/widgets/zl_switch.dart';
import 'package:zolan/model/common/money_permissions.dart';

class DebugSectionHeader extends StatelessWidget {
  const DebugSectionHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: ZlSpace.group, bottom: ZlSpace.s2),
      child: Text(title, style: context.type.h6.copyWith(color: context.colors.brand)),
    );
  }
}

class DebugInfoRow extends StatelessWidget {
  const DebugInfoRow({super.key, required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return _DebugRow(
      title: title,
      trailing: Text(value, style: context.type.body.copyWith(color: context.colors.inkSubtle)),
    );
  }
}

class DebugToggleRow extends StatelessWidget {
  const DebugToggleRow({super.key, required this.title, required this.value});

  final String title;
  final RxBool value;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _DebugRow(
        title: title,
        trailing: ZlSwitch(label: title, isOn: value.value, onChanged: (isOn) => value.value = isOn),
      ),
    );
  }
}

class DebugChoiceRow<T> extends StatelessWidget {
  const DebugChoiceRow({
    super.key,
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
  });

  final String title;
  final List<T> values;
  final Rx<T> selected;
  final String Function(T value) labelOf;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _DebugChipGroup(
        title: title,
        chips: [
          for (final value in values)
            ZlChip(
              label: labelOf(value),
              style: value == selected.value ? ZlChipStyle.selected : ZlChipStyle.outlined,
              onTap: () => selected.value = value,
            ),
        ],
      ),
    );
  }
}

class DebugMultiChoiceRow<T> extends StatelessWidget {
  const DebugMultiChoiceRow({
    super.key,
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onToggle,
  });

  final String title;
  final List<T> values;
  final Rx<Set<T>> selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onToggle;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _DebugChipGroup(
        title: title,
        chips: [
          for (final value in values)
            ZlChip(
              label: labelOf(value),
              style: selected.value.contains(value) ? ZlChipStyle.selected : ZlChipStyle.outlined,
              onTap: () => onToggle(value),
            ),
        ],
      ),
    );
  }
}

class DebugDenialRow extends StatelessWidget {
  const DebugDenialRow({super.key, required this.action});

  final GuardedAction action;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selected = MockSwitches.deniedActions.value[action];
      return _DebugChipGroup(
        title: '${context.strings.debugDeniedActions}: ${context.strings.debugLabel(action.name)}',
        chips: [
          ZlChip(
            label: context.strings.debugAllowed,
            style: selected == null ? ZlChipStyle.selected : ZlChipStyle.outlined,
            onTap: () => MockSwitches.setDenial(action, null),
          ),
          for (final reason in MockDenialReason.values)
            ZlChip(
              label: context.strings.debugLabel(reason.name),
              style: reason == selected ? ZlChipStyle.selected : ZlChipStyle.outlined,
              onTap: () => MockSwitches.setDenial(action, reason),
            ),
        ],
      );
    });
  }
}

class _DebugRow extends StatelessWidget {
  const _DebugRow({required this.title, required this.trailing});

  final String title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: ZlSpace.s3),
          child: Row(
            children: [
              Expanded(child: Text(title, style: context.type.bodyBold)),
              trailing,
            ],
          ),
        ),
        const ZlDivider(),
      ],
    );
  }
}

class _DebugChipGroup extends StatelessWidget {
  const _DebugChipGroup({required this.title, required this.chips});

  final String title;
  final List<Widget> chips;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: ZlSpace.s3, bottom: ZlSpace.s2),
          child: Text(title, style: context.type.bodyBold),
        ),
        Wrap(spacing: ZlSpace.s2, runSpacing: ZlSpace.s2, children: chips),
        const SizedBox(height: ZlSpace.s3),
        const ZlDivider(),
      ],
    );
  }
}
