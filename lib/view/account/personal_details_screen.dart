import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_list.dart';

class PersonalDetailsScreen extends StatelessWidget {
  const PersonalDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final account = Get.find<AccountController>();
    return ZlScaffold(
      appBar: const ZlAppBar(title: AccountCopy.personalDetailsTitle),
      body: Obx(() {
        final profile = account.profile.value;
        if (profile == null) return const SizedBox.shrink();
        final rows = <(String, String)>[
          (AccountCopy.firstName, profile.firstName),
          (AccountCopy.lastName, profile.lastName),
          (AccountCopy.emailAddress, profile.email),
          (AccountCopy.phoneNumber, '${profile.countryDialCode}${profile.phone}'),
          (AccountCopy.country, profile.country),
          (AccountCopy.address, AccountCopy.sampleAddress),
        ];
        return ListView(
          padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, 0, ZlSpace.gutter, ZlSpace.s6),
          children: [
            for (var i = 0; i < rows.length; i++)
              ZlDetailRow(label: rows[i].$1, value: rows[i].$2, showsDivider: false).zlEnter(context, index: i),
          ],
        );
      }),
    );
  }
}
