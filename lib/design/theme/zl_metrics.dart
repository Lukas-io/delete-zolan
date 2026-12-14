import 'package:flutter/widgets.dart';

abstract final class ZlSpace {
  static const double s1 = 4;
  static const double s1h = 6;
  static const double s2 = 8;
  static const double s2h = 10;
  static const double s3 = 12;
  static const double s3h = 14;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s8 = 32;

  static const double gutter = s4;
  static const double group = s6;
  static const double field = s4;
}

abstract final class ZlRadius {
  static const double sm = 6;
  static const double md = 12;
  static const double card = 16;
  static const double sheet = 24;
  static const double full = 9999;
}

abstract final class ZlSize {
  static const double hairline = 1;
  static const double focusRing = 2;
  static const double otpFocusRing = 1;
  static const double button = 48;
  static const double field = 44;
  static const double chip = 32;
  static const double otpBoxMax = 52;
  static const double topBar = 56;
  static const double tabBar = 60;
  static const double iconTab = 24;
  static const double iconField = 20;
  static const double iconNote = 16;
  static const double iconBar = 24;
  static const double leading = 44;
  static const double row = 68;
  static const double actionCircle = 56;
  static const double flag = 20;
  static const double flagRow = 24;
  static const double avatarBadge = 14;
  static const double flagLeading = 44;
  static const double keypadRow = 60;
  static const double walletCardWidth = 240;
  static const double walletCardHeight = 136;
  static const double sheetHandleWidth = 60;
  static const double sheetHandleHeight = 4;
  static const double toastHeight = 36;
  static const double badgeHeight = 24;
  static const double toggleWidth = 36;
  static const double toggleHeight = 20;
  static const double resultArt = 160;
  static const double promptArt = 120;
  static const double emptyBlock = 272;
  static const double resultTopGap = 61;
}

abstract final class ZlInput {
  static const EdgeInsets scrollPadding = EdgeInsets.fromLTRB(16, 16, 16, 112);
}

abstract final class ZlOnboardingMetrics {
  static const Size artBox = Size(330, 310);

  static const double bodyWidthAsia = 285;
  static const double bodyWidthGlobally = 219;
  static const double bodyWidthAfrica = 260;
  static const double bodyWidthStablecoins = 277;
  static const double bodyWidthSuppliers = 285;
  static const double bodyWidthWide = 343;
  static const double titleWidthRates = 219;
  static const double titleWidthAccounts = 249;

  static const Size stablecoinArt = Size(282, 258);
  static const double coinSize = 190;
  static const Offset usdcOffset = Offset(98, -6);
  static const Offset usdtOffset = Offset(-6, 74);
}

abstract final class ZlBannerMetrics {
  static const double height = 110;

  static const double africaTextWidth = 156;
  static const double usdChinaTextWidth = 156;
  static const double indiaTextWidth = 155;
  static const double stablecoinTextWidth = 165;

  static const double africaTiltDegrees = -32.86;
  static const Rect africaFrame = Rect.fromLTWH(-46.5, -127, 296.173, 289.154);
  static const Size africaImage = Size(223.478, 199.883);

  static const Offset usdChinaOffset = Offset(17.5, -19);
  static const double usdChinaSize = 138;
  static const Offset indiaOffset = Offset(39.5, 4);
  static const double indiaSize = 102;

  static const double coinSize = 56;
  static const Offset usdcOffset = Offset(65, 13);
  static const Offset usdtOffset = Offset(35, 41);
}
