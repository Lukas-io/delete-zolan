import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/config/zl_env.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/locale/zl_locale.dart';
import 'package:zolan/core/router/router.dart';
import 'package:zolan/core/services/zl_countries.dart';
import 'package:zolan/core/services/keyboard/zl_keyboard.dart';
import 'package:zolan/core/services/zl_crash_reporter.dart';
import 'package:zolan/core/services/zl_push.dart';
import 'package:zolan/design/theme/zl_insets.dart';
import 'package:zolan/design/theme/zl_text_scaler.dart';
import 'package:zolan/design/theme/zl_theme.dart';
import 'package:zolan/design/widgets/zl_tap_away.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/initialize.dart';
import 'package:zolan/l10n/zl_strings.dart';
import 'package:zolan/view/common/session_end_toast.dart';
import 'package:zolan/view/common/startup_error_app.dart';
import 'package:zolan/view/common/update_gate.dart';
import 'package:zolan/view/debug/debug_entry.dart';
import 'package:zolan/core/services/zl_pin_rules.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await ZlCrashReporter.install();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  ZlKeyboard.instance.install();
  if (ZlEnv.isMissingLiveConfig) {
    runApp(const StartupErrorApp());
    return;
  }
  await ZlLocale.load();
  await initializeZolan();
  await Get.find<ZlCountries>().load();
  await Get.find<ZlPinRules>().load();
  await Get.find<SessionController>().bootstrap();
  Get.put(ZlPush(Get.find<SessionController>()), permanent: true);
  ZlToast.install(rootNavigatorKey);
  bindSessionEndToast(Get.find<SessionController>());
  runApp(const Zolan());
}

class ZlScrollBehavior extends MaterialScrollBehavior {
  const ZlScrollBehavior();

  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(BuildContext context) =>
      ScrollViewKeyboardDismissBehavior.onDrag;
}

class Zolan extends StatelessWidget {
  const Zolan({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.strings.commonAppName,
      localizationsDelegates: const [
        ZlStrings.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: ZlStrings.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: ZlTheme.light,
      darkTheme: ZlTheme.dark,
      highContrastTheme: ZlTheme.highContrast,
      themeMode: ThemeMode.light,
      routerConfig: ZolanRouter.router,
      scrollBehavior: const ZlScrollBehavior(),
      builder: (context, child) {
        ZlL10n.bind(context);
        return DebugEntry(
          child: ZlTextScale.wrap(
            ZlInsets.keyboardAware(
              ZlTapAway(
                child: AnnotatedRegion<SystemUiOverlayStyle>(
                  value: ZlTheme.systemUi(Brightness.light),
                  child: ZlUpdateGate(child: child!),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
