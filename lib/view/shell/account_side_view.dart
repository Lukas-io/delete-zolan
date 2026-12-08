import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';

class AccountSideView extends StatelessWidget {
  const AccountSideView({super.key, required this.personal, this.business});

  final Widget personal;
  final Widget? business;

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Obx(() => session.isBusiness ? business ?? personal : personal);
  }
}
