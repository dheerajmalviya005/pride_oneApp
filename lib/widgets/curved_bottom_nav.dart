import 'package:flutter/material.dart';

class CurvedBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CurvedBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const double _barHeight = 70;
  static const double _fabSize = 65;
  static const double _fabTop = -48;

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    if (keyboardOpen) return const SizedBox.shrink();

    final w = MediaQuery.of(context).size.width;

    return SizedBox(
      height: _barHeight + 10,
      width: w,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          // Positioned(
          //   bottom: -10,
          //   left: 0,
          //   right: 0,
          //   child: CustomPaint(
          //     size: Size(w, _barHeight + 20),
          //     painter: _CurvedBarPainter(
          //       bgColor: Colors.white,
          //       borderColor: const Color(0xFFFEC657),
          //     ),
          //   ),
          // ),
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: SizedBox(
              height: _barHeight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _tabItem(label: "Home", icon: Icons.home, index: 0),
                  _tabItem(label: "Market", icon: Icons.show_chart, index: 1),

                  // _searchTab(), // ✅ NOW CLICKABLE

                  // _tabItem(label: "Watchlist", icon: Icons.pie_chart, index: 3),
                  _tabItem(label: "Profile", icon: Icons.person, index: 4),
                ],
              ),
            ),
          ),

          // ✅ Center FAB
          // Positioned(
          //   top: _fabTop,
          //   child: Material(
          //     color: Colors.transparent,
          //     child: InkWell(
          //       borderRadius: BorderRadius.circular(_fabSize / 2),
          //       onTap: () => onTap(2),
          //       child: Container(
          //         width: _fabSize,
          //         height: _fabSize,
          //         decoration: BoxDecoration(
          //           color: const Color(0xFFFEC657),
          //           shape: BoxShape.circle,
          //           boxShadow: [
          //             BoxShadow(
          //               color: Colors.black.withOpacity(0.25),
          //               blurRadius: 8,
          //               offset: const Offset(0, 3),
          //             ),
          //           ],
          //         ),
          //         child: const Icon(
          //           Icons.search,
          //           color: Colors.white,
          //           size: 30,
          //         ),
          //       ),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  // ✅ FIXED: now this label-area is also tappable
  // Widget _searchTab() {
  //   final bool active = currentIndex == 2;
  //   final color = active ? const Color(0xFFFEC657) : const Color(0xFFAAAAAA);

  //   return Expanded(
  //     child: InkWell(
  //       onTap: () => onTap(2), // ✅ ADDED
  //       child: Column(
  //         mainAxisAlignment: MainAxisAlignment.end,
  //         children: [
  //           const SizedBox(height: 40),
  //           Padding(
  //             padding: const EdgeInsets.only(bottom: 8),
  //             child: Text(
  //               "Search",
  //               maxLines: 1,
  //               overflow: TextOverflow.ellipsis,
  //               style: TextStyle(
  //                 color: color,
  //                 fontSize: 12,
  //                 fontWeight: FontWeight.w600,
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _tabItem({
    required String label,
    required IconData icon,
    required int index,
  }) {
    final bool active = currentIndex == index;
    final color = active ? const Color(0xFFFEC657) : const Color(0xFFAAAAAA);

    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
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

// class _CurvedBarPainter extends CustomPainter {
//   final Color bgColor;
//   final Color borderColor;

//   _CurvedBarPainter({required this.bgColor, required this.borderColor});

//   @override
//   void paint(Canvas canvas, Size size) {
//     final w = size.width;
//     final h = size.height;

//     const centerRadius = 38.0;
//     const centerOffset = centerRadius + 12;

//     final path = Path()
//       ..moveTo(0, 10)
//       ..quadraticBezierTo(0, 0, 10, 0)
//       ..lineTo(w / 2 - centerOffset, 0)
//       ..cubicTo(w / 2 - 30, 0, w / 2 - 30, 22, w / 2, 30)
//       ..cubicTo(w / 2 + 30, 22, w / 2 + 30, 0, w / 2 + centerOffset, 0)
//       ..lineTo(w - 10, 0)
//       ..quadraticBezierTo(w, 0, w, 10)
//       ..lineTo(w, h - 10)
//       ..quadraticBezierTo(w, h, w - 10, h)
//       ..lineTo(10, h)
//       ..quadraticBezierTo(0, h, 0, h - 10)
//       ..close();

//     final fillPaint = Paint()..color = bgColor;
//     canvas.drawPath(path, fillPaint);

//     final borderPath = Path()
//       ..moveTo(0, 10)
//       ..quadraticBezierTo(0, 0, 10, 0)
//       ..lineTo(w / 2 - centerOffset, 0)
//       ..cubicTo(w / 2 - 30, 0, w / 2 - 30, 30, w / 2, 30)
//       ..cubicTo(w / 2 + 30, 30, w / 2 + 30, 0, w / 2 + centerOffset, 0)
//       ..lineTo(w - 10, 0)
//       ..quadraticBezierTo(w, 0, w, 10);

//     final borderPaint = Paint()
//       ..color = borderColor
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 1.5;

//     canvas.drawPath(borderPath, borderPaint);
//   }

//   @override
//   bool shouldRepaint(covariant _CurvedBarPainter oldDelegate) => false;
// }
