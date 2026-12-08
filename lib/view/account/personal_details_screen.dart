import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/view/account/widgets/account_details_body.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/core/services/zl_countries.dart';

class PersonalDetailsScreen extends StatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> with ZlNoticeListener<PersonalDetailsScreen> {
  final SessionController _session = Get.find<SessionController>();

  @override
  void initState() {
    super.initState();
    listenForNotices(Get.find<AccountController>().notice);
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(title: AccountCopy.personalDetailsTitle),
      body: Obx(() {
        final profile = _session.user.value;
        if (profile == null) return const SizedBox.shrink();
        return AccountDetailsBody(
          sections: [
            AccountDetailsSection(
              title: AccountCopy.personalSection,
              rows: [
                ZlDetailRow(label: AccountCopy.firstName, value: profile.firstName, showsDivider: true),
                ZlDetailRow(label: AccountCopy.lastName, value: profile.lastName, showsDivider: true),
              ],
            ),
            AccountDetailsSection(
              title: AccountCopy.addressSection,
              rows: [
                AccountDetailsTapRow(
                  label: AccountCopy.address,
                  value: profile.address?.line ?? AccountCopy.notSet,
                  onTap: () => context.push(AccountRoutes.editAddress),
                ),
                // TODO(design): N141 Country draws a chevron, destination unknown
                ZlDetailRow(label: AccountCopy.country, value: ZlCountries.to.nameOfCode(profile.country), showsDivider: true),
              ],
            ),
            AccountContactSection(email: profile.email, phone: profile.phoneNumber, nextOfKin: profile.nextOfKin),
          ],
        );
      }),
    );
  }
}
