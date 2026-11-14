import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/model/auth/signup_step.dart';

class SignupStepActions {
  final Map<SignupStep, ZlTapCallback> _actions = {};

  void register(SignupStep step, ZlTapCallback action) => _actions[step] = action;

  void unregister(SignupStep step, ZlTapCallback action) {
    if (_actions[step] == action) _actions.remove(step);
  }

  FutureOr<void> run(SignupStep step) => _actions[step]?.call();
}

class SignupActionScope extends InheritedWidget {
  const SignupActionScope({super.key, required this.actions, required super.child});

  final SignupStepActions actions;

  static SignupStepActions of(BuildContext context) {
    return context.getInheritedWidgetOfExactType<SignupActionScope>()!.actions;
  }

  @override
  bool updateShouldNotify(SignupActionScope oldWidget) => actions != oldWidget.actions;
}

mixin SignupStepAction<T extends StatefulWidget> on State<T> {
  SignupStep get actionStep;

  ZlTapCallback get action;

  late final SignupStepActions _registry = SignupActionScope.of(context);

  @override
  void initState() {
    super.initState();
    _registry.register(actionStep, action);
  }

  @override
  void dispose() {
    _registry.unregister(actionStep, action);
    super.dispose();
  }
}
