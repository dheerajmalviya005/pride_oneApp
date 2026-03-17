// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';

// import '../../core/constants/app_icons.dart';
// import '../../core/constants/colors.dart';
// import '../../core/constants/assets.dart';
// import '../../widgets/app_scaffold.dart';

// import './corporate_actions_model/action_model.dart';

// class CorporateActionsScreen extends StatefulWidget {
//   const CorporateActionsScreen({super.key});

//   @override
//   State<CorporateActionsScreen> createState() => _CorporateActionsScreenState();
// }

// class _CorporateActionsScreenState extends State<CorporateActionsScreen> {
//   String tab = "ann";

//   // ✅ Must-use Image from AppAssets
//   final ImageProvider corporateLogo = const AssetImage(
//     AppAssets.corporateActions,
//   );

//   static const _tabs = [
//     _TabItem(
//       id: "ann",
//       label: "Announcements",
//       icon: AppIcons.ionNewspaperOutline,
//     ),
//     _TabItem(
//       id: "board",
//       label: "Board Meetings",
//       icon: AppIcons.ionGiftOutline,
//     ),
//     _TabItem(id: "agm", label: "Board Meet", icon: AppIcons.ionCalendarOutline),
//   ];

//   late final List<_Announcement> data = [
//     _Announcement(
//       id: "1",
//       company: "Wipro",
//       logo: corporateLogo,
//       title: "Announcement Under Regulations",
//       date: "5 September 2025",
//       time: "3:23 PM",
//       change: 17.8,
//       series: const [8, 9, 8.6, 9.2, 9.1, 9.4, 10.1, 9.9, 11.3, 7.4],
//     ),
//     _Announcement(
//       id: "2",
//       company: "Wipro",
//       logo: corporateLogo,
//       title: "Announcement Under Regulations",
//       date: "5 September 2025",
//       time: "3:23 PM",
//       change: 17.8,
//       series: const [7.5, 8.2, 8.1, 8.6, 9.1, 9.8, 10.2, 9.4, 10.8, 7.2],
//     ),
//   ];

//   void openModal(_Announcement item) {
//     showActionModel(context, data: item);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AppScaffold(
//       title: "Corporate Actions",
//       menuKey: "corporate_actions",
//       child: SingleChildScrollView(
//         physics: const BouncingScrollPhysics(),
//         child: Padding(
//           padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _Tabs(
//                 value: tab,
//                 onChange: (v) => setState(() => tab = v),
//                 items: _tabs,
//               ),
//               const SizedBox(height: 10),

//               _TitleRow(
//                 title: "Announcements",
//                 count: "30",
//                 onFilter: () {
//                   // filter button tap
//                 },
//               ),

//               const SizedBox(height: 8),

//               ...data.map(
//                 (it) => Padding(
//                   padding: const EdgeInsets.only(bottom: 12),
//                   child: _AnnouncementCard(
//                     item: it,
//                     onView: () => openModal(it),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ===========================================================
// // TOP TABS (Horizontal)
// // ===========================================================

// class _TabItem {
//   final String id;
//   final String label;
//   final IconData icon;
//   const _TabItem({required this.id, required this.label, required this.icon});
// }

// class _Tabs extends StatelessWidget {
//   final String value;
//   final ValueChanged<String> onChange;
//   final List<_TabItem> items;

//   const _Tabs({
//     required this.value,
//     required this.onChange,
//     required this.items,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final brand = AppColors.primary;

//     return SingleChildScrollView(
//       scrollDirection: Axis.horizontal,
//       physics: const BouncingScrollPhysics(),
//       child: Row(
//         children: items.map((t) {
//           final active = value == t.id;
//           return Padding(
//             padding: const EdgeInsets.only(right: 8),
//             child: InkWell(
//               borderRadius: BorderRadius.circular(20),
//               onTap: () => onChange(t.id),
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 8,
//                 ),
//                 decoration: BoxDecoration(
//                   color: active ? brand : Colors.transparent,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(
//                       t.icon,
//                       size: 14,
//                       color: active ? Colors.white : Colors.black,
//                     ),
//                     const SizedBox(width: 6),
//                     Text(
//                       t.label,
//                       style: TextStyle(
//                         fontSize: 13.3,
//                         fontWeight: active ? FontWeight.w700 : FontWeight.w500,
//                         color: active ? Colors.white : Colors.black,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }
// }

// // ===========================================================
// // Title Row + Count + Filter SVG (✅ MUST USE AppAssets.SvgPicture)
// // ===========================================================

// class _TitleRow extends StatelessWidget {
//   final String title;
//   final String count;
//   final VoidCallback onFilter;

//   const _TitleRow({
//     required this.title,
//     required this.count,
//     required this.onFilter,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final brand = AppColors.primary;
//     final text = const Color(0xFF101114);

