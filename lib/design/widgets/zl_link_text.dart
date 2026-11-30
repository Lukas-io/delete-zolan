import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlLinkText extends StatefulWidget {
  const ZlLinkText({
    super.key,
    required this.text,
    required this.link,
    required this.onTap,
    this.textAlign = TextAlign.center,
  });

  final String text;
  final String link;
  final VoidCallback onTap;
  final TextAlign textAlign;

  @override
  State<ZlLinkText> createState() => _ZlLinkTextState();
}

class _ZlLinkTextState extends State<ZlLinkText> {
  late final TapGestureRecognizer _tap = TapGestureRecognizer()..onTap = widget.onTap;

  @override
  void didUpdateWidget(ZlLinkText oldWidget) {
    super.didUpdateWidget(oldWidget);
    _tap.onTap = widget.onTap;
  }

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Text.rich(
      textAlign: widget.textAlign,
      TextSpan(
        style: context.type.body.copyWith(color: c.inkMuted),
        children: [
          TextSpan(text: '${widget.text} '),
          TextSpan(
            text: widget.link,
            recognizer: _tap,
            style: context.type.bodyBold.copyWith(color: c.brand),
          ),
        ],
      ),
    );
  }
}

class ZlTextLink extends StatelessWidget {
  const ZlTextLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: context.type.bodyBold.copyWith(color: context.colors.brand),
        ),
      ),
    );
  }
}
