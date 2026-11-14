import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/view/payment/widgets/channel_row.dart';

class PaymentHomeScreen extends StatelessWidget {
  const PaymentHomeScreen({super.key});

  static const List<PaymentChannel> _channels = [
    PaymentChannel.bank,
    PaymentChannel.alipay,
    PaymentChannel.wechat,
  ];

  void _open(BuildContext context, PaymentChannel channel) {
    Get.find<PaymentController>().start(channel);
    context.push(PaymentRoutes.recipientOf(channel.code));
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
            ChannelRow(
              channel: _channels[i],
              onTap: () => _open(context, _channels[i]),
            ).zlEnter(context, index: i),
        ],
      ),
    );
  }
}
