import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/guards/zl_money_guard.dart';
import 'package:zolan/core/guards/zl_money_nav.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/view/payment/widgets/channel_row.dart';

class PaymentHomeScreen extends StatefulWidget {
  const PaymentHomeScreen({super.key});

  @override
  State<PaymentHomeScreen> createState() => _PaymentHomeScreenState();
}

class _PaymentHomeScreenState extends State<PaymentHomeScreen> {
  static const List<PaymentChannel> _channels = [
    PaymentChannel.bank,
    PaymentChannel.alipay,
    PaymentChannel.wechat,
  ];

  @override
  void initState() {
    super.initState();
    Get.find<ZlMoneyGuard>().prefetch();
  }

  void _open(BuildContext context, PaymentChannel channel) {
    ZlMoneyNav.startChannel(context, channel, onAllowed: () => Get.find<PaymentController>().start(channel));
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(
        title: PaymentCopy.homeTitle,
        leadingTitle: true,
        showsBack: false,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: ZlSpace.gutter,
          vertical: ZlSpace.s2,
        ),
        children: [
          for (var i = 0; i < _channels.length; i++)
            Obx(
              () => ChannelRow(
                channel: _channels[i],
                isDisabled: Get.find<ZlMoneyGuard>().disabledChannelsFor(GuardedAction.send).contains(_channels[i]),
                onTap: () => _open(context, _channels[i]),
              ),
            ).zlEnter(context, index: i),
        ],
      ),
    );
  }
}
