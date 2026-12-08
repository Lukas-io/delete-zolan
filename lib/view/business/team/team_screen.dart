import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/controller/business/team_controller.dart';
import 'package:zolan/core/router/business_routes.dart';
import 'package:zolan/core/router/zl_path.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_presence.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_dim_overlay.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/business/team_member.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/account/widgets/account_rows.dart';
import 'package:zolan/view/account/widgets/account_svg_icon.dart';
import 'package:zolan/view/business/team/widgets/team_member_sheet.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/view/payment/widgets/payment_search_field.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> with ZlNoticeListener<TeamScreen> {
  final TeamController _controller = Get.find<TeamController>();
  final RxSet<String> _collapsing = <String>{}.obs;

  @override
  void initState() {
    super.initState();
    listenForNotices(_controller.notice);
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
  }

  void _add() => context.push(BusinessRoutes.teamAdd);

  void _edit(TeamMember member) => context.push(ZlPath.of(BusinessRoutes.teamEdit, {'id': member.id}));

  Future<void> _openDetail(TeamMember member) async {
    final action = await showTeamMemberSheet(context, member: member, role: _controller.roleLabel(member.roleId));
    if (action == null || !mounted) return;
    switch (action) {
      case TeamMemberAction.edit:
        _edit(member);
      case TeamMemberAction.block:
        await _block(member);
      case TeamMemberAction.unblock:
        await _setBlocked(member, isBlocked: false);
    }
  }

  Future<void> _block(TeamMember member) async {
    final isConfirmed = await showZlConfirmSheet(
      context,
      title: context.strings.teamBlockTitle,
      body: context.strings.teamBlockBody,
      confirmLabel: context.strings.teamBlock,
      isDestructive: true,
    );
    if (isConfirmed) await _setBlocked(member, isBlocked: true);
  }

  Future<void> _setBlocked(TeamMember member, {required bool isBlocked}) async {
    final isDone = await _controller.setBlocked(member, isBlocked: isBlocked);
    if (!isDone) return;
    ZlToast.success(isBlocked ? ZlL10n.strings.teamBlocked : ZlL10n.strings.teamUnblocked);
  }

  // TODO(design): N68 Remove is not drawn, the row long press stands in
  Future<void> _openMore(TeamMember member) async {
    ZlHaptics.holdRecognized();
    final shouldRemove = await showZlSheet<bool>(
      context,
      title: member.fullName,
      builder: (sheetContext) => AccountMenuRow(
        icon: ZlIcons.removeCircle,
        title: context.strings.teamRemoveMember,
        subtitle: context.strings.teamRemoveMemberBody,
        isDestructive: true,
        showsDivider: false,
        showsChevron: false,
        onTap: () => Navigator.of(sheetContext).pop(true),
      ),
    );
    if (shouldRemove != true || !mounted) return;
    final isConfirmed = await showZlConfirmSheet(
      context,
      title: context.strings.teamRemoveTitle,
      body: context.strings.teamRemoveBody,
      confirmLabel: context.strings.teamRemove,
      isDestructive: true,
    );
    if (!isConfirmed) return;
    _collapsing.add(member.id);
    final isRemoved = await _controller.remove(member);
    _collapsing.remove(member.id);
    if (!isRemoved) return;
    ZlToast.success(ZlL10n.strings.teamRemoved);
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.teamTitle),
      bottom: ZlButton(label: context.strings.teamAddMember, leading: ZlIcons.plus, onPressed: _add),
      body: Obx(() {
        final phase = _controller.state.value == LoadState.loaded && _controller.members.isEmpty
            ? LoadState.idle
            : _controller.state.value;
        return ZlDimOverlay(
          isVisible: _controller.busyId.value != null,
          showsSpinner: false,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + ZlSpace.s4),
            children: [ZlHandoff(value: phase, child: _body(phase))],
          ),
        );
      }),
    );
  }

  Widget _body(LoadState phase) {
    final height = MediaQuery.sizeOf(context).height;
    switch (phase) {
      case LoadState.idle:
        return SizedBox(
          height: height * 0.8,
          child: ZlEmptyState(
            title: context.strings.teamEmptyTitle,
            body: context.strings.teamEmptyBody,
            icon: ZlIcons.users,
            padding: EdgeInsets.zero,
          ),
        );
      case LoadState.loading:
        return SizedBox(height: height * 0.5, child: const ZlContentSpinner(size: 24));
      case LoadState.failed:
        return SizedBox(
          height: height * 0.6,
          child: ZlStateCard(onAction: _controller.load),
        );
      case LoadState.loaded:
        return _TeamList(controller: _controller, collapsing: _collapsing, onOpen: _openDetail, onMore: _openMore);
    }
  }
}

class _TeamList extends StatelessWidget {
  const _TeamList({required this.controller, required this.collapsing, required this.onOpen, required this.onMore});

  final TeamController controller;
  final RxSet<String> collapsing;
  final ValueChanged<TeamMember> onOpen;
  final ValueChanged<TeamMember> onMore;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, 0, ZlSpace.gutter, ZlSpace.s2),
          child: PaymentSearchField(
            placeholder: context.strings.teamSearchPlaceholder,
            onChanged: (value) => controller.query.value = value,
          ),
        ),
        Obx(() {
          // TODO(design): N68 no result state for a search
          final members = controller.visibleMembers;
          return Column(
            children: [
              for (var i = 0; i < members.length; i++)
                ZlPresence(
                  key: ValueKey(members[i].id),
                  axis: Axis.vertical,
                  isVisible: !collapsing.contains(members[i].id),
                  child: _TeamRow(
                    member: members[i],
                    role: controller.roleLabel(members[i].roleId),
                    showsDivider: i < members.length - 1,
                    onOpen: () => onOpen(members[i]),
                    onMore: () => onMore(members[i]),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }
}

class _TeamRow extends StatelessWidget {
  const _TeamRow({
    required this.member,
    required this.role,
    required this.showsDivider,
    required this.onOpen,
    required this.onMore,
  });

  final TeamMember member;
  final String role;
  final bool showsDivider;
  final VoidCallback onOpen;
  final VoidCallback onMore;

  Widget _trailing(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ZlSwap(
          value: member.isBlocked,
          child: member.isBlocked
              ? Padding(
                  padding: const EdgeInsets.only(right: ZlSpace.s2),
                  child: ZlBadge.failed(label: context.strings.teamStatusBlocked),
                )
              : const SizedBox.shrink(),
        ),
        ZlIcon(ZlIcons.chevronRight, color: context.colors.inkPlaceholder),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: ValueKey(member.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        child: ZlListRow(
          title: member.fullName,
          subtitle: role,
          isTitleMedium: true,
          showsDivider: showsDivider,
          leading: const AccountSvgIcon(AccountAsset.avatar, size: ZlSize.leading),
          trailing: _trailing(context),
          onTap: onOpen,
          onLongPress: onMore,
        ),
      ).zlEnter(context),
    );
  }
}
