import 'package:flutter/material.dart';
import 'package:zolan/core/copy/startup_copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_theme.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';

class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: StartupCopy.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ZlTheme.light,
      themeMode: ThemeMode.light,
      home: const ZlScaffold(
        body: SafeArea(
          child: ZlStateCard(
            title: StartupCopy.title,
            body: StartupCopy.body,
            icon: ZlIcons.lock,
            actionLabel: null,
          ),
        ),
      ),
    );
  }
}
