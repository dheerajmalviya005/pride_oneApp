import 'package:flutter/material.dart';

class DotsTriangleLoader extends StatelessWidget {
  final double size;
  final Duration duration;

  const DotsTriangleLoader({
    super.key,
    this.size = 28,
    this.duration = const Duration(milliseconds: 900),
  });

  static const Color _brand = Color(0xFFFDAF17);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CircularProgressIndicator(
        strokeWidth: 2.5,
        valueColor: AlwaysStoppedAnimation(_brand),
      ),
    );
  }
}