//     return Row(
//       children: [
//         Expanded(
//           child: Text(
//             title,
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.w700,
//               color: text,
//             ),
//           ),
//         ),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 10),
//           height: 23,
//           decoration: BoxDecoration(
//             color: brand,
//             borderRadius: BorderRadius.circular(14),
//           ),
//           alignment: Alignment.center,
//           child: Text(
//             count,
//             style: const TextStyle(
//               color: Colors.white,
//               fontWeight: FontWeight.w800,
//               fontSize: 12,
//             ),
//           ),
//         ),
//         const SizedBox(width: 8),
//         InkWell(
//           onTap: onFilter,
//           borderRadius: BorderRadius.circular(16),
//           child: SizedBox(
//             width: 32,
//             height: 32,
//             child: Center(
//               child: SvgPicture.asset(
//                 AppAssets.SvgPicture, // ✅ use this only
//                 width: 22,
//                 height: 22,
//                 colorFilter: const ColorFilter.mode(
//                   Color(0xFFFDAF17),
//                   BlendMode.srcIn,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// // ===========================================================
// // Announcement Card
// // ===========================================================

// class _Announcement {
//   final String id;
//   final String company;
//   final ImageProvider logo;
//   final String title;
//   final String date;
//   final String time;
//   final double change;
//   final List<double> series;

//   const _Announcement({
//     required this.id,
//     required this.company,
//     required this.logo,
//     required this.title,
//     required this.date,
//     required this.time,
//     required this.change,
//     required this.series,
//   });
// }

// class _AnnouncementCard extends StatelessWidget {
//   final _Announcement item;
//   final VoidCallback onView;

