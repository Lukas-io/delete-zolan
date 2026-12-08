import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_theme.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';

class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: ZlL10n.strings.startupAppTitle,
      debugShowCheckedModeBanner: false,
      theme: ZlTheme.light,
      themeMode: ThemeMode.light,
      home: ZlScaffold(
        body: SafeArea(
          child: ZlStateCard(title: ZlL10n.strings.startupTitle, body: ZlL10n.strings.startupBody, icon: ZlIcons.lock),
        ),
      ),
    );
  }
}
