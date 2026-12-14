import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/view/account/widgets/account_details_body.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/core/services/zl_countries.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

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
      appBar: ZlAppBar(title: context.strings.accountPersonalDetailsTitle),
      body: Obx(() {
        final profile = _session.user.value;
        if (profile == null) return const SizedBox.shrink();
        return AccountDetailsBody(
          sections: [
            AccountDetailsSection(
              title: context.strings.accountPersonalSection,
              rows: [
                ZlDetailRow(label: context.strings.accountFirstName, value: profile.firstName, showsDivider: true),
                ZlDetailRow(label: context.strings.accountLastName, value: profile.lastName, showsDivider: true),
              ],
            ),
            AccountDetailsSection(
              title: context.strings.accountAddressSection,
              rows: [
                AccountDetailsTapRow(
                  label: context.strings.accountAddress,
                  value: profile.address?.line ?? context.strings.accountNotSet,
                  onTap: () => context.push(AccountRoutes.editAddress),
                ),
                // TODO(design): N141 Country draws a chevron, destination unknown
                AccountDetailsTapRow(
                  label: context.strings.accountCountry,
                  value: ZlCountries.to.nameOfCode(profile.country),
                  onTap: null,
                ),
              ],
            ),
            AccountContactSection(email: profile.email, phone: profile.phoneNumber, nextOfKin: profile.nextOfKin),
          ],
        );
      }),
    );
  }
}