//   const _AnnouncementCard({required this.item, required this.onView});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         border: Border.all(color: const Color(0xFFFFF0CD), width: 2),
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 60,
//                 height: 60,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 clipBehavior: Clip.antiAlias,
//                 child: Center(
//                   child: Image(
//                     image: item.logo,
//                     width: 60,
//                     height: 60,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       item.company,
//                       style: const TextStyle(
//                         fontSize: 14.24,
//                         fontWeight: FontWeight.w700,
//                         color: Color(0xFF101114),
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     const Text(
//                       "ANNOUNCEMENTS",
//                       style: TextStyle(
//                         fontSize: 10,
//                         fontWeight: FontWeight.w600,
//                         color: Color(0xFF6B6E75),
//                         letterSpacing: 1,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.end,
//                 children: [
//                   Text(
//                     item.date,
//                     style: const TextStyle(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w400,
//                       color: Color(0xFF101114),
//                     ),
//                   ),
//                   Text(
//                     item.time,
//                     style: const TextStyle(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w400,
//                       color: Color(0xFF101114),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),

//           // ✅ keep same sparkline logic; make width responsive instead of fixed 340
//           LayoutBuilder(
//             builder: (context, c) {
//               final w = c.maxWidth;
//               return Sparkline(data: item.series, width: w, height: 90);
//             },
//           ),

//           const SizedBox(height: 8),

//           Text(
//             item.title,
//             style: const TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w700,
//               color: Color(0xFF101114),
//             ),
//           ),
//           const SizedBox(height: 10),

//           InkWell(
//             onTap: onView,
//             borderRadius: BorderRadius.circular(12),
//             child: Container(
//               width: double.infinity,
//               padding: const EdgeInsets.symmetric(vertical: 10),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 border: Border.all(color: AppColors.primary, width: 2),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               alignment: Alignment.center,
//               child: const Text(
//                 "View Details",
//                 style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w800,
//                   color: Color(0xFF101114),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ===========================================================
// // Sparkline (CustomPainter + tooltip like RN)
// // ===========================================================

// class Sparkline extends StatefulWidget {
//   final List<double> data;
//   final double width;
//   final double height;

//   const Sparkline({
//     super.key,
//     required this.data,
//     required this.width,
//     required this.height,
//   });

//   @override
//   State<Sparkline> createState() => _SparklineState();
// }

// class _SparklineState extends State<Sparkline> {
//   int? _idx;

//   @override
//   Widget build(BuildContext context) {
//     if (widget.data.isEmpty) return const SizedBox.shrink();

//     return SizedBox(
//       width: widget.width,
//       height: widget.height,
//       child: GestureDetector(
//         onTapDown: (d) => _setFromX(d.localPosition.dx),
//         onPanStart: (d) => _setFromX(d.localPosition.dx),
//         onPanUpdate: (d) => _setFromX(d.localPosition.dx),
//         onPanEnd: (_) => setState(() => _idx = null),
//         child: CustomPaint(
//           painter: _SparkPainter(data: widget.data, activeIndex: _idx),
//         ),
//       ),
//     );
//   }

//   void _setFromX(double x) {
//     final n = widget.data.length;
//     final pad = 6.0;
//     final w = widget.width;
//     final segW = n > 1 ? (w - pad * 2) / (n - 1) : (w - pad * 2);
//     final raw = ((x - pad) / (segW == 0 ? 1 : segW)).round();
//     final idx = raw.clamp(0, n - 1);
//     setState(() => _idx = idx);
//   }
// }

// class _SparkPainter extends CustomPainter {
//   final List<double> data;
//   final int? activeIndex;

//   _SparkPainter({required this.data, required this.activeIndex});

//   @override
//   void paint(Canvas canvas, Size size) {
//     const pad = 6.0;
//     const green = Color(0xFF58BD7D);

//     final minV = data.reduce(min);
//     final maxV = data.reduce(max);
//     final rng = (maxV - minV) == 0 ? 1.0 : (maxV - minV);

//     Offset pFor(int i) {
//       final segW = data.length > 1
//           ? (size.width - pad * 2) / (data.length - 1)
//           : (size.width - pad * 2);
//       final x = pad + i * segW;
//       final y = pad + (1 - ((data[i] - minV) / rng)) * (size.height - pad * 2);
//       return Offset(x, y);
//     }

//     final path = Path()..moveTo(pFor(0).dx, pFor(0).dy);
//     for (int i = 1; i < data.length; i++) {
//       path.lineTo(pFor(i).dx, pFor(i).dy);
//     }

//     final fill = Path.from(path)
//       ..lineTo(pFor(data.length - 1).dx, size.height - pad)
//       ..lineTo(pFor(0).dx, size.height - pad)
//       ..close();

//     final fillPaint = Paint()
//       ..style = PaintingStyle.fill
//       ..shader = LinearGradient(
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//         colors: [
//           const Color(0xFF45B26B).withOpacity(0.35),
//           const Color(0xFF45B26B).withOpacity(0.0),
//         ],
//       ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

//     canvas.drawPath(fill, fillPaint);

//     final linePaint = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2
//       ..color = green;

//     canvas.drawPath(path, linePaint);

//     if (activeIndex != null) {
//       final i = activeIndex!.clamp(0, data.length - 1);
//       final pt = pFor(i);

//       final dashPaint = Paint()
//         ..color = const Color(0xFF22C55E)
//         ..strokeWidth = 1;

//       const dashH = 4.0;
//       const gap = 2.0;
//       double y = 0;
//       while (y < size.height) {
//         canvas.drawLine(
//           Offset(pt.dx, y),
//           Offset(pt.dx, min(y + dashH, size.height)),
//           dashPaint,
//         );
//         y += dashH + gap;
//       }

//       final label = "X:${i + 1}  Y:${data[i]}";
//       final tp = TextPainter(
//         text: TextSpan(
//           text: label,
//           style: const TextStyle(
//             fontSize: 10,
//             fontWeight: FontWeight.w600,
//             color: Colors.white,
//           ),
//         ),
//         textDirection: TextDirection.ltr,
//       )..layout();

//       const boxW = 80.0;
//       const boxH = 26.0;

//       final bx = (pt.dx - boxW / 2).clamp(0.0, size.width - boxW);
//       final by = (pt.dy - 40).clamp(0.0, size.height - boxH);

//       final rrect = RRect.fromRectAndRadius(
//         Rect.fromLTWH(bx, by, boxW, boxH),
//         const Radius.circular(6),
//       );
//       canvas.drawRRect(rrect, Paint()..color = Colors.black.withOpacity(0.8));

//       tp.paint(
//         canvas,
//         Offset(bx + (boxW - tp.width) / 2, by + (boxH - tp.height) / 2),
//       );
//     }
//   }

//   @override
//   bool shouldRepaint(covariant _SparkPainter oldDelegate) =>
//       oldDelegate.data != data || oldDelegate.activeIndex != activeIndex;
// }
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/assets.dart';
import '../../widgets/app_scaffold.dart';

import '../../services/user_service.dart';
import './corporate_actions_model/action_model.dart';

/* ================================
  LOGO URL (single place)
================================ */
const String LOGO_BASE_URL = "https://api.pridecons.com/api/v1/static/logo/";

String buildLogoUrl(String symbol) {
  final s = symbol.trim();
  final safe = Uri.encodeComponent(s.isEmpty ? "NA" : s);
  return "$LOGO_BASE_URL$safe.png"; // ✅ base + symbol + .png
}

/* ================================
  PRIDE LOGO using cached_network_image
  ✅ Handles SSL issues gracefully
  ✅ Better caching
  ✅ No setState() during build errors
================================ */

class PrideLogo extends StatelessWidget {
  final String symbol;
  final double size;

  const PrideLogo({super.key, required this.symbol, this.size = 34});

  String _initials() {
    final s = symbol.trim();
    if (s.isEmpty) return "NA";
    return s.length <= 3 ? s.toUpperCase() : s.substring(0, 3).toUpperCase();
  }

  Widget _placeholder() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F7),
        borderRadius: BorderRadius.circular(size),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: Color(0xFF111827),
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = buildLogoUrl(symbol);

    return SizedBox(
      width: size,
      height: size,
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,

        // ✅ logo ko bada + clean dikhane ke liye
        fit: BoxFit.cover,

        placeholder: (context, url) => _placeholder(),
        errorWidget: (context, url, error) => _placeholder(),

        httpHeaders: {'Accept': 'image/*'},
        cacheKey: url,
        maxWidthDiskCache: (size * MediaQuery.of(context).devicePixelRatio)
            .round(),
        maxHeightDiskCache: (size * MediaQuery.of(context).devicePixelRatio)
            .round(),
      ),
    );
  }
}

