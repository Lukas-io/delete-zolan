import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/security/zl_app_lock.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/view/account/widgets/account_rows.dart';
import 'package:zolan/view/account/widgets/account_svg_icon.dart';

class _Contact {
  const _Contact(this.title, this.url, this.icon);

  final String title;
  final String url;
  final Widget Function(Color color) icon;
}

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  static final List<_Contact> _contacts = [
    _Contact(AccountCopy.supportPhone, AccountCopy.supportPhoneUrl, (color) => ZlIcon(ZlIcons.key, color: color)),
    _Contact(AccountCopy.supportEmail, AccountCopy.supportEmailUrl, (color) => ZlIcon(ZlIcons.mail, color: color)),
    _Contact(
      AccountCopy.supportWhatsapp,
      AccountCopy.supportWhatsappUrl,
      (color) => AccountSvgIcon(AccountAsset.whatsapp, color: color),
    ),
    _Contact(
      AccountCopy.supportFacebook,
      AccountCopy.supportFacebookUrl,
      (color) => AccountSvgIcon(AccountAsset.facebook, color: color),
    ),
    _Contact(
      AccountCopy.supportInstagram,
      AccountCopy.supportInstagramUrl,
      (color) => AccountSvgIcon(AccountAsset.instagram, color: color),
    ),
    _Contact(
      AccountCopy.supportTwitter,
      AccountCopy.supportTwitterUrl,
      (color) => AccountSvgIcon(AccountAsset.x, color: color),
    ),
  ];

  Future<void> _open(_Contact contact) async {
    ZlAppLock.pauseFor(ZlLockPolicy.externalLinkPause);
    final isOpened = await launchUrl(Uri.parse(contact.url), mode: LaunchMode.externalApplication);
    if (!isOpened) ZlToast.error(AccountCopy.supportUnavailable);
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.colors.brand;
    return ZlScaffold(
      appBar: const ZlAppBar(title: AccountCopy.supportTitle),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          for (var i = 0; i < _contacts.length; i++)
            AccountSimpleRow(
              title: _contacts[i].title,
              leading: _contacts[i].icon(brand),
              onTap: () => _open(_contacts[i]),
            ).zlEnter(context, index: i),
        ],
      ),
    );
  }
}
