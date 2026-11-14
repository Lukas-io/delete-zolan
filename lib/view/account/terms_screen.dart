import 'package:flutter/material.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ZlScaffold(
      appBar: ZlAppBar(title: AccountCopy.termsTitle),
      body: SizedBox.expand(),
    );
  }
}