/* ================================
  API ITEM MODEL (supports NEW + OLD JSON)
================================ */

class CorporateActionItem {
  // Old schema fields (kept)
  final String symbol;
  final String desc;
  final String
  dt; // old: "2026-01-02 23:33:30" | new: "27/02/2026" or "27 Feb 2026"
  final String? exchsdisstime;

  // Attachment removed (kept in model to avoid breaking other files, but unused in UI)
  final String? attachUrl;
  final String? attachText;

  final String fileSize;
  final String isin;
  final String company;
  final String seqId;
  final bool hasXbrl;

  // NEW helpers
  final String? eventType;
  final DateTime dtObj;

  // UI helpers
  final ImageProvider logo;
  final List<double> series;
  final String date;
  final String time;

  CorporateActionItem({
    required this.symbol,
    required this.desc,
    required this.dt,
    required this.exchsdisstime,
    required this.attachUrl,
    required this.attachText,
    required this.fileSize,
    required this.isin,
    required this.company,
    required this.seqId,
    required this.hasXbrl,
    required this.logo,
    required this.series,
    required this.date,
    required this.time,
    required this.dtObj,
    this.eventType,
  });

  static CorporateActionItem fromJson(
    Map<String, dynamic> j, {
    required ImageProvider logo,
  }) {
    // ----------------------------
    // ✅ NEW API schema (moneycontrol corporate action)
    // ----------------------------
    final isNewSchema =
        j.containsKey('stockName') ||
        j.containsKey('announcementDate') ||
        j.containsKey('eventType') ||
        j.containsKey('scDid') ||
        j.containsKey('symbol');

    if (isNewSchema) {
      // ✅ NAME ONLY FROM API
      final companyName = (j['stockName'] ?? j['company'] ?? j['name'] ?? '')
          .toString();

      // ✅ SYMBOL FROM API
      final symbol = (j['symbol'] ?? j['scDid'] ?? '').toString().trim();

      final eventType = (j['eventType'] ?? '').toString().trim();

      // date source: announcementDate "27/02/2026" or disp_date "27 Feb 2026"
      final dtRaw = (j['announcementDate'] ?? j['disp_date'] ?? j['dt'] ?? '')
          .toString();
      final parsed = _parseAnyDate(dtRaw);
      final dateStr = _formatDate(parsed);
      final timeStr = "—"; // time not available in new API

      // description (priority)
      final remarks = (j['remarks'] ?? '').toString().trim();
      final summary = (j['summary'] ?? '').toString().trim();
      final desc = (remarks.isNotEmpty && remarks != "-")
          ? remarks
          : (summary.isNotEmpty && summary != "-")
          ? summary
          : (eventType.isNotEmpty ? eventType : "—");

      final seed =
          (symbol.isNotEmpty
                  ? symbol
                  : (j['scDid'] ?? j['stockName'] ?? j['url'] ?? ''))
              .toString();
      final series = _makeSeries(seed);

      return CorporateActionItem(
        symbol: symbol,
        desc: desc,
        dt: dtRaw,
        exchsdisstime: null,
        attachUrl: null,
        attachText: null,
        fileSize: (j['file_size'] ?? '—').toString(),
        isin: (j['isin'] ?? '—').toString(),
        company: companyName,
        seqId: (j['scId'] ?? j['seq_id'] ?? '').toString(),
        hasXbrl: j['hasXbrl'] == true,
        logo: logo,
        series: series,
        date: dateStr,
        time: timeStr,
        dtObj: parsed,
        eventType: eventType.isEmpty ? null : eventType,
      );
    }

    // ----------------------------
    // ✅ OLD API schema
    // ----------------------------
    final dtRaw = (j['dt'] ?? '').toString();
    final parsed = _parseDt(dtRaw);

    final dateStr = _formatDate(parsed);
    final timeStr = _formatTime(parsed);

    final symbol = (j['symbol'] ?? '').toString().trim();
    final seed = (j['seq_id'] ?? symbol).toString();
    final series = _makeSeries(seed);

    return CorporateActionItem(
      symbol: symbol,
      desc: (j['desc'] ?? '').toString(),
      dt: dtRaw,
      exchsdisstime: j['exchsdisstime']?.toString(),
      attachUrl: j['attach_url']?.toString(),
      attachText: j['attach_text']?.toString(),
      fileSize: (j['file_size'] ?? '—').toString(),
      isin: (j['isin'] ?? '—').toString(),
      company: (j['company'] ?? '').toString(),
      seqId: (j['seq_id'] ?? '').toString(),
      hasXbrl: j['hasXbrl'] == true,
      logo: logo,
      series: series,
      date: dateStr,
      time: timeStr,
      dtObj: parsed,
      eventType: null,
    );
  }
}

