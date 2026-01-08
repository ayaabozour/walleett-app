import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:walleett_app/helpers/consts.dart';

class TextFieldWidget extends StatelessWidget {
  const TextFieldWidget({
    super.key,
    required this.controller,
    this.label,
    this.horizontalPadding = 16,
    this.verticalPadding = 8,
    required this.validator,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.prefixWidget,
    this.suffixWidget,
    this.obscureText = false,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String? label;
  final double horizontalPadding;
  final double verticalPadding;
  final FormFieldValidator<String> validator;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? prefixWidget;
  final Widget? suffixWidget;
  final bool obscureText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(label!, style: labelSmall.copyWith()),
            ),
          TextFormField(
            controller: controller,
            enabled: enabled,
            obscureText: obscureText,
            inputFormatters: inputFormatters,
            validator: validator,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              prefixIcon: prefixWidget,
              suffixIcon: suffixWidget,
              filled: !enabled,
              fillColor: !enabled ? Colors.grey.shade200 : null,
              border: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.grey),
                borderRadius: BorderRadius.circular(16),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: primaryColor, width: 1.5),
                borderRadius: BorderRadius.circular(16),
              ),
              disabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.grey),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
