import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

Future<void> showActionModel(
  BuildContext context, {
  required dynamic data, // CorporateActionItem OR Map
}) async {
  final merged = _ModelData.fromAny(data);

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.35),
    builder: (_) => _ActionModelSheet(data: merged),
  );
}

/* =======================================================================
 * LOGO URL HELPER
 * ======================================================================= */

const String LOGO_BASE_URL = "https://api.pridecons.com/api/v1/static/logo/";

String buildLogoUrl(String symbol) {
  final s = symbol.trim();
  final safe = Uri.encodeComponent(s.isEmpty ? "NA" : s);
  return "$LOGO_BASE_URL$safe.png";
}

/* =======================================================================
 * PRIDE LOGO WIDGET (Same as in corporate_actions_screen.dart)
 * ======================================================================= */

class PrideLogo extends StatelessWidget {
  final String symbol;
  final double size;

  const PrideLogo({super.key, required this.symbol, this.size = 28});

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
        fit: BoxFit.contain,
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

/* =======================================================================
 * DATA MAPPER (NO TESLA FALLBACK)
 * ======================================================================= */

class _ModelData {
  final String symbol;
  final String company;
  final String desc;

  final String date;
  final String time;

  final String isin;
  final String fileSize;

  final bool hasXbrl;
  final String? attachUrl;
  final String? attachText;

  final List<double> series;

  const _ModelData({
    required this.symbol,
    required this.company,
    required this.desc,
    required this.date,
    required this.time,
    required this.isin,
    required this.fileSize,
    required this.hasXbrl,
    required this.attachUrl,
    required this.attachText,
    required this.series,
  });

  static _ModelData fromAny(dynamic d) {
    // Read fields from both: CorporateActionItem or raw JSON map
    String symbol = _readStr(d, ["symbol"]) ?? "—";
    String company = _readStr(d, ["company"]) ?? "—";
    String desc = _readStr(d, ["desc"]) ?? "—";

    String isin = _readStr(d, ["isin"]) ?? "—";
    String fileSize = _readStr(d, ["fileSize", "file_size"]) ?? "—";

    bool hasXbrl = _readBool(d, ["hasXbrl"]) ?? false;

    String? attachUrl = _readStr(d, ["attachUrl", "attach_url"]);
    String? attachText = _readStr(d, ["attachText", "attach_text"]);

    // date/time: either already formatted (CorporateActionItem) or dt string
    String? date = _readStr(d, ["date"]);
    String? time = _readStr(d, ["time"]);

    if ((date == null || date.trim().isEmpty) ||
        (time == null || time.trim().isEmpty)) {
      final dtRaw = _readStr(d, ["dt"]) ?? "";
      final parsed = _parseDt(dtRaw);
      date = _formatDate(parsed);
      time = _formatTime(parsed);
    }

    // series: convert robustly
    final series = _readSeries(d);

    // If series empty, generate deterministic (so chart always shows)
    final finalSeries = series.isNotEmpty ? series : _makeSeries(symbol);

    return _ModelData(
      symbol: symbol,
      company: company,
      desc: desc,
      date: date,
      time: time,
      isin: isin,
      fileSize: fileSize,
      hasXbrl: hasXbrl,
      attachUrl: (attachUrl != null && attachUrl.trim().isNotEmpty)
          ? attachUrl.trim()
          : null,
      attachText: (attachText != null && attachText.trim().isNotEmpty)
          ? attachText.trim()
          : null,
      series: finalSeries,
    );
  }
}

String? _readStr(dynamic d, List<String> keys) {
  try {
    if (d is Map) {
      for (final k in keys) {
        if (d[k] != null) return d[k].toString();
      }
    } else {
      for (final k in keys) {
        final v = (d as dynamic).__getattr__?.call(k); // not used
        if (v != null) return v.toString();
      }
      // direct property access
      for (final k in keys) {
        try {
          final v = (d as dynamic).toJson != null ? null : null;
        } catch (_) {}
      }
      for (final k in keys) {
        try {
          final v = (d as dynamic).toString(); // noop
        } catch (_) {}
      }
      // hard property tries
      for (final k in keys) {
        try {
          final v = (d as dynamic).$k; // ignore: undefined_identifier
          if (v != null) return v.toString();
        } catch (_) {}
      }
    }
  } catch (_) {}
  // manual: try known props
  try {
    for (final k in keys) {
      final v = _prop(d, k);
      if (v != null) return v.toString();
    }
  } catch (_) {}
  return null;
}

bool? _readBool(dynamic d, List<String> keys) {
  try {
    for (final k in keys) {
      final v = _prop(d, k);
      if (v is bool) return v;
      if (v is String) {
        final s = v.toLowerCase().trim();
        if (s == "true") return true;
        if (s == "false") return false;
      }
    }
  } catch (_) {}
  return null;
}

// reflect-like property accessor (safe)
dynamic _prop(dynamic d, String key) {
  try {
    if (d is Map) return d[key];
    switch (key) {
      case "symbol":
        return (d as dynamic).symbol;
      case "company":
        return (d as dynamic).company;
      case "desc":
        return (d as dynamic).desc;
      case "dt":
        return (d as dynamic).dt;
      case "date":
        return (d as dynamic).date;
      case "time":
        return (d as dynamic).time;
      case "isin":
        return (d as dynamic).isin;
      case "fileSize":
        return (d as dynamic).fileSize;
      case "file_size":
        return (d as dynamic).file_size;
      case "hasXbrl":
        return (d as dynamic).hasXbrl;
      case "attachUrl":
        return (d as dynamic).attachUrl;
      case "attach_url":
        return (d as dynamic).attach_url;
      case "attachText":
        return (d as dynamic).attachText;
      case "attach_text":
        return (d as dynamic).attach_text;
      case "series":
        return (d as dynamic).series;
      default:
        return null;
    }
  } catch (_) {
    return null;
  }
}

List<double> _readSeries(dynamic d) {
  try {
    final v = _prop(d, "series");
    if (v is List) {
      return v
          .map((e) {
            if (e is num) return e.toDouble();
            return double.tryParse(e.toString()) ?? 0.0;
          })
          .where((x) => x != 0.0)
          .toList();
    }
  } catch (_) {}
  return [];
}

/* =======================================================================
 * DATE + SERIES HELPERS
 * ======================================================================= */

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
  for (int i = 0; i < 12; i++) {
    v += (r.nextDouble() - 0.5) * 1.3;
    v = v.clamp(6.5, 13.5);
    out.add(double.parse(v.toStringAsFixed(2)));
  }
  return out;
}