/* ================================
  Date + Series Helpers
================================ */

// old "YYYY-MM-DD HH:mm:ss"
DateTime _parseDt(String s) {
  try {
    final x = s.trim();
    if (x.isEmpty) return DateTime.now();
    final parts = x.split(' ');
    final d = parts[0].split('-').map((e) => int.tryParse(e) ?? 0).toList();
    final t = (parts.length > 1 ? parts[1] : "00:00:00")
        .split(':')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();
    return DateTime(d[0], d[1], d[2], t[0], t[1], t[2]);
  } catch (_) {
    return DateTime.now();
  }
}

// new: "27/02/2026" OR "27 Feb 2026"
DateTime _parseAnyDate(String s) {
  final x = s.trim();
  if (x.isEmpty) return DateTime.now();

  // "27/02/2026"
  if (x.contains('/') && x.split('/').length == 3) {
    final p = x.split('/');
    final dd = int.tryParse(p[0]) ?? 1;
    final mm = int.tryParse(p[1]) ?? 1;
    final yy = int.tryParse(p[2]) ?? DateTime.now().year;
    return DateTime(yy, mm, dd);
  }

  // "27 Feb 2026"
  final parts = x.split(RegExp(r'\s+'));
  if (parts.length >= 3) {
    final dd = int.tryParse(parts[0]) ?? 1;
    final mm = _monthToInt(parts[1]);
    final yy = int.tryParse(parts[2]) ?? DateTime.now().year;
    if (mm >= 1 && mm <= 12) return DateTime(yy, mm, dd);
  }

  // fallback: try ISO
  try {
    return DateTime.parse(x);
  } catch (_) {
    return DateTime.now();
  }
}

int _monthToInt(String m) {
  final x = m.toLowerCase();
  const map = {
    "jan": 1,
    "feb": 2,
    "mar": 3,
    "apr": 4,
    "may": 5,
    "jun": 6,
    "jul": 7,
    "aug": 8,
    "sep": 9,
    "oct": 10,
    "nov": 11,
    "dec": 12,
  };
  final key = x.length >= 3 ? x.substring(0, 3) : x;
  return map[key] ?? 0;
}

String _formatDate(DateTime dt) {
  const months = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ];
  final m = (dt.month >= 1 && dt.month <= 12) ? months[dt.month - 1] : "—";
  final dd = dt.day.toString().padLeft(2, '0');
  return "$dd $m ${dt.year}";
}

String _formatTime(DateTime dt) {
  int h = dt.hour;
  final ampm = h >= 12 ? "PM" : "AM";
  h = h % 12;
  if (h == 0) h = 12;
  final mm = dt.minute.toString().padLeft(2, '0');
  return "$h:$mm $ampm";
}

List<double> _makeSeries(String seed) {
  final hash = seed.codeUnits.fold<int>(0, (a, b) => a + b);
  final r = Random(hash);

  double v = 8 + r.nextDouble() * 3.0;
  final out = <double>[];
  for (int i = 0; i < 10; i++) {
    v += (r.nextDouble() - 0.5) * 1.4;
    v = v.clamp(6.5, 13.5);
    out.add(double.parse(v.toStringAsFixed(2)));
  }
  return out;
}

/* ================================
  SCREEN
================================ */

class CorporateActionsScreen extends StatefulWidget {
  const CorporateActionsScreen({super.key});

  @override
  State<CorporateActionsScreen> createState() => _CorporateActionsScreenState();
}

class _CorporateActionsScreenState extends State<CorporateActionsScreen> {
  final _svc = UserService();

  // ✅ fallback asset logo
  final ImageProvider corporateLogo = const AssetImage(
    AppAssets.corporateActions,
  );

