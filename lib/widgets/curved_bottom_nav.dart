import 'package:flutter/material.dart';
import '../core/constants/app_icons.dart';
import '../core/constants/assets.dart';

class CurvedBottomNav extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CurvedBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<CurvedBottomNav> createState() => _CurvedBottomNavState();
}

class _CurvedBottomNavState extends State<CurvedBottomNav>
    with SingleTickerProviderStateMixin {
  static const double _barHeight = 70;
  static const double _fabSize = 65;
  static const double _fabTop = -48;

  late final AnimationController _logoController;
  late final Animation<double> _logoBounceAnimation;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _logoBounceAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0,
          end: -30,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: -30,
          end: 0,
        ).chain(CurveTween(curve: Curves.bounceOut)),
        weight: 65,
      ),
    ]).animate(_logoController);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _logoController.forward();
      }
    });
  }

  void _playCenterBounce() {
    if (!_logoController.isAnimating) {
      _logoController.forward(from: 0);
    } else {
      _logoController
        ..stop()
        ..forward(from: 0);
    }
  }

  void _handleTabTap(int index) {
    _playCenterBounce();
    widget.onTap(index);
  }

  @override
  void dispose() {
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    if (keyboardOpen) return const SizedBox.shrink();

    final w = MediaQuery.of(context).size.width;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: _barHeight + 10,
      width: w,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: -10,
            left: 0,
            right: 0,
            child: CustomPaint(
              size: Size(w, _barHeight + 20),
              painter: _CurvedBarPainter(
                bgColor: isDark ? const Color(0xFF121212) : Colors.white,
                borderColor: const Color(0xFFFEC657),
              ),
            ),
          ),
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: SizedBox(
              height: _barHeight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _tabItem(
                    context: context,
                    label: "Home",
                    icon: Icons.home,
                    index: 0,
                  ),
                  _tabItem(
                    context: context,
                    label: "Market",
                    icon: Icons.show_chart,
                    index: 1,
                  ),
                  _searchTab(context),
                  _tabItem(
                    context: context,
                    label: "Service",
                    icon: Icons.pie_chart,
                    index: 3,
                  ),
                  _tabItem(
                    context: context,
                    label: "Profile",
                    icon: Icons.person,
                    index: 4,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: _fabTop,
            child: AnimatedBuilder(
              animation: _logoBounceAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _logoBounceAnimation.value),
                  child: child,
                );
              },
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(_fabSize / 2),
                  onTap: () => _handleTabTap(2),
                  child: Container(
                    width: _fabSize,
                    height: _fabSize,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEC657),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.black.withOpacity(0.6)
                              : Colors.black.withOpacity(0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Center(
                      child: SizedBox(
                        width: 30,
                        height: 30,
                        child: Image.asset(
                          AppAssets.searchLogo,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchTab(BuildContext context) {
    final bool active = widget.currentIndex == 2;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final color = active
        ? const Color(0xFFFEC657)
        : (isDark ? Colors.white54 : const Color(0xFFAAAAAA));

    return Expanded(
      child: InkWell(
        onTap: () => _handleTabTap(2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                "News",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabItem({
    required BuildContext context,
    required String label,
    required IconData icon,
    required int index,
  }) {
    final bool active = widget.currentIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final color = active
        ? const Color(0xFFFEC657)
        : (isDark ? Colors.white54 : const Color(0xFFAAAAAA));

    return Expanded(
      child: InkWell(
        onTap: () => _handleTabTap(index),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurvedBarPainter extends CustomPainter {
  final Color bgColor;
  final Color borderColor;

  _CurvedBarPainter({required this.bgColor, required this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    const centerRadius = 38.0;
    const centerOffset = centerRadius + 12;

    final path = Path()
      ..moveTo(0, 10)
      ..quadraticBezierTo(0, 0, 10, 0)
      ..lineTo(w / 2 - centerOffset, 0)
      ..cubicTo(w / 2 - 30, 0, w / 2 - 30, 22, w / 2, 30)
      ..cubicTo(w / 2 + 30, 22, w / 2 + 30, 0, w / 2 + centerOffset, 0)
      ..lineTo(w - 10, 0)
      ..quadraticBezierTo(w, 0, w, 10)
      ..lineTo(w, h - 10)
      ..quadraticBezierTo(w, h, w - 10, h)
      ..lineTo(10, h)
      ..quadraticBezierTo(0, h, 0, h - 10)
      ..close();

    final fillPaint = Paint()..color = bgColor;
    canvas.drawPath(path, fillPaint);

    final borderPath = Path()
      ..moveTo(0, 10)
      ..quadraticBezierTo(0, 0, 10, 0)
      ..lineTo(w / 2 - centerOffset, 0)
      ..cubicTo(w / 2 - 30, 0, w / 2 - 30, 30, w / 2, 30)
      ..cubicTo(w / 2 + 30, 30, w / 2 + 30, 0, w / 2 + centerOffset, 0)
      ..lineTo(w - 10, 0)
      ..quadraticBezierTo(w, 0, w, 10);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawPath(borderPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _CurvedBarPainter oldDelegate) =>
      oldDelegate.bgColor != bgColor || oldDelegate.borderColor != borderColor;
}