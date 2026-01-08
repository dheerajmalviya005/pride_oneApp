import 'package:flutter/material.dart';
import '../core/constants/colors.dart';

class SkeletonBox extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;
  final EdgeInsetsGeometry? margin;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 10,
    this.margin,
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ac;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = AppColors.isDark(context)
        ? const Color(0xFF1B1B1B)
        : const Color(0xFFF1F1F1);

    final highlight = AppColors.isDark(context)
        ? const Color(0xFF2A2A2A)
        : const Color(0xFFFFFFFF);

    return AnimatedBuilder(
      animation: _ac,
      builder: (_, __) {
        final t = _ac.value;

        return Container(
          margin: widget.margin,
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.2 + t * 2.4, 0),
              end: Alignment(1.2 + t * 2.4, 0),
              colors: [
                base,
                highlight.withOpacity(AppColors.isDark(context) ? 0.25 : 0.75),
                base,
              ],
              stops: const [0.1, 0.5, 0.9],
            ),
          ),
        );
      },
    );
  }
}

/// Common text line skeleton
class SkeletonLine extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;
  final EdgeInsetsGeometry? margin;

  const SkeletonLine({
    super.key,
    this.width,
    this.height = 12,
    this.radius = 10,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(
      width: width,
      height: height,
      radius: radius,
      margin: margin,
    );
  }
}

/// Circle skeleton (avatar/logo)
class SkeletonCircle extends StatelessWidget {
  final double size;
  final EdgeInsetsGeometry? margin;

  const SkeletonCircle({super.key, this.size = 42, this.margin});

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(
      width: size,
      height: size,
      radius: size / 2,
      margin: margin,
    );
  }
}

/// Card skeleton (good for IPO / Corporate cards)
class SkeletonCard extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final double radius;

  const SkeletonCard({
    super.key,
    this.padding = const EdgeInsets.all(14),
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = AppColors.card(context);
    final border = AppColors.isDark(context)
        ? AppColors.border(context)
        : const Color(0xFFFFEECC);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header row
          Row(
            children: [
              const SkeletonCircle(size: 50),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    SkeletonLine(height: 14, width: 160),
                    SizedBox(height: 8),
                    SkeletonLine(height: 10, width: 110),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 2x2 pills
          Row(
            children: const [
              Expanded(child: SkeletonBox(height: 44, radius: 12)),
              SizedBox(width: 10),
              Expanded(child: SkeletonBox(height: 44, radius: 12)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: const [
              Expanded(child: SkeletonBox(height: 44, radius: 12)),
              SizedBox(width: 10),
              Expanded(child: SkeletonBox(height: 44, radius: 12)),
            ],
          ),

          const SizedBox(height: 14),

          // button
          const SkeletonBox(height: 44, radius: 12),
        ],
      ),
    );
  }
}

/// List skeleton helper
class SkeletonList extends StatelessWidget {
  final int itemCount;
  final EdgeInsetsGeometry padding;
  final double gap;
  final Widget Function(int index)? itemBuilder;

  const SkeletonList({
    super.key,
    this.itemCount = 6,
    this.padding = EdgeInsets.zero,
    this.gap = 12,
    this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      itemCount: itemCount,
      separatorBuilder: (_, __) => SizedBox(height: gap),
      itemBuilder: (_, i) => itemBuilder?.call(i) ?? const SkeletonCard(),
    );
  }
}