  // ✅ pagination
  final ScrollController _scroll = ScrollController();
  static const int _pageSize = 50; // ✅ 1 page = 50
  int _page = 1;
  bool _loading = true; // first load
  bool _pageLoading = false; // next page load
  bool _hasMore = true;

  String _err = "";
  List<CorporateActionItem> _items = [];

  // ✅ chips filter
  String _eventFilter = "All";
  DateTime? _dateFrom;
  DateTime? _dateTo;

  static const List<String> _eventFilters = [
    "All",
    "AGM-EGM",
    "Announcement",
    "Board Meeting",
  ];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _fetch(reset: true);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;

    final nearBottom = pos.pixels >= (pos.maxScrollExtent - 220);

    if (nearBottom && !_loading && !_pageLoading && _hasMore && _err.isEmpty) {
      _fetch(reset: false);
    }
  }

  void _log(String msg) {
    // ignore: avoid_print
    print("[CorporateActions] $msg");
  }

  List<dynamic> _extractList(Map<String, dynamic> res) {
    // backend patterns supported:
    // {data: [...]} OR {data: {items:[...]}} OR {items:[...]}
    if (res["data"] is List) return List<dynamic>.from(res["data"]);
    if (res["items"] is List) return List<dynamic>.from(res["items"]);

    if (res["data"] is Map) {
      final dataObj = Map<String, dynamic>.from(res["data"]);
      if (dataObj["items"] is List) return List<dynamic>.from(dataObj["items"]);
      if (dataObj["data"] is List) return List<dynamic>.from(dataObj["data"]);
      if (dataObj["results"] is List) {
        return List<dynamic>.from(dataObj["results"]);
      }
    }

    if (res["results"] is List) return List<dynamic>.from(res["results"]);
    return <dynamic>[];
  }

  Future<void> _fetch({required bool reset}) async {
    try {
      if (reset) {
        setState(() {
          _loading = true;
          _pageLoading = false;
          _err = "";
          _page = 1;
          _hasMore = true;
          _items = [];
        });
      } else {
        setState(() {
          _pageLoading = true;
          _err = "";
        });
      }

      final res = await _svc.getLatestCorporateActions(
        page: _page,
        pageSize: _pageSize,
      );

      final rawList = _extractList(res);

      _log("page=$_page size=$_pageSize got=${rawList.length}");

      final list = rawList
          .whereType<Map>()
          .map(
            (m) => CorporateActionItem.fromJson(
              Map<String, dynamic>.from(m),
              logo: corporateLogo,
            ),
          )
          .toList();

      final gotLess = list.length < _pageSize;

      if (!mounted) return;
      setState(() {
        _items = reset ? list : [..._items, ...list];
        _page = _page + 1;
        _hasMore = !gotLess && list.isNotEmpty;
        _loading = false;
        _pageLoading = false;
      });
    } catch (e) {
      _log("ERROR: $e");
      if (!mounted) return;
      setState(() {
        _err = e.toString();
        _loading = false;
        _pageLoading = false;
      });
    }
  }

  // ✅ apply chips + date filter (same)
  List<CorporateActionItem> _applyFilters(List<CorporateActionItem> src) {
    Iterable<CorporateActionItem> out = src;

    if (_eventFilter != "All") {
      final f = _eventFilter.toLowerCase();
      out = out.where((x) => (x.eventType ?? "").toLowerCase() == f);
    }

    if (_dateFrom != null) {
      final from = DateTime(_dateFrom!.year, _dateFrom!.month, _dateFrom!.day);
      out = out.where(
        (x) => x.dtObj.isAfter(from.subtract(const Duration(days: 1))),
      );
    }
    if (_dateTo != null) {
      final to = DateTime(
        _dateTo!.year,
        _dateTo!.month,
        _dateTo!.day,
        23,
        59,
        59,
      );
      out = out.where(
        (x) => x.dtObj.isBefore(to.add(const Duration(seconds: 1))),
      );
    }

    return out.toList();
  }

  Future<void> _openDateFilterSheet() async {
    DateTime? tempFrom = _dateFrom;
    DateTime? tempTo = _dateTo;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        final isDark = AppColors.isDark(ctx);

        Future<void> pickFrom() async {
          final d = await showDatePicker(
            context: ctx,
            initialDate: tempFrom ?? DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2035),
          );
          if (d != null) {
            tempFrom = d;
            (ctx as Element).markNeedsBuild();
          }
        }

        Future<void> pickTo() async {
          final d = await showDatePicker(
            context: ctx,
            initialDate: tempTo ?? (tempFrom ?? DateTime.now()),
            firstDate: DateTime(2020),
            lastDate: DateTime(2035),
          );
          if (d != null) {
            tempTo = d;
            (ctx as Element).markNeedsBuild();
          }
        }

        String fmt(DateTime? d) {
          if (d == null) return "Select";
          return "${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}";
        }

        return Padding(
          padding: EdgeInsets.only(
            left: 14,
            right: 14,
            top: 14,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 14,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: SizedBox(
                  width: 44,
                  height: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF3A3A3A)
                          : const Color(0xFFE5E7EB),
                      borderRadius: const BorderRadius.all(Radius.circular(99)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Filter by Date",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.text(ctx),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _DateTile(
                      label: "From",
                      value: fmt(tempFrom),
                      onTap: pickFrom,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DateTile(
                      label: "To",
                      value: fmt(tempTo),
                      onTap: pickTo,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _dateFrom = null;
                          _dateTo = null;
                        });
                        Navigator.pop(ctx);
                      },
                      child: Text(
                        "Clear",
                        style: TextStyle(color: AppColors.text(ctx)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      onPressed: () {
                        setState(() {
                          _dateFrom = tempFrom;
                          _dateTo = tempTo;
                        });
                        Navigator.pop(ctx);
                      },
                      child: const Text(
                        "Apply",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void openModal(CorporateActionItem item) {
    showActionModel(context, data: item);
  }

  @override
  Widget build(BuildContext context) {
    final visible = _applyFilters(_items);
    final count = visible.length.toString();

    return AppScaffold(
      title: "Corporate Actions",
      menuKey: "corp_actions",
      child: RefreshIndicator(
        onRefresh: () => _fetch(reset: true),
        child: SingleChildScrollView(
          controller: _scroll, // ✅ important
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),

                // _EventFilterBar(
                //   items: _eventFilters,
                //   value: _eventFilter,
                //   onChange: (v) => setState(() => _eventFilter = v),
                // ),
                const SizedBox(height: 10),

                _TitleRow(
                  title: "Announcements",
                  count: count,
                  onFilter: _openDateFilterSheet,
                ),

                const SizedBox(height: 10),

                if (_loading) ...[
                  _SkeletonCard(),
                  const SizedBox(height: 12),
                  _SkeletonCard(),
                  const SizedBox(height: 12),
                  _SkeletonCard(),
                ] else if (_err.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F1),
                      border: Border.all(color: const Color(0xFFFCA5A5)),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _err,
                            style: const TextStyle(
                              color: Color(0xFF991B1B),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        InkWell(
                          onTap: () => _fetch(reset: true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              "Retry",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (visible.isEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F7F9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      "No corporate actions found.",
                      style: TextStyle(
                        color: Color(0xFF0E1116),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ] else ...[
                  ...visible.map(
                    (it) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _AnnouncementCard(
                        item: it,
                        onView: () => openModal(it),
                      ),
                    ),
                  ),

                  // ✅ bottom pagination loader
                  if (_pageLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (!_hasMore && visible.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Center(
                        child: Text(
                          "No more data",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF6B6E75),
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ================================
  FILTER CHIPS
================================ */

class _EventFilterBar extends StatelessWidget {
  final List<String> items;
  final String value;
  final ValueChanged<String> onChange;

  const _EventFilterBar({
    required this.items,
    required this.value,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: items.map((t) {
          final active = value == t;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => onChange(t),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFFFDAF17)
                      : (isDark
                            ? const Color(0xFF23262B)
                            : const Color(0xFFF2F4F7)),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  t,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: active ? Colors.white : AppColors.text(context),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/* ================================
  Title Row
================================ */

class _TitleRow extends StatelessWidget {
  final String title;
  final String count;
  final VoidCallback onFilter;

  const _TitleRow({
    required this.title,
    required this.count,
    required this.onFilter,
  });

  @override
  Widget build(BuildContext context) {
    final brand = AppColors.primary;
    final text = AppColors.text(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: text,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          height: 23,
          decoration: BoxDecoration(
            color: brand,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Text(
            count,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onFilter,
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            width: 32,
            height: 32,
            child: Center(
              child: SvgPicture.asset(
                AppAssets.SvgPicture,
                width: 22,
                height: 22,
                colorFilter: const ColorFilter.mode(
                  Color(0xFFFDAF17),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/* ================================
  Card (logo from API base url + symbol + .png)
================================ */

class _AnnouncementCard extends StatelessWidget {
  final CorporateActionItem item;
  final VoidCallback onView;

  const _AnnouncementCard({required this.item, required this.onView});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        border: Border.all(
          color: isDark ? const Color(0xFF3A3120) : const Color(0xFFFFF0CD),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: Center(
                  child: PrideLogo(
                    symbol: item.symbol,
                    size: 52, // ✅ bigger logo
                  ),
                ),
              ),

              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.company,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text(context),
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF23262B)
                                  : const Color(0xFFF6F7F9),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              item.symbol,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: AppColors.text(context),
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: item.hasXbrl
                                  ? const Color(0xFFE8F7ED)
                                  : const Color(0xFFFFF2CC),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              item.hasXbrl ? "XBRL" : "NON-XBRL",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: item.hasXbrl
                                    ? const Color(0xFF22C55E)
                                    : const Color(0xFF8A5B00),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    item.date,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text(context),
                    ),
                  ),
                  Text(
                    item.time,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.text(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              return Sparkline(data: item.series, width: w, height: 90);
            },
          ),
          const SizedBox(height: 10),
          Text(
            item.desc,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppColors.text(context),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  "ISIN: ${item.isin}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                item.fileSize,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: onView,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.card(context),
                border: Border.all(color: AppColors.primary, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                "View Details",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AppColors.text(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ================================
  Date Tile
================================ */

class _DateTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF23262B) : const Color(0xFFF6F7F9),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.text(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: AppColors.text(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ================================
  Skeleton
================================ */

class _SkeletonCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: AppColors.isDark(context)
            ? const Color(0xFF23262B)
            : const Color(0xFFF6F7F9),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

/* ================================
  Sparkline
================================ */

class Sparkline extends StatefulWidget {
  final List<double> data;
  final double width;
  final double height;

  const Sparkline({
    super.key,
    required this.data,
    required this.width,
    required this.height,
  });

  @override
  State<Sparkline> createState() => _SparklineState();
}

class _SparklineState extends State<Sparkline> {
  int? _idx;

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: GestureDetector(
        onTapDown: (d) => _setFromX(d.localPosition.dx),
        onPanStart: (d) => _setFromX(d.localPosition.dx),
        onPanUpdate: (d) => _setFromX(d.localPosition.dx),
        onPanEnd: (_) => setState(() => _idx = null),
        child: CustomPaint(
          painter: _SparkPainter(data: widget.data, activeIndex: _idx),
        ),
      ),
    );
  }

  void _setFromX(double x) {
    final n = widget.data.length;
    const pad = 6.0;
    final w = widget.width;
    final segW = n > 1 ? (w - pad * 2) / (n - 1) : (w - pad * 2);
    final raw = ((x - pad) / (segW == 0 ? 1 : segW)).round();
    final idx = raw.clamp(0, n - 1);
    setState(() => _idx = idx);
  }
}

class _SparkPainter extends CustomPainter {
  final List<double> data;
  final int? activeIndex;

  _SparkPainter({required this.data, required this.activeIndex});

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 6.0;
    const green = Color(0xFF58BD7D);

    final minV = data.reduce(min);
    final maxV = data.reduce(max);
    final rng = (maxV - minV) == 0 ? 1.0 : (maxV - minV);

    Offset pFor(int i) {
      final segW = data.length > 1
          ? (size.width - pad * 2) / (data.length - 1)
          : (size.width - pad * 2);
      final x = pad + i * segW;
      final y = pad + (1 - ((data[i] - minV) / rng)) * (size.height - pad * 2);
      return Offset(x, y);
    }

    final path = Path()..moveTo(pFor(0).dx, pFor(0).dy);
    for (int i = 1; i < data.length; i++) {
      path.lineTo(pFor(i).dx, pFor(i).dy);
    }

    final fill = Path.from(path)
      ..lineTo(pFor(data.length - 1).dx, size.height - pad)
      ..lineTo(pFor(0).dx, size.height - pad)
      ..close();

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF45B26B).withOpacity(0.35),
          const Color(0xFF45B26B).withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fill, fillPaint);

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = green;

    canvas.drawPath(path, linePaint);

    if (activeIndex != null) {
      final i = activeIndex!.clamp(0, data.length - 1);
      final pt = pFor(i);

      final dashPaint = Paint()
        ..color = const Color(0xFF22C55E)
        ..strokeWidth = 1;

      const dashH = 4.0;
      const gap = 2.0;
      double y = 0;
      while (y < size.height) {
        canvas.drawLine(
          Offset(pt.dx, y),
          Offset(pt.dx, min(y + dashH, size.height)),
          dashPaint,
        );
        y += dashH + gap;
      }

      final label = data[i].toStringAsFixed(2);
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      const boxW = 64.0;
      const boxH = 26.0;

      final bx = (pt.dx - boxW / 2).clamp(0.0, size.width - boxW);
      final by = (pt.dy - 40).clamp(0.0, size.height - boxH);

      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(bx, by, boxW, boxH),
        const Radius.circular(6),
      );
      canvas.drawRRect(rrect, Paint()..color = Colors.black.withOpacity(0.8));

      tp.paint(
        canvas,
        Offset(bx + (boxW - tp.width) / 2, by + (boxH - tp.height) / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SparkPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.activeIndex != activeIndex;
}
