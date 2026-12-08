import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum ZlIcons {
  account('assets/icons/account.svg'),
  accountFilled('assets/icons/account_filled.svg'),
  apple('assets/icons/apple.svg'),
  arrowDown('assets/icons/arrow_down.svg'),
  arrowUp('assets/icons/arrow_up.svg'),
  arrowUpRight('assets/icons/arrow_up_right.svg'),
  back('assets/icons/back.svg'),
  bank('assets/icons/bank.svg'),
  bell('assets/icons/bell.svg'),
  briefcase('assets/icons/briefcase.svg'),
  calendar('assets/icons/calendar.svg'),
  camera('assets/icons/camera.svg'),
  cancelCircle('assets/icons/cancel_circle.svg'),
  card('assets/icons/card.svg'),
  check('assets/icons/check.svg'),
  checkCircle('assets/icons/check_circle.svg'),
  chevronDown('assets/icons/chevron_down.svg'),
  chevronLeft('assets/icons/chevron_left.svg'),
  chevronRight('assets/icons/chevron_right.svg'),
  chevronUp('assets/icons/chevron_up.svg'),
  close('assets/icons/close.svg'),
  convert('assets/icons/convert.svg'),
  copy('assets/icons/copy.svg'),
  dialpad('assets/icons/dialpad.svg'),
  document('assets/icons/document.svg'),
  edit('assets/icons/edit.svg'),
  eraser('assets/icons/eraser.svg'),
  eye('assets/icons/eye.svg'),
  eyeOff('assets/icons/eye_off.svg'),
  filter('assets/icons/filter.svg'),
  folder('assets/icons/folder.svg'),
  faceId('assets/icons/face_id.svg'),
  fingerprint('assets/icons/fingerprint.svg'),
  globe('assets/icons/globe.svg'),
  headset('assets/icons/headset.svg'),
  history('assets/icons/history.svg'),
  home('assets/icons/home.svg'),
  homeFilled('assets/icons/home_filled.svg'),
  idCard('assets/icons/id_card.svg'),
  images('assets/icons/images.svg'),
  info('assets/icons/info.svg'),
  key('assets/icons/key.svg'),
  location('assets/icons/location.svg'),
  lock('assets/icons/lock.svg'),
  logout('assets/icons/logout.svg'),
  mail('assets/icons/mail.svg'),
  moreHorizontal('assets/icons/more_horizontal.svg'),
  moreVertical('assets/icons/more_vertical.svg'),
  payment('assets/icons/payment.svg'),
  paymentFilled('assets/icons/payment_filled.svg'),
  phone('assets/icons/phone.svg'),
  minus('assets/icons/minus.svg'),
  plus('assets/icons/plus.svg'),
  qr('assets/icons/qr.svg'),
  rates('assets/icons/rates.svg'),
  ratesFilled('assets/icons/rates_filled.svg'),
  removeCircle('assets/icons/remove_circle.svg'),
  scroll('assets/icons/scroll.svg'),
  search('assets/icons/search.svg'),
  send('assets/icons/send.svg'),
  settings('assets/icons/settings.svg'),
  share('assets/icons/share.svg'),
  shareAndroid('assets/icons/share_android.svg'),
  shield('assets/icons/shield.svg'),
  support('assets/icons/support.svg'),
  trash('assets/icons/trash.svg'),
  upload('assets/icons/upload.svg'),
  user('assets/icons/user.svg'),
  users('assets/icons/users.svg'),
  wallet('assets/icons/wallet.svg'),
  coins('assets/icons/coins.svg'),
  warning('assets/icons/warning.svg'),
  webValidation('assets/icons/web_validation.svg');

  const ZlIcons(this.asset);

  final String asset;

  static bool get _isCupertino =>
      defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS;

  static ZlIcons get platformBack => _isCupertino ? chevronLeft : back;

  static ZlIcons get platformMore => _isCupertino ? moreHorizontal : moreVertical;

  static ZlIcons get platformShare => _isCupertino ? share : shareAndroid;
}

class ZlIcon extends StatelessWidget {
  const ZlIcon(this.icon, {super.key, this.size = 24, this.color});

  final ZlIcons icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? IconTheme.of(context).color;
    return SvgPicture.asset(
      icon.asset,
      width: size,
      height: size,
      colorFilter: resolved == null ? null : ColorFilter.mode(resolved, BlendMode.srcIn),
    );
  }
}
