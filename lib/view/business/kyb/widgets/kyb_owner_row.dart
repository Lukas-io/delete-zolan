import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_presence.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/business/business_owner.dart';

class KybOwnerRow extends StatefulWidget {
  const KybOwnerRow({super.key, required this.owner, required this.onEdit, required this.onRemove});

  final BusinessOwner owner;
  final VoidCallback onEdit;
  final Future<bool> Function() onRemove;

  @override
  State<KybOwnerRow> createState() => _KybOwnerRowState();
}

class _KybOwnerRowState extends State<KybOwnerRow> {
  bool _isRemoving = false;

  Future<void> _remove() async {
    ZlHaptics.warning();
    setState(() => _isRemoving = true);
    await Future<void>.delayed(ZlMotion.of(context, ZlMotion.quick));
    final isRemoved = await widget.onRemove();
    if (!isRemoved && mounted) setState(() => _isRemoving = false);
  }

  String get _percent {
    final value = widget.owner.ownershipPercent;
    return value == value.roundToDouble() ? value.toInt().toString() : value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlPresence(
      isVisible: !_isRemoving,
      axis: Axis.vertical,
      child: Padding(
        padding: const EdgeInsets.only(bottom: ZlSpace.s2),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ZlRadius.md),
            border: Border.all(color: c.line),
          ),
          child: Row(
            children: [
              Expanded(
                child: ZlPressable.row(
                  onTap: widget.onEdit,
                  child: Padding(
                    padding: const EdgeInsets.all(ZlSpace.s3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.owner.fullName, style: context.type.bodyMedium),
                        Text(
                          context.strings.kybOwnerSummary(_percent, widget.owner.isDirector ? 'director' : 'owner'),
                          style: context.type.body.copyWith(color: c.inkSubtle),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: context.strings.commonRemove,
                excludeSemantics: true,
                child: ZlPressable.text(
                  onTap: _isRemoving ? null : _remove,
                  child: SizedBox.square(
                    dimension: ZlSize.leading,
                    child: Center(child: ZlIcon(ZlIcons.trash, color: c.danger)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
