  import 'package:flutter/material.dart';

class DotsTriangleLoader extends StatefulWidget {
  final double size; // overall box size
  final double dotSize; // dot diameter
  final Duration duration;

  const DotsTriangleLoader({
    super.key,
    this.size = 32,
    this.dotSize = 7,
    this.duration = const Duration(milliseconds: 900),
  });

  @override
  State<DotsTriangleLoader> createState() => _DotsTriangleLoaderState();
}

class _DotsTriangleLoaderState extends State<DotsTriangleLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ac;

  static const Color _brand = Color(0xFFFDAF17);

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(vsync: this, duration: widget.duration)..repeat();
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  double _phaseValue(double t, double phase) {
    // shift t by phase (0..1), wrap
    final x = (t + phase) % 1.0;
    // triangle wave 0..1..0
    final tri = x < 0.5 ? (x / 0.5) : ((1 - x) / 0.5);
    return tri;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final d = widget.dotSize;

    // Triangle points (top, bottom-left, bottom-right)
    final top = Offset(s / 2, d / 2);
    final bl = Offset(d / 2, s - d / 2);
    final br = Offset(s - d / 2, s - d / 2);

    return SizedBox(
      width: s,
      height: s,
      child: AnimatedBuilder(
        animation: _ac,
        builder: (_, __) {
          final t = _ac.value;

          // 3 phases for 3 dots
          final v0 = _phaseValue(t, 0.0);
          final v1 = _phaseValue(t, 0.33);
          final v2 = _phaseValue(t, 0.66);

          Widget dot(Offset p, double v) {
            final scale = 0.75 + (v * 0.55); // 0.75..1.30
            final opacity = 0.35 + (v * 0.65); // 0.35..1.0

            return Positioned(
              left: p.dx - d / 2,
              top: p.dy - d / 2,
              child: Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: opacity,
                  child: Container(
                    width: d,
                    height: d,
                    decoration: const BoxDecoration(
                      color: _brand,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          }

          return Stack(
            clipBehavior: Clip.none,
            children: [dot(top, v0), dot(bl, v1), dot(br, v2)],
          );
        },
      ),
    );
  }
}
