import 'package:flutter/material.dart';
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

Future<T?> showZlPinSheet<T>(
  BuildContext context, {
  required String title,
  required ZlPinSheetSubmit<T> onSubmit,
  String? subtitle,
}) {
  return Navigator.of(context, rootNavigator: true).push<T>(
    MaterialPageRoute<T>(
      fullscreenDialog: true,
      builder: (_) => ZlPinSheet<T>(title: title, subtitle: subtitle, onSubmit: onSubmit),
    ),
  );
}

class ZlPinSheet<T> extends StatefulWidget {
  const ZlPinSheet({super.key, required this.title, required this.onSubmit, this.subtitle});

  final String title;
  final String? subtitle;
  final ZlPinSheetSubmit<T> onSubmit;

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
    final result = await widget.onSubmit(pin);
    if (!mounted) return;
    switch (result) {
      case ZlPinSheetDone<T>(:final value):
        Navigator.of(context).pop(value);
      case ZlPinSheetCancel<T>():
        Navigator.of(context).pop();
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
        title: widget.title,
        subtitle: widget.subtitle,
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
