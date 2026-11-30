import 'package:flutter/material.dart';
import 'package:zolan/core/copy/home_copy.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';

// TODO(rebuild) phase 4: referral screen replaces this placeholder
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ZlScaffold(
      appBar: ZlAppBar(title: HomeCopy.rewards),
      body: SizedBox.expand(),
    );
  }
}
