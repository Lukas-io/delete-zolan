import 'package:flutter/material.dart';
import 'package:zolan/core/copy/kyb_copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/model/business/kyb_state.dart';

class KybOverviewView extends StatelessWidget {
  const KybOverviewView({super.key, required this.state});

  final KybState state;

  static const Map<String, (ZlIcons, String, String)> _rows = {
    KybStepIds.businessInfo: (ZlIcons.briefcase, KybCopy.businessInfoRowTitle, KybCopy.businessInfoRowBody),
    KybStepIds.address: (ZlIcons.location, KybCopy.addressRowTitle, KybCopy.addressRowBody),
    KybStepIds.documents: (ZlIcons.document, KybCopy.documentsRowTitle, KybCopy.documentsRowBody),
    KybStepIds.owners: (ZlIcons.users, KybCopy.ownersRowTitle, KybCopy.ownersRowBody),
  };

  @override
  Widget build(BuildContext context) {
    final steps = state.steps;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, ZlSpace.s2, ZlSpace.gutter, ZlSpace.s6),
      itemCount: steps.length,
      separatorBuilder: (context, index) => const SizedBox(height: ZlSpace.s5),
      itemBuilder: (context, index) {
        final (icon, title, body) = _rows[steps[index].id]!;
        return _StepCard(icon: icon, title: title, body: body, status: state.status).zlEnter(context, index: index);
      },
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.icon, required this.title, required this.body, required this.status});

  final ZlIcons icon;
  final String title;
  final String body;
  final KybStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isVerified = status == KybStatus.verified;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3, vertical: ZlSpace.s4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ZlRadius.md),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ZlIcon(icon, color: c.brand),
              ZlSwap(
                value: isVerified,
                alignment: Alignment.centerRight,
                child: isVerified
                    ? const ZlBadge.success(label: KybCopy.statusVerified)
                    : const ZlBadge.pending(label: KybCopy.statusUnderReview),
              ),
            ],
          ),
          const SizedBox(height: ZlSpace.s4),
          Text(title, style: context.type.bodyMedium),
          Text(body, style: context.type.body.copyWith(color: c.inkSubtle)),
        ],
      ),
    );
  }
}
