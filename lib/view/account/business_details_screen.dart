import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/controller/account/business_account_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/view/account/widgets/account_details_body.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/core/services/zl_countries.dart';

class BusinessDetailsScreen extends StatefulWidget {
  const BusinessDetailsScreen({super.key});

  @override
  State<BusinessDetailsScreen> createState() => _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState extends State<BusinessDetailsScreen> with ZlNoticeListener<BusinessDetailsScreen> {
  final SessionController _session = Get.find<SessionController>();
  final BusinessAccountController _business = Get.find<BusinessAccountController>();

  @override
  void initState() {
    super.initState();
    listenForNotices(_business.notice);
    listenForNotices(Get.find<AccountController>().notice);
    WidgetsBinding.instance.addPostFrameCallback((_) => _business.load());
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(title: AccountCopy.businessDetailsTitle),
      body: Obx(() {
        final user = _session.user.value;
        final profile = _business.profile.value;
        if (user == null || profile == null) return const SizedBox.shrink();
        return AccountDetailsBody(
          sections: [
            AccountDetailsSection(
              title: AccountCopy.businessSection,
              rows: [
                ZlDetailRow(label: AccountCopy.businessName, value: profile.businessName, showsDivider: true),
                ZlDetailRow(label: AccountCopy.firstName, value: user.firstName, showsDivider: true),
                ZlDetailRow(label: AccountCopy.lastName, value: user.lastName, showsDivider: true),
                ZlDetailRow(
                  label: AccountCopy.registrationNumber,
                  value: profile.registrationNumber.isEmpty ? AccountCopy.notSet : profile.registrationNumber,
                  showsDivider: true,
                ),
                AccountDetailsTapRow(
                  label: AccountCopy.industry,
                  value: _business.industryLabel.isEmpty ? AccountCopy.notSet : _business.industryLabel,
                  onTap: () => context.push(AccountRoutes.editIndustry),
                ),
              ],
            ),
            AccountDetailsSection(
              title: AccountCopy.addressSection,
              rows: [
                AccountDetailsTapRow(
                  label: AccountCopy.address,
                  value: _business.address.value?.line ?? AccountCopy.notSet,
                  onTap: () => context.push(AccountRoutes.editAddress),
                ),
                // TODO(design): N141 Country draws a chevron, destination unknown
                ZlDetailRow(label: AccountCopy.country, value: ZlCountries.to.nameOfCode(user.country), showsDivider: true),
              ],
            ),
            AccountContactSection(
              email: profile.email,
              phone: profile.fullPhone.isEmpty ? user.phoneNumber : profile.fullPhone,
              nextOfKin: user.nextOfKin,
            ),
          ],
        );
      }),
    );
  }
}
