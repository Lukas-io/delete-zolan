import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_chip.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/model/business/team_member.dart';

class TeamRolePicker extends StatelessWidget {
  const TeamRolePicker({super.key, required this.roles, required this.selectedId, required this.onSelected});

  final List<TeamRole> roles;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  TeamRole? get _selected {
    for (final role in roles) {
      if (role.id == selectedId) return role;
    }
    return null;
  }

  void _select(String id) {
    if (id == selectedId) return;
    ZlHaptics.selectionChanged();
    onSelected(id);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ZlFieldLabel(context.strings.teamRole),
        const SizedBox(height: ZlSpace.s2),
        Wrap(
          spacing: ZlSpace.s2,
          runSpacing: ZlSpace.s2,
          children: [
            for (final role in roles)
              ZlChip(
                label: role.label,
                style: role.id == selectedId ? ZlChipStyle.selected : ZlChipStyle.outlined,
                onTap: () => _select(role.id),
              ),
          ],
        ),
        AnimatedSize(
          duration: ZlMotion.of(context, ZlMotion.standard),
          curve: ZlMotion.fadeCurve,
          alignment: Alignment.topCenter,
          child: ZlSwap(
            value: selected?.id,
            alignment: Alignment.topCenter,
            scaleFrom: 0.96,
            child: selected == null ? const SizedBox(width: double.infinity) : _PermissionList(role: selected),
          ),
        ),
      ],
    );
  }
}

class _PermissionList extends StatelessWidget {
  const _PermissionList({required this.role});

  final TeamRole role;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: ZlSpace.s4),
      child: Column(
        children: [
          for (final permission in role.permissions)
            Padding(
              padding: const EdgeInsets.only(bottom: ZlSpace.s3),
              child: ZlCheckRow(label: permission.label, isMet: true),
            ),
        ],
      ),
    );
  }
}
