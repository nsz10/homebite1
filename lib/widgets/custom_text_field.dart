import 'package:flutter/material.dart';
import 'package:homebite/constants/app_colors.dart';

// Rounded text field with an optional label above and icon on the left.
class CustomTextField extends StatefulWidget {
  final String hint;
  final IconData? icon;
  final TextEditingController controller;
  final String? label;
  final bool isPassword;
  final int maxLines;
  final TextInputType keyboardType;
  final String errorText;

  const CustomTextField({
    super.key,
    required this.hint,
    required this.controller,
    this.icon,
    this.label,
    this.isPassword = false,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.errorText = '',
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool hidePassword = true;

  @override
  Widget build(BuildContext context) {
    bool obscure = widget.isPassword && hidePassword;
    Widget field = TextField(
      controller: widget.controller,
      obscureText: obscure,
      keyboardType: widget.maxLines > 1
          ? TextInputType.multiline
          : widget.keyboardType,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      style: const TextStyle(
        color: AppColors.textDark,
        fontStyle: FontStyle.italic,
        fontSize: 15,
      ),
      decoration: fieldDecoration(
        hint: widget.hint,
        icon: widget.icon,
        hasError: widget.errorText.isNotEmpty,
        suffixIcon: widget.isPassword
            ? IconButton(
                onPressed: () {
                  setState(() {
                    hidePassword = !hidePassword;
                  });
                },
                icon: Icon(
                  hidePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.iconGrey,
                  size: 20,
                ),
              )
            : null,
      ),
    );

    List<Widget> children = [];
    if (widget.label != null) {
      children.add(FieldLabel(widget.label!));
    }
    children.add(field);
    if (widget.errorText.isNotEmpty) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 4),
          child: Text(
            widget.errorText,
            style: const TextStyle(color: AppColors.error, fontSize: 12),
          ),
        ),
      );
    }
    if (children.length == 1) {
      return field;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}

// Small label shown above a form field.
class FieldLabel extends StatelessWidget {
  final String text;

  const FieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textDark,
          fontSize: 13.5,
        ),
      ),
    );
  }
}

// Shared look for form fields and the category dropdown.
InputDecoration fieldDecoration({
  required String hint,
  IconData? icon,
  Widget? suffixIcon,
  bool hasError = false,
}) {
  Color borderColor = hasError ? AppColors.error : AppColors.fieldBorder;
  Color focusColor = hasError ? AppColors.error : AppColors.primary;
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      color: Color(0xFF9A9A9A),
      fontStyle: FontStyle.italic,
      fontSize: 14,
    ),
    filled: true,
    fillColor: AppColors.fieldFill,
    prefixIcon: icon == null
        ? null
        : Icon(icon, color: AppColors.iconGrey, size: 20),
    suffixIcon: suffixIcon,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: borderColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: focusColor, width: 1.4),
    ),
  );
}
