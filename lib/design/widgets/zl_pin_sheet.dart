import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/router/common_routes.dart';
import 'package:zolan/design/widgets/zl_pin_scaffold.dart';

sealed class ZlPinSheetResult<T> {
  const ZlPinSheetResult();

  const factory ZlPinSheetResult.done(T value) = ZlPinSheetDone<T>;

  const factory ZlPinSheetResult.retry(String error) = ZlPinSheetRetry<T>;

  const factory ZlPinSheetResult.cancel() = ZlPinSheetCancel<T>;
}

final class ZlPinSheetDone<T> extends ZlPinSheetResult<T> {
  const ZlPinSheetDone(this.value);

  final T value;
}

final class ZlPinSheetRetry<T> extends ZlPinSheetResult<T> {
  const ZlPinSheetRetry(this.error);

  final String error;
}

final class ZlPinSheetCancel<T> extends ZlPinSheetResult<T> {
  const ZlPinSheetCancel();
}

typedef ZlPinSheetSubmit<T> = Future<ZlPinSheetResult<T>> Function(String pin);

class ZlPinSheetArgs<T> {
  const ZlPinSheetArgs({required this.title, required this.onSubmit, this.subtitle});

  final String title;
  final String? subtitle;
  final ZlPinSheetSubmit<T> onSubmit;
}

Future<T?> showZlPinSheet<T>(
  BuildContext context, {
  required String title,
  required ZlPinSheetSubmit<T> onSubmit,
  String? subtitle,
}) {
  return context.push<T>(
    CommonRoutes.pinSheet,
    extra: ZlPinSheetArgs<T>(title: title, subtitle: subtitle, onSubmit: onSubmit),
  );
}

class ZlPinSheet<T> extends StatefulWidget {
  const ZlPinSheet({super.key, required this.args});

  final ZlPinSheetArgs<T> args;

  @override
  State<ZlPinSheet<T>> createState() => _ZlPinSheetState<T>();
}

class _ZlPinSheetState<T> extends State<ZlPinSheet<T>> {
  final GlobalKey<ZlPinScaffoldState> _pad = GlobalKey<ZlPinScaffoldState>();
  String? _error;
  int _errorSignal = 0;
  bool _isLoading = false;

  Future<void> _submit(String pin) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final result = await widget.args.onSubmit(pin);
    if (!mounted) return;
    switch (result) {
      case ZlPinSheetDone<T>(:final value):
        context.pop(value);
      case ZlPinSheetCancel<T>():
        context.pop();
      case ZlPinSheetRetry<T>(:final error):
        setState(() {
          _isLoading = false;
          _error = error;
          _errorSignal++;
        });
        _pad.currentState?.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isLoading,
      child: ZlPinScaffold(
        key: _pad,
        title: widget.args.title,
        subtitle: widget.args.subtitle,
        error: _error,
        errorSignal: _errorSignal,
        isLoading: _isLoading,
        onChanged: () {
          if (_error != null) setState(() => _error = null);
        },
        onCompleted: _submit,
      ),
    );
  }
}
