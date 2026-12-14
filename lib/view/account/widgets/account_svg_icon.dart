import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum AccountAsset {
  whatsapp('assets/icons/account_whatsapp.svg'),
  facebook('assets/icons/account_facebook.svg'),
  instagram('assets/icons/account_instagram.svg'),
  x('assets/icons/account_x.svg'),
  usersGroup('assets/icons/users_group.svg'),
  shieldKeyhole('assets/icons/shield_keyhole.svg'),
  avatar('assets/images/account/account_avatar.svg');

  const AccountAsset(this.path);

  final String path;
}

class AccountSvgIcon extends StatelessWidget {
  const AccountSvgIcon(this.asset, {super.key, this.size = 24, this.color});

  final AccountAsset asset;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset.path,
      width: size,
      height: size,
      colorFilter: color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
    );
  }
}
