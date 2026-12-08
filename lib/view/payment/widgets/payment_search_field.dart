import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';

class PaymentSearchField extends StatelessWidget {
  const PaymentSearchField({super.key, required this.onChanged, this.controller, this.placeholder});

  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final String? placeholder;

  @override
  Widget build(BuildContext context) {
    return ZlTextField(
      controller: controller,
      placeholder: placeholder ?? context.strings.paymentSearchPlaceholder,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.search,
      textCapitalization: TextCapitalization.none,
      autocorrect: false,
      enableSuggestions: false,
      showsClear: true,
      onChanged: onChanged,
      leading: ZlIcon(ZlIcons.search, size: ZlSize.iconField, color: context.colors.inkPlaceholder),
    );
  }
}
