import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';

class ZlTextArea extends StatefulWidget {
  const ZlTextArea({super.key, required this.controller, this.onChanged, this.autofocus = false});

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  static const double height = 112;

  @override
  State<ZlTextArea> createState() => _ZlTextAreaState();
}

class _ZlTextAreaState extends State<ZlTextArea> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TextFieldTapRegion(
      child: ZlFieldFrame(
        height: ZlTextArea.height,
        isFocused: _focus.hasFocus,
        padding: const EdgeInsets.all(ZlSpace.s3),
        child: TextField(
          controller: widget.controller,
          focusNode: _focus,
          autofocus: widget.autofocus,
          maxLines: null,
          expands: true,
          textAlignVertical: TextAlignVertical.top,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          onChanged: widget.onChanged,
          scrollPadding: ZlInput.scrollPadding,
          style: context.type.bodyMedium,
          cursorColor: c.brand,
          decoration: const InputDecoration.collapsed(hintText: null),
        ),
      ),
    );
  }
}
