import 'package:flutter/widgets.dart';

class ZlFocusArea extends StatelessWidget {
  const ZlFocusArea({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  static void _focusFirstField(BuildContext context) {
    EditableTextState? field;
    void visit(Element element) {
      if (field != null) return;
      if (element is StatefulElement && element.state is EditableTextState) {
        field = element.state as EditableTextState;
        return;
      }
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    field?.requestKeyboard();
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (areaContext) => TextFieldTapRegion(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            onTap?.call();
            _focusFirstField(areaContext);
          },
          child: child,
        ),
      ),
    );
  }
}
