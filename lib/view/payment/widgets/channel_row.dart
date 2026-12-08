import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/common/payment_channel.dart';

class ChannelRow extends StatelessWidget {
  const ChannelRow({super.key, required this.channel, required this.onTap, this.isDisabled = false});

  final PaymentChannel channel;
  final VoidCallback onTap;
  final bool isDisabled;

  static const String _alipayLogo = 'assets/images/payment/alipay.png';
  static const String _wechatLogo = 'assets/images/payment/wechat.png';

  Widget get _leading {
    return switch (channel) {
      PaymentChannel.alipay => const _Logo(_alipayLogo),
      PaymentChannel.wechat => const _Logo(_wechatLogo),
      _ => const ZlRowIcon(ZlIcons.bank),
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label:
          '${context.strings.paymentChannelTitle(channel.name)}, ${context.strings.paymentChannelBody(channel.name)}${isDisabled ? ', ${context.strings.guardChannelUnavailable}' : ''}',
      excludeSemantics: true,
      child: ZlPressable.row(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: ZlSpace.s3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _leading,
              const SizedBox(width: ZlSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.strings.paymentChannelTitle(channel.name),
                      style: context.type.bodyBold.copyWith(color: isDisabled ? c.inkSubtle : null),
                    ),
                    Text(
                      isDisabled
                          ? context.strings.guardChannelUnavailable
                          : context.strings.paymentChannelBody(channel.name),
                      style: context.type.bodyMedium.copyWith(color: c.inkSubtle),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo(this.asset);

  final String asset;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Image.asset(asset, width: ZlSize.leading, height: ZlSize.leading, fit: BoxFit.cover),
    );
  }
}