/* =======================================================================
 * UI (BETTER DESIGN)
 * ======================================================================= */

class _ActionModelSheet extends StatelessWidget {
  final _ModelData data;
  const _ActionModelSheet({required this.data});

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    final hasAttach = data.attachUrl != null && data.attachUrl!.isNotEmpty;

    return Container(
      constraints: BoxConstraints(maxHeight: screenH * 0.92),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Stack(
        children: [
          // handle
          Positioned(
            top: 10,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 52,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 26, 16, 16),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(data: data),
                  const SizedBox(height: 12),

                  _InfoPillRow(
                    leftText: data.desc,
                    rightBadge: data.hasXbrl ? "XBRL" : "NON-XBRL",
                    rightBadgeGreen: data.hasXbrl,
                  ),

                  const SizedBox(height: 12),

                  // Chart Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBFCFE),
                      border: Border.all(color: const Color(0xFFEAECEF)),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Trend",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0E1116),
                          ),
                        ),
                        const SizedBox(height: 10),
                        LayoutBuilder(
                          builder: (context, c) {
                            return _MiniSparkline(
                              data: data.series,
                              width: c.maxWidth,
                              height: 120,
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Details grid
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F7F9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _KV(left: "ISIN", right: data.isin, boldRight: true),
                        const Divider(height: 16, color: Color(0xFFE5E7EB)),
                        _KV(left: "FILE SIZE", right: data.fileSize),
                        const Divider(height: 16, color: Color(0xFFE5E7EB)),
                        _KV(
                          left: "ATTACHMENT",
                          right: hasAttach ? "Available" : "Not available",
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  if (hasAttach)
                    InkWell(
                      onTap: () {
                        // url_launcher laga ho to yaha open kar do
                        // launchUrlString(data.attachUrl!)
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E1116),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.attach_file,
                              size: 18,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                data.attachText ?? "Open Attachment",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              size: 22,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final _ModelData data;
  const _Header({required this.data});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFFDE6E6),
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: Center(child: PrideLogo(symbol: data.symbol, size: 28)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.symbol,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0E1116),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                data.company,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280),
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              data.date,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0E1116),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              data.time,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoPillRow extends StatelessWidget {
  final String leftText;
  final String rightBadge;
  final bool rightBadgeGreen;

  const _InfoPillRow({
    required this.leftText,
    required this.rightBadge,
    required this.rightBadgeGreen,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F7F9),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Color(0xFF0E1116),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    leftText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0E1116),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: rightBadgeGreen
                ? const Color(0xFFE8F7ED)
                : const Color(0xFFFFF2CC),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            rightBadge,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: rightBadgeGreen
                  ? const Color(0xFF22C55E)
                  : const Color(0xFF8A5B00),
            ),
          ),
        ),
      ],
    );
  }
}

class _KV extends StatelessWidget {
  final String left;
  final String right;
  final bool boldRight;

  const _KV({required this.left, required this.right, this.boldRight = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            left,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF8B9099),
              letterSpacing: 0.4,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Flexible(
          child: Text(
            right,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12,
              fontWeight: boldRight ? FontWeight.w900 : FontWeight.w700,
              color: const Color(0xFF0E1116),
            ),
          ),
        ),
      ],
    );
  }
}

/* =======================================================================
 * MINI SPARKLINE (RESPONSIVE + SAFE)
 * ======================================================================= */

class _MiniSparkline extends StatelessWidget {
  final List<double> data;
  final double width;
  final double height;

  const _MiniSparkline({
    required this.data,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Container(
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFFF6F7F9),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: const Text(
          "No trend data",
          style: TextStyle(
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _MiniSparkPainter(data)),
    );
  }
}

class _MiniSparkPainter extends CustomPainter {
  final List<double> data;
  _MiniSparkPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    const pad = 8.0;
    const green = Color(0xFF22C55E);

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

    // gradient fill
    final fill = Path.from(path)
      ..lineTo(pFor(data.length - 1).dx, size.height - pad)
      ..lineTo(pFor(0).dx, size.height - pad)
      ..close();

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [green.withOpacity(0.22), green.withOpacity(0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fill, fillPaint);

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = green;

    canvas.drawPath(path, linePaint);

    // last dot
    final last = pFor(data.length - 1);
    canvas.drawCircle(last, 3.4, Paint()..color = green);
    canvas.drawCircle(last, 6.8, Paint()..color = green.withOpacity(0.14));
  }

  @override
  bool shouldRepaint(covariant _MiniSparkPainter oldDelegate) => false;
}
