import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/services/zl_external_links.dart';
import 'package:zolan/core/services/zl_remote_config.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/model/common/app_config.dart';
import 'package:zolan/view/account/widgets/account_rows.dart';
import 'package:zolan/view/account/widgets/account_svg_icon.dart';

class _Contact {
  const _Contact(this.title, this.url, this.icon);

  final String title;
  final String url;
  final Widget Function(Color color) icon;
}

// TODO(design): N9 confirmation that support opens Intercom, this screen stands in until ZlSupport opens the chat
class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  List<_Contact> _contacts(BuildContext context, SupportContacts support) => [
    _Contact(context.strings.accountSupportPhone, support.phoneUrl, (color) => ZlIcon(ZlIcons.key, color: color)),
    _Contact(context.strings.accountSupportEmail, support.emailUrl, (color) => ZlIcon(ZlIcons.mail, color: color)),
    _Contact(
      context.strings.accountSupportWhatsapp,
      support.whatsappUrl,
      (color) => AccountSvgIcon(AccountAsset.whatsapp, color: color),
    ),
    _Contact(
      context.strings.accountSupportFacebook,
      support.facebookUrl,
      (color) => AccountSvgIcon(AccountAsset.facebook, color: color),
    ),
    _Contact(
      context.strings.accountSupportInstagram,
      support.instagramUrl,
      (color) => AccountSvgIcon(AccountAsset.instagram, color: color),
    ),
    _Contact(
      context.strings.accountSupportTwitter,
      support.xUrl,
      (color) => AccountSvgIcon(AccountAsset.x, color: color),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final brand = context.colors.brand;
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.accountSupportTitle),
      body: Obx(() {
        final contacts = _contacts(context, ZlRemoteConfig.to.support);
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            for (var i = 0; i < contacts.length; i++)
              AccountSimpleRow(
                title: contacts[i].title,
                leading: contacts[i].icon(brand),
                onTap: () => ZlExternalLinks.open(contacts[i].url),
              ).zlEnter(context, index: i),
          ],
        );
      }),
    );
  }
}
