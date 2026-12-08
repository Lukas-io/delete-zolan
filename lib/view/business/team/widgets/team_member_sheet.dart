import 'package:flutter/material.dart';
import 'package:zolan/core/copy/team_copy.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/model/business/team_member.dart';
import 'package:zolan/view/account/widgets/account_svg_icon.dart';

enum TeamMemberAction { block, unblock, edit }

Future<TeamMemberAction?> showTeamMemberSheet(
  BuildContext context, {
  required TeamMember member,
  required String role,
}) {
  return showZlSheet<TeamMemberAction>(
    context,
    title: TeamCopy.detailTitle,
    builder: (sheetContext) =>
        _TeamMemberSheetBody(member: member, role: role, onAction: (action) => Navigator.of(sheetContext).pop(action)),
  );
}

class _TeamMemberSheetBody extends StatelessWidget {
  const _TeamMemberSheetBody({required this.member, required this.role, required this.onAction});

  final TeamMember member;
  final String role;
  final ValueChanged<TeamMemberAction> onAction;

  static const double _avatarSize = 64;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: ZlSpace.s5),
        const Center(child: AccountSvgIcon(AccountAsset.avatar, size: _avatarSize)),
        const SizedBox(height: ZlSpace.s3),
        Text(member.fullName, textAlign: TextAlign.center, style: context.type.bodyBold),
        Text(
          role,
          textAlign: TextAlign.center,
          style: context.type.body.copyWith(color: c.inkSubtle),
        ),
        const SizedBox(height: ZlSpace.s6),
        _DetailLine(label: TeamCopy.email, value: member.email),
        // TODO(design): N67 the frame shows Unblock as the status value
        _DetailLine(label: TeamCopy.status, value: member.isBlocked ? TeamCopy.statusBlocked : TeamCopy.statusActive),
        const SizedBox(height: ZlSpace.s6),
        Row(
          children: [
            Expanded(
              child: member.isBlocked
                  ? ZlButton(
                      label: TeamCopy.unblock,
                      variant: ZlButtonVariant.secondary,
                      onPressed: () => onAction(TeamMemberAction.unblock),
                    )
                  : ZlButton(
                      label: TeamCopy.block,
                      variant: ZlButtonVariant.destructive,
                      onPressed: () => onAction(TeamMemberAction.block),
                    ),
            ),
            const SizedBox(width: ZlSpace.s3),
            Expanded(
              child: ZlButton(label: TeamCopy.edit, onPressed: () => onAction(TeamMemberAction.edit)),
            ),
          ],
        ),
      ],
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ZlSpace.s3),
      child: Row(
        children: [
          Text(label, style: context.type.body.copyWith(color: context.colors.inkSubtle)),
          const SizedBox(width: ZlSpace.s3),
          Expanded(
            child: Text(value, textAlign: TextAlign.end, style: context.type.bodyMedium),
          ),
        ],
      ),
    );
  }
}
