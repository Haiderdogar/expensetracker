import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    this.controller,
    required this.label,
    this.initialValue,
    this.inputStyle,
    this.amountSymbol,
    this.rowIcon,
    this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.prefixIcon,
    this.prefix,
    this.suffixIcon,
    this.obscureText = false,
    this.maxLines = 1,
    this.validator,
    this.onChanged,
  });

  final TextEditingController? controller;
  final String label;
  final String? initialValue;
  final TextStyle? inputStyle;
  final String? amountSymbol;
  final IconData? rowIcon;
  final String? hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  // Backwards-compatible icon parameter
  final IconData? prefixIcon;
  // New: allow a full widget prefix (e.g., currency symbol Text)
  final Widget? prefix;
  final Widget? suffixIcon;
  final bool obscureText;
  final int maxLines;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final plain = rowIcon != null || amountSymbol != null;
    final input = TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      style: inputStyle ?? (plain ? const TextStyle(fontSize: 14.5) : null),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      obscureText: obscureText,
      maxLines: maxLines,
      minLines: rowIcon == null ? null : 1,
      validator: validator,
      onChanged: onChanged,
      textAlign: rowIcon != null ? TextAlign.end : TextAlign.start,
      decoration: plain
          ? InputDecoration(
              hintText: hint,
              hintStyle: amountSymbol != null
                  ? inputStyle?.copyWith(color: c.onSurfaceVariant)
                  : TextStyle(color: c.onSurfaceVariant, fontSize: 14),
              filled: false,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                vertical: amountSymbol == null ? 20 : 6,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
            )
          : InputDecoration(
              hintText: hint,
              prefixIcon:
                  prefix ?? (prefixIcon != null ? Icon(prefixIcon) : null),
              suffixIcon: suffixIcon,
            ),
    );
    if (amountSymbol != null) {
      return Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: c.onSurfaceVariant,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 68),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    amountSymbol!.trim(),
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w500,
                      color: c.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(child: IntrinsicWidth(child: input)),
            ],
          ),
        ],
      );
    }
    if (rowIcon != null) {
      return Row(
        children: [
          Icon(rowIcon, color: c.onSurfaceVariant, size: 20),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 12),
          Expanded(child: input),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        input,
      ],
    );
  }
}
