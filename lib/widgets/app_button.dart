import 'package:flutter/material.dart';
import '../core/constants/colors.dart';

enum IconPosition { left, right }

class AppButton extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;

  final IconData? icon;
  final double iconSize;
  final Color? iconColor;
  final IconPosition iconPosition;

  final Color? backgroundColor;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry? padding;
  final BorderRadiusGeometry? borderRadius;
  final bool loading;

  const AppButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.icon,
    this.iconSize = 20,
    this.iconColor,
    this.iconPosition = IconPosition.left,
    this.backgroundColor,
    this.textStyle,
    this.padding,
    this.borderRadius,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.primary,
          padding: padding ?? const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius ?? BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null && iconPosition == IconPosition.left) ...[
                    Icon(
                      icon,
                      size: iconSize,
                      color: iconColor ?? Colors.white,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Text(
                    title,
                    style:
                        textStyle ??
                        Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (icon != null && iconPosition == IconPosition.right) ...[
                    const SizedBox(width: 10),
                    Icon(
                      icon,
                      size: iconSize,
                      color: iconColor ?? Colors.white,
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
