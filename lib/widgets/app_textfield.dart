import 'package:flutter/material.dart';
import '../core/constants/colors.dart';

class AppTextField extends StatefulWidget {
  final String? label;
  final IconData? icon;

  final bool isPassword;
  final bool obscureText;

  final TextEditingController? controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;

  final bool enabled;

  const AppTextField({
    super.key,
    this.label,
    this.icon,
    this.isPassword = false,
    this.obscureText = false,
    this.controller,
    this.hintText,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.validator,
    this.enabled = true,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // same logic as RN:
    // secure = isPassword ? !showPassword : secureTextEntry
    final bool secure = widget.isPassword ? !_showPassword : widget.obscureText;

    final labelColor = isDark ? AppColors.darkText : AppColors.lightText;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final fillColor = isDark ? AppColors.darkSurface : AppColors.white;
    final hintColor = isDark ? AppColors.darkMuted2 : AppColors.lightMuted2;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.label != null && widget.label!.trim().isNotEmpty) ...[
            Text(
              widget.label!,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: labelColor,
              ),
            ),
            const SizedBox(height: 6),
          ],

          // Input Container (pill)
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: borderColor, width: 1),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                if (widget.icon != null) ...[
                  Icon(
                    widget.icon,
                    size: 18,
                    color: hintColor, // like "#999"
                  ),
                  const SizedBox(width: 10),
                ],

                Expanded(
                  child: TextFormField(
                    controller: widget.controller,
                    enabled: widget.enabled,
                    obscureText: secure,
                    keyboardType: widget.keyboardType,
                    textInputAction: widget.textInputAction,
                    onChanged: widget.onChanged,
                    validator: widget.validator,
                    style: TextStyle(fontSize: 14, color: labelColor),
                    decoration: InputDecoration(
                      hintText: widget.hintText,
                      hintStyle: TextStyle(color: hintColor, fontSize: 14),
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),

                if (widget.isPassword) ...[
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () => setState(() => _showPassword = !_showPassword),
                    borderRadius: BorderRadius.circular(999),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(
                        _showPassword ? Icons.visibility_off : Icons.visibility,
                        size: 18,
                        color: hintColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
