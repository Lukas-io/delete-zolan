import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';

const double _wheelHeight = 216;
const double _wheelTextSize = 21;

Future<DateTime?> showZlDatePicker(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  final clamped = initial.isBefore(first) ? first : (initial.isAfter(last) ? last : initial);
  if (defaultTargetPlatform != TargetPlatform.iOS) {
    return showDatePicker(context: context, initialDate: clamped, firstDate: first, lastDate: last);
  }
  return showZlSheet<DateTime>(
    context,
    builder: (sheetContext) => _DateWheelSheet(initial: clamped, first: first, last: last),
  );
}

class _DateWheelSheet extends StatefulWidget {
  const _DateWheelSheet({required this.initial, required this.first, required this.last});

  final DateTime initial;
  final DateTime first;
  final DateTime last;

  @override
  State<_DateWheelSheet> createState() => _DateWheelSheetState();
}

class _DateWheelSheetState extends State<_DateWheelSheet> {
  late DateTime _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: _wheelHeight,
          child: CupertinoTheme(
            data: CupertinoThemeData(
              brightness: Theme.of(context).brightness,
              textTheme: CupertinoTextThemeData(
                dateTimePickerTextStyle: TextStyle(color: c.ink, fontSize: _wheelTextSize),
              ),
            ),
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.date,
              initialDateTime: widget.initial,
              minimumDate: widget.first,
              maximumDate: widget.last,
              onDateTimeChanged: (value) => _selected = value,
            ),
          ),
        ),
        const SizedBox(height: ZlSpace.s4),
        ZlButton(
          label: context.strings.commonDone,
          onPressed: () => Navigator.of(context).pop(DateTime(_selected.year, _selected.month, _selected.day)),
        ),
      ],
    );
  }
}
