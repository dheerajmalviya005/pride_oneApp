import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/colors.dart';
import '../../../widgets/app_scaffold.dart';
import '../../../services/user_service.dart';
import 'stock_detail_model.dart';
import '../../../app/routes.dart';
import 'package:iconsax/iconsax.dart';

class StockFinancialDetailScreen extends StatefulWidget {
  final String symbol;
  final String name;
  final String imageUrl;

  const StockFinancialDetailScreen({
    super.key,
    required this.symbol,
    required this.name,
    required this.imageUrl,
  });

  @override
  State<StockFinancialDetailScreen> createState() =>
      _StockFinancialDetailScreenState();
}

class _StockFinancialDetailScreenState
    extends State<StockFinancialDetailScreen> {
  final _svc = UserService();

  bool _loading = true;
  String? _err;
  StockDetailModel? _stock;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      setState(() {
        _loading = true;
        _err = null;
      });
      final json = await _svc.getStockDetails(
        symbol: widget.symbol,
        name: widget.name,
      );
      final parsed = StockDetailModel.fromJson(json);
      if (!mounted) return;
      if (parsed.hasError) {
        setState(() {
          _err = parsed.error ?? 'Stock not found';
          _stock = null;
          _loading = false;
        });
        return;
      }
      setState(() {
        _stock = parsed;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _err = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.name.isNotEmpty ? widget.name : 'Stock Detail';

    if (_loading) {
      return AppScaffold(
        title: title,
        menuKey: 'market',
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_err != null) {
      return AppScaffold(
        title: title,
        menuKey: 'market',
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 40,
                  color: AppColors.danger(context),
                ),
                const SizedBox(height: 12),
                Text(
                  _err!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.text(context),
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: _load,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_stock == null || _stock!.data == null) {
      return AppScaffold(
        title: title,
        menuKey: 'market',
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 42,
                  color: AppColors.textMuted(context),
                ),
                const SizedBox(height: 12),
                Text(
                  'Stock details not available',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.text(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Symbol: ${widget.symbol}',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted(context),
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: _load,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final stock = _stock!;
    final data = stock.data!;
    final isPositive = (double.tryParse(data.percentChange) ?? 0) >= 0;
    final priceColor = isPositive
        ? AppColors.lightSuccess
        : AppColors.lightDanger;
    final news = data.recentNews;

    return AppScaffold(
      title: data.companyName.isNotEmpty ? data.companyName : title,
      menuKey: 'market',
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TopSummaryCard(
                stock: stock,
                priceColor: priceColor,
                imageUrl: widget.imageUrl,
              ),
              const SizedBox(height: 14),
              _HistoricalPriceChartCard(
                symbol: widget.symbol,
                name: data.companyName,
                imageUrl: widget.imageUrl,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _MetricMiniCard(
                      title: '52W High',
                      value: data.yearHigh,
                      icon: Icons.trending_up_rounded,
                      iconBgColor: AppColors.isDark(context)
                          ? const Color(0xFF1A2A1A)
                          : const Color(0xFFECFDF5),
                      iconColor: AppColors.lightSuccess,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricMiniCard(
                      title: '52W Low',
                      value: data.yearLow,
                      icon: Icons.trending_down_rounded,
                      iconBgColor: AppColors.isDark(context)
                          ? const Color(0xFF2A1A1A)
                          : const Color(0xFFFFF1F1),
                      iconColor: AppColors.lightDanger,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SectionTitle(
                title: 'Capital Structure',
                subtitle: 'Pie split from latest balance sheet',
              ),
              const SizedBox(height: 10),
              _PieSummaryCard(stock: stock),
              const SizedBox(height: 16),
              _SectionTitle(title: 'About Company', subtitle: data.industry),
              const SizedBox(height: 10),
              _AboutCompanyCard(
                description: data.companyProfile.companyDescription,
              ),
              const SizedBox(height: 16),
              _SectionTitle(title: 'Leadership', subtitle: 'Key officers'),
              const SizedBox(height: 10),
              if (data.companyProfile.officers.isEmpty)
                const _InfoCard(child: Text('No officer data available'))
              else
                ...data.companyProfile.officers.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _OfficerCard(officer: e),
                  ),
                ),
              const SizedBox(height: 16),
              _SectionTitle(
                title: 'Peer Companies',
                subtitle: 'Same sector comparison',
              ),
              const SizedBox(height: 10),
              if (data.companyProfile.peerCompanyList.isEmpty)
                const _InfoCard(child: Text('No peer companies available'))
              else
                SizedBox(
                  height: 240,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(bottom: 4),
                    clipBehavior: Clip.hardEdge,
                    itemCount: data.companyProfile.peerCompanyList.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) => SizedBox(
                      width: 220,
                      child: _PeerCard(
                        item: data.companyProfile.peerCompanyList[i],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              _SectionTitle(
                title: 'Financial Statements',
                subtitle: 'Accordion by fiscal year',
              ),
              const SizedBox(height: 10),
              if (data.financials.isEmpty)
                const _InfoCard(child: Text('No financial data available'))
              else
                _FinancialSection(financials: data.financials),

              const SizedBox(height: 16),
              const SizedBox(height: 16),
              _SectionTitle(
                title: 'Recent News',
                subtitle: 'Latest updates with media',
              ),
              const SizedBox(height: 10),
              if (news.isEmpty)
                const _InfoCard(child: Text('No recent news available'))
              else
                ...news.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _RecentNewsCard(item: e),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoricalCandlePoint {
  final int timestamp;
  final double open;
  final double close;

  const _HistoricalCandlePoint({
    required this.timestamp,
    required this.open,
    required this.close,
  });
}

class _HistoricalPriceChartCard extends StatefulWidget {
  final String symbol;
  final String name;
  final String imageUrl;

  const _HistoricalPriceChartCard({
    required this.symbol,
    required this.name,
    required this.imageUrl,
  });

  @override
  State<_HistoricalPriceChartCard> createState() =>
      _HistoricalPriceChartCardState();
}

class _HistoricalPriceChartCardState extends State<_HistoricalPriceChartCard> {
  final _svc = UserService();

  bool _loading = true;
  String? _error;
  List<_HistoricalCandlePoint> _points = [];
  int? _hoverIndex;

  @override
  void initState() {
    super.initState();
    _loadChart();
  }

  double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  int _parseTimestamp(dynamic value) {
    if (value == null) return DateTime.now().millisecondsSinceEpoch;

    if (value is int) {
      return value.toString().length == 10 ? value * 1000 : value;
    }

    final s = value.toString().trim();
    final asInt = int.tryParse(s);
    if (asInt != null) {
      return s.length == 10 ? asInt * 1000 : asInt;
    }

    final dt = DateTime.tryParse(s);
    if (dt != null) return dt.toLocal().millisecondsSinceEpoch;

    return DateTime.now().millisecondsSinceEpoch;
  }

  Future<void> _loadChart() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final res = await _svc.getHistoricalCandles(
        symbol: widget.symbol.trim().toLowerCase(),
        interval: '1d',
      );
      final raw = (res['data'] ?? []) as List<dynamic>;

      final parsed = raw
          .map((e) {
            final m = Map<String, dynamic>.from(e as Map);
            return _HistoricalCandlePoint(
              timestamp: _parseTimestamp(m['t']),
              open: _toDouble(m['o']),
              close: _toDouble(m['c']),
            );
          })
          .where((e) => e.close > 0)
          .toList();

      parsed.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      if (!mounted) return;
      setState(() {
        _points = parsed;
        _loading = false;
        _hoverIndex = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String _formatDate(int ts) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ts);
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatXAxis(int ts) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ts);
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.year.toString().substring(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final text = AppColors.text(context);
    final muted = AppColors.textMuted(context);
    final border = AppColors.border(context);

    final pts = _points;
    final selected =
        (_hoverIndex != null && _hoverIndex! >= 0 && _hoverIndex! < pts.length)
        ? pts[_hoverIndex!]
        : (pts.isNotEmpty ? pts.last : null);

    final latest = pts.isNotEmpty ? pts.last : null;

    final shownClose = selected?.close ?? 0;
    final shownOpen = selected?.open ?? 0;

    final change = shownClose - shownOpen;
    final changePct = shownOpen == 0 ? 0 : (change / shownOpen) * 100;

    final isPositive = change >= 0;
    final changeColor = isPositive
        ? AppColors.lightSuccess
        : AppColors.lightDanger;

    return _InfoCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Price Chart',
                        style: TextStyle(
                          color: text,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Historical Price Movement',
                        style: TextStyle(
                          color: muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.snaptrade,
                              arguments: {
                                "symbol": widget.symbol,
                                "name": widget.name,
                                "imageUrl": widget.imageUrl,
                              },
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Iconsax.scan,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        Text(
                          shownClose == 0
                              ? '--'
                              : shownClose.toStringAsFixed(2),
                          style: TextStyle(
                            color: text,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: changeColor.withOpacity(.10),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: changeColor.withOpacity(.25)),
                      ),
                      child: Text(
                        '${isPositive ? '+' : ''}${change.toStringAsFixed(2)} (${changePct >= 0 ? '+' : ''}${changePct.toStringAsFixed(2)}%)',
                        style: TextStyle(
                          color: changeColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Divider(height: 1, color: border),

          if (_loading)
            const SizedBox(
              height: 260,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            SizedBox(
              height: 260,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            )
          else if (pts.isEmpty)
            SizedBox(
              height: 260,
              child: Center(
                child: Text(
                  'No chart data available',
                  style: TextStyle(color: muted),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_formatDate(selected!.timestamp)} • Close: ₹${shownClose.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: text,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onPanUpdate: (details) {
                      final box = context.findRenderObject() as RenderBox?;
                      if (box == null) return;

                      final localX = details.localPosition.dx - 16;
                      final width = box.size.width - 32;
                      if (width <= 0) return;

                      final ratio = (localX / width).clamp(0.0, 1.0);
                      final index = (ratio * (pts.length - 1)).round();

                      if (index != _hoverIndex) {
                        setState(() => _hoverIndex = index);
                      }
                    },
                    onPanEnd: (_) => setState(() => _hoverIndex = null),
                    onTapDown: (details) {
                      final box = context.findRenderObject() as RenderBox?;
                      if (box == null) return;

                      final localX = details.localPosition.dx - 16;
                      final width = box.size.width - 32;
                      if (width <= 0) return;

                      final ratio = (localX / width).clamp(0.0, 1.0);
                      final index = (ratio * (pts.length - 1)).round();

                      setState(() => _hoverIndex = index);
                    },
                    child: SizedBox(
                      height: 260,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _HistoricalPriceChartPainter(
                          points: pts,
                          lineColor: const Color(0xFFF59E0B),
                          fillColor: const Color(0xFFF59E0B).withOpacity(0.15),
                          axisColor: isDark
                              ? const Color(0xFF374151)
                              : const Color(0xFFD1D5DB),
                          textColor: muted,
                          hoverIndex: _hoverIndex,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _HistoricalPriceChartPainter extends CustomPainter {
  final List<_HistoricalCandlePoint> points;
  final Color lineColor;
  final Color fillColor;
  final Color axisColor;
  final Color textColor;
  final int? hoverIndex;

  static const double _left = 42;
  static const double _right = 10;
  static const double _top = 8;
  static const double _bottom = 28;

  _HistoricalPriceChartPainter({
    required this.points,
    required this.lineColor,
    required this.fillColor,
    required this.axisColor,
    required this.textColor,
    this.hoverIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final chartW = size.width - _left - _right;
    final chartH = size.height - _top - _bottom;

    final values = points.map((e) => e.close).toList();
    final minPrice = values.reduce(math.min);
    final maxPrice = values.reduce(math.max);
    final pad = ((maxPrice - minPrice) * 0.08).clamp(1.0, double.infinity);

    final lo = minPrice - pad;
    final hi = maxPrice + pad;
    final range = (hi - lo).abs() < 0.0001 ? 1.0 : (hi - lo);

    Offset mapPoint(int i) {
      final dx = points.length == 1
          ? _left + chartW / 2
          : _left + (i / (points.length - 1)) * chartW;
      final dy = _top + ((hi - points[i].close) / range) * chartH;
      return Offset(dx, dy);
    }

    const gridCount = 4;
    for (int i = 0; i <= gridCount; i++) {
      final y = _top + (chartH / gridCount) * i;
      canvas.drawLine(
        Offset(_left, y),
        Offset(size.width - _right, y),
        Paint()
          ..color = axisColor
          ..strokeWidth = 0.8,
      );

      final value = hi - ((hi - lo) / gridCount) * i;
      final tp = TextPainter(
        text: TextSpan(
          text: value.toStringAsFixed(0),
          style: TextStyle(
            color: textColor,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: _left - 6);

      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    final fillPath = Path();
    for (int i = 0; i < points.length; i++) {
      final p = mapPoint(i);
      if (i == 0) {
        fillPath.moveTo(p.dx, _top + chartH);
        fillPath.lineTo(p.dx, p.dy);
      } else {
        fillPath.lineTo(p.dx, p.dy);
      }
    }
    final last = mapPoint(points.length - 1);
    fillPath.lineTo(last.dx, _top + chartH);
    fillPath.close();

    canvas.drawPath(fillPath, Paint()..color = fillColor);

    final linePath = Path();
    for (int i = 0; i < points.length; i++) {
      final p = mapPoint(i);
      if (i == 0) {
        linePath.moveTo(p.dx, p.dy);
      } else {
        linePath.lineTo(p.dx, p.dy);
      }
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final labelIndices = <int>{
      0,
      points.length ~/ 4,
      points.length ~/ 2,
      points.length * 3 ~/ 4,
      points.length - 1,
    }.toList()..sort();

    for (final i in labelIndices) {
      if (i < 0 || i >= points.length) continue;
      final p = mapPoint(i);
      final dt = DateTime.fromMillisecondsSinceEpoch(points[i].timestamp);

      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];

      final label =
          '${months[dt.month - 1]} ${dt.year.toString().substring(2)}';

      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: textColor,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final x = (p.dx - tp.width / 2).clamp(
        _left,
        size.width - _right - tp.width,
      );

      tp.paint(canvas, Offset(x, size.height - _bottom + 8));
    }

    final dotIndex = hoverIndex ?? (points.length - 1);
    if (dotIndex >= 0 && dotIndex < points.length) {
      final p = mapPoint(dotIndex);

      if (hoverIndex != null) {
        canvas.drawLine(
          Offset(p.dx, _top),
          Offset(p.dx, _top + chartH),
          Paint()
            ..color = lineColor.withOpacity(0.35)
            ..strokeWidth = 1,
        );
      }

      canvas.drawCircle(p, 6, Paint()..color = Colors.black.withOpacity(0.14));
      canvas.drawCircle(p, 4, Paint()..color = const Color(0xFF3F3F46));
    }
  }

  @override
  bool shouldRepaint(covariant _HistoricalPriceChartPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.hoverIndex != hoverIndex;
  }
}

// ═══════════════════════════════════════════════════════════════
// FINANCIAL SECTION — Annual/Interim + BAL/CAS/INC tabs inside
// ═══════════════════════════════════════════════════════════════

class _FinancialSection extends StatefulWidget {
  final List<FinancialYearData> financials;
  const _FinancialSection({required this.financials});

  @override
  State<_FinancialSection> createState() => _FinancialSectionState();
}

class _FinancialSectionState extends State<_FinancialSection> {
  String _period = 'Annual';

  List<FinancialYearData> get _filtered => widget.financials.where((f) {
    final t = f.type.toLowerCase();
    if (_period == 'Annual')
      return t.contains('annual') || t.contains('yearly') || t.isEmpty;
    return t.contains('interim') || t.contains('quarter') || t.contains('half');
  }).toList();

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Column(
      children: [
        // Annual / Interim toggle
        _InfoCard(
          padding: const EdgeInsets.all(4),
          child: Row(
            children: ['Annual', 'Interim'].map((tab) {
              final sel = _period == tab;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _period = tab),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      tab,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: sel
                            ? Colors.black
                            : AppColors.textMuted(context),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          _InfoCard(
            child: Text(
              'No $_period data available',
              style: TextStyle(color: AppColors.textMuted(context)),
            ),
          )
        else
          ...filtered.map(
            (fy) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _FinancialAccordion(financial: fy),
            ),
          ),
      ],
    );
  }
}

class _FinancialAccordion extends StatelessWidget {
  final FinancialYearData financial;
  const _FinancialAccordion({required this.financial});

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(0, 0, 0, 12),
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.isDark(context)
                  ? const Color(0xFF2A2000)
                  : AppColors.lightSurfaceWarm,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.bar_chart_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          title: Text(
            financial.fiscalYear.isNotEmpty
                ? financial.fiscalYear
                : 'Financial',
            style: TextStyle(
              color: AppColors.text(context),
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          subtitle: Text(
            '${financial.type} • ${financial.endDate}',
            style: TextStyle(
              color: AppColors.textMuted(context),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          children: [_FinancialStatementTabs(map: financial.stockFinancialMap)],
        ),
      ),
    );
  }
}

// BAL | CAS | INC tabs inside each accordion
class _FinancialStatementTabs extends StatefulWidget {
  final Map<String, List<FinancialItem>> map;
  const _FinancialStatementTabs({required this.map});

  @override
  State<_FinancialStatementTabs> createState() =>
      _FinancialStatementTabsState();
}

class _FinancialStatementTabsState extends State<_FinancialStatementTabs> {
  int _tabIdx = 0;

  static const _order = ['BAL', 'CAS', 'INC'];

  List<String> get _tabs {
    final keys = widget.map.keys.toList();
    final ordered = <String>[];
    for (final p in _order) {
      if (keys.contains(p)) ordered.add(p);
    }
    for (final k in keys) {
      if (!ordered.contains(k)) ordered.add(k);
    }
    return ordered;
  }

  String _label(String k) {
    switch (k) {
      case 'BAL':
        return 'Balance';
      case 'CAS':
        return 'Cash Flow';
      case 'INC':
        return 'Income';
      default:
        return k;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs;
    if (tabs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        child: Text(
          'No data available',
          style: TextStyle(color: AppColors.textMuted(context)),
        ),
      );
    }

    final safeIdx = _tabIdx.clamp(0, tabs.length - 1);
    final currentKey = tabs[safeIdx];
    final items = widget.map[currentKey] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tab pills
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: tabs.asMap().entries.map((e) {
                final sel = safeIdx == e.key;
                return GestureDetector(
                  onTap: () => setState(() => _tabIdx = e.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.primary
                          : (AppColors.isDark(context)
                                ? const Color(0xFF1A1A1A)
                                : const Color(0xFFF5F5F5)),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: sel
                            ? AppColors.primary
                            : AppColors.border(context),
                      ),
                    ),
                    child: Text(
                      _label(e.value),
                      style: TextStyle(
                        color: sel
                            ? Colors.black
                            : AppColors.textMuted(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        // Items list
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: Text(
              'No $currentKey data',
              style: TextStyle(
                color: AppColors.textMuted(context),
                fontSize: 13,
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
            child: _StatementItemList(items: items),
          ),
      ],
    );
  }
}

class _StatementItemList extends StatelessWidget {
  final List<FinancialItem> items;
  const _StatementItemList({required this.items});

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final muted = AppColors.textMuted(context);
    final isDark = AppColors.isDark(context);

    return Column(
      children: items.asMap().entries.map((entry) {
        final item = entry.value;
        final even = entry.key.isEven;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: even
                ? (isDark
                      ? Colors.white.withOpacity(.03)
                      : Colors.black.withOpacity(.02))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Text(
                  item.displayName.isNotEmpty ? item.displayName : item.key,
                  style: TextStyle(
                    color: muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                item.value,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: text,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ABOUT COMPANY
// ═══════════════════════════════════════════════════════════════

class _AboutCompanyCard extends StatefulWidget {
  final String description;
  const _AboutCompanyCard({required this.description});

  @override
  State<_AboutCompanyCard> createState() => _AboutCompanyCardState();
}

class _AboutCompanyCardState extends State<_AboutCompanyCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    return _InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedCrossFade(
            firstChild: Text(
              widget.description,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: text,
                fontSize: 14,
                height: 1.55,
                fontWeight: FontWeight.w500,
              ),
            ),
            secondChild: Text(
              widget.description,
              style: TextStyle(
                color: text,
                fontSize: 14,
                height: 1.55,
                fontWeight: FontWeight.w500,
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _expanded ? 'Show less' : 'Show more',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.primary,
                  size: 18,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// TOP SUMMARY CARD
// ═══════════════════════════════════════════════════════════════

class _TopSummaryCard extends StatelessWidget {
  final StockDetailModel stock;
  final Color priceColor;
  final String imageUrl;

  const _TopSummaryCard({
    required this.stock,
    required this.priceColor,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final data = stock.data!;
    final isDark = AppColors.isDark(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: isDark
            ? const LinearGradient(
                colors: [AppColors.darkCard, AppColors.darkSurface],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : const LinearGradient(
                colors: [AppColors.lightSurfaceWarm, AppColors.lightSurface],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        border: Border.all(color: AppColors.border(context).withOpacity(.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.22 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _StockLogo(imageUrl: imageUrl, fallback: stock.symbol),
              const SizedBox(width: 12),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _TopPill(label: stock.symbol),
                    if (data.companyProfile.exchangeCodeNse.isNotEmpty)
                      _TopPill(label: data.companyProfile.exchangeCodeNse),
                    if (data.industry.isNotEmpty)
                      _TopPill(label: data.industry),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            data.companyName,
            style: TextStyle(
              color: AppColors.text(context),
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'BSE ${data.currentPrice.bse}   •   NSE ${data.currentPrice.nse}',
            style: TextStyle(
              color: AppColors.textMuted(context),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _TopMetric(
                  title: 'Change',
                  value: '${data.percentChange}%',
                  valueColor: priceColor,
                ),
              ),
              Expanded(
                child: _TopMetric(
                  title: 'ISIN',
                  value: data.companyProfile.isInId,
                  valueColor: AppColors.text(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _TopMetric(
                  title: 'BSE Code',
                  value: data.companyProfile.exchangeCodeBse,
                  valueColor: AppColors.text(context),
                ),
              ),
              Expanded(
                child: _TopMetric(
                  title: 'Fetched',
                  value: stock.fetchDate,
                  valueColor: AppColors.text(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StockLogo extends StatelessWidget {
  final String imageUrl;
  final String fallback;
  const _StockLogo({required this.imageUrl, required this.fallback});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 52,
        height: 52,
        color: Colors.white,
        child: imageUrl.isEmpty
            ? _fb()
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _fb(),
              ),
      ),
    );
  }

  Widget _fb() {
    final txt = fallback.trim().isNotEmpty ? fallback.trim() : '?';
    return Center(
      child: Text(
        txt.length >= 2 ? txt.substring(0, 2).toUpperCase() : txt.toUpperCase(),
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: Color(0xFF1D1D1D),
          fontSize: 16,
        ),
      ),
    );
  }
}

class _TopPill extends StatelessWidget {
  final String label;
  const _TopPill({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: AppColors.primary.withOpacity(.15),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: AppColors.primary.withOpacity(.35)),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: AppColors.primary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _TopMetric extends StatelessWidget {
  final String title;
  final String value;
  final Color valueColor;
  const _TopMetric({
    required this.title,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          color: Colors.white.withOpacity(.65),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        value,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: valueColor,
          fontSize: 15,
          fontWeight: FontWeight.w900,
        ),
      ),
    ],
  );
}

// ═══════════════════════════════════════════════════════════════
// SHARED
// ═══════════════════════════════════════════════════════════════

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min, // ✅ IMPORTANT FIX
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          // ❌ Expanded हटाया
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: AppColors.text(context),
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (subtitle.isNotEmpty)
              Text(
                subtitle,
                style: TextStyle(
                  color: AppColors.textMuted(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const _InfoCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border(context)),
    ),
    child: child,
  );
}

class _MetricMiniCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color iconBgColor, iconColor;
  const _MetricMiniCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) => _InfoCard(
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: iconBgColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.textMuted(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  color: AppColors.text(context),
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════════════
// PIE CHART
// ═══════════════════════════════════════════════════════════════

class _PieSummaryCard extends StatefulWidget {
  final StockDetailModel stock;
  const _PieSummaryCard({required this.stock});

  @override
  State<_PieSummaryCard> createState() => _PieSummaryCardState();
}

class _PieSummaryCardState extends State<_PieSummaryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  int? _tappedIdx;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final latest = widget.stock.data!.financials.isNotEmpty
        ? widget.stock.data!.financials.first
        : null;
    final bal = latest?.stockFinancialMap['BAL'] ?? [];
    double pick(String k) {
      final i = bal.indexWhere((e) => e.key == k);
      return i == -1 ? 0 : (double.tryParse(bal[i].value) ?? 0);
    }

    final isDark = AppColors.isDark(context);
    final segs = [
      _PieSegment('Debt', pick('TotalDebt'), AppColors.lightDanger),
      _PieSegment('Equity', pick('TotalEquity'), AppColors.lightSuccess),
      _PieSegment('Cash', pick('Cash'), AppColors.primary),
      _PieSegment(
        'Inventory',
        pick('TotalInventory'),
        isDark ? const Color(0xFFD97706) : const Color(0xFFF59E0B),
      ),
    ].where((e) => e.value > 0).toList();

    if (segs.isEmpty) {
      return _InfoCard(
        child: SizedBox(
          height: 120,
          child: Center(
            child: Text(
              'No balance data available',
              style: TextStyle(color: AppColors.textMuted(context)),
            ),
          ),
        ),
      );
    }

    final total = segs.fold<double>(0, (s, e) => s + e.value);
    final tapped = _tappedIdx != null ? segs[_tappedIdx!] : null;

    return _InfoCard(
      child: Column(
        children: [
          SizedBox(
            height: 220,
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: AnimatedBuilder(
                    animation: _anim,
                    builder: (_, __) => GestureDetector(
                      onTapDown: (d) => _onTap(d.localPosition, segs, context),
                      child: CustomPaint(
                        painter: _PieChartPainter(
                          segments: segs,
                          progress: _anim.value,
                          tappedIndex: _tappedIdx,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: segs.asMap().entries.map((e) {
                      final sel = _tappedIdx == e.key;
                      final pct = total > 0
                          ? ((e.value.value / total) * 100).toStringAsFixed(1)
                          : '0';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _tappedIdx = sel ? null : e.key),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: sel
                                  ? e.value.color.withOpacity(.12)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: sel
                                    ? e.value.color.withOpacity(.4)
                                    : Colors.transparent,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: e.value.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    e.value.label,
                                    style: TextStyle(
                                      color: AppColors.textMuted(context),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  '$pct%',
                                  style: TextStyle(
                                    color: AppColors.text(context),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          if (tapped != null) ...[
            Divider(color: AppColors.border(context)),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: tapped.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  tapped.label,
                  style: TextStyle(
                    color: AppColors.text(context),
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  tapped.value.toStringAsFixed(0),
                  style: TextStyle(
                    color: tapped.color,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _onTap(Offset pos, List<_PieSegment> segs, BuildContext ctx) {
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null) return;
    final pieW = box.size.width * 5 / 9;
    final center = Offset(pieW / 2, 110);
    double norm =
        math.atan2(pos.dy - center.dy, pos.dx - center.dx) + math.pi / 2;
    if (norm < 0) norm += math.pi * 2;
    final total = segs.fold<double>(0, (s, e) => s + e.value);
    double acc = 0;
    for (int i = 0; i < segs.length; i++) {
      acc += (segs[i].value / total) * math.pi * 2;
      if (norm <= acc) {
        setState(() => _tappedIdx = _tappedIdx == i ? null : i);
        return;
      }
    }
  }
}

class _PieSegment {
  final String label;
  final double value;
  final Color color;
  _PieSegment(this.label, this.value, this.color);
}

class _PieChartPainter extends CustomPainter {
  final List<_PieSegment> segments;
  final double progress;
  final int? tappedIndex;

  _PieChartPainter({
    required this.segments,
    required this.progress,
    this.tappedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = segments.fold<double>(0, (s, e) => s + e.value);
    if (total <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) * 0.42;
    const sw = 28.0;
    final radius = maxR - sw / 2;
    canvas.drawCircle(
      center,
      maxR,
      Paint()
        ..color = Colors.grey.withOpacity(.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw,
    );
    double start = -math.pi / 2;
    const gap = 0.04;
    for (int i = 0; i < segments.length; i++) {
      final seg = segments[i];
      final frac = seg.value / total;
      final sweep = (frac * math.pi * 2 - gap) * progress;
      if (sweep <= 0) {
        start += frac * math.pi * 2 * progress;
        continue;
      }
      final sel = tappedIndex == i;
      final r = sel ? radius + 6 : radius;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        start,
        sweep,
        false,
        Paint()
          ..color = sel ? seg.color : seg.color.withOpacity(.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = sel ? sw + 6 : sw
          ..strokeCap = StrokeCap.round,
      );
      start += frac * math.pi * 2 * progress + (progress > 0 ? gap : 0);
    }
    if (tappedIndex != null && tappedIndex! < segments.length) {
      final seg = segments[tappedIndex!];
      final pct = (seg.value / total * 100).toStringAsFixed(1);
      final tp = TextPainter(
        text: TextSpan(
          text: '$pct%',
          style: TextStyle(
            color: seg.color,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter old) =>
      old.progress != progress || old.tappedIndex != tappedIndex;
}

// ═══════════════════════════════════════════════════════════════
// OFFICER / PEER / NEWS
// ═══════════════════════════════════════════════════════════════

class _OfficerCard extends StatelessWidget {
  final Officer officer;
  const _OfficerCard({required this.officer});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return _InfoCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: isDark
                ? const Color(0xFF2A2000)
                : const Color(0xFFFFF0CD),
            child: Text(
              officer.fullName.isNotEmpty
                  ? officer.fullName.trim()[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  officer.fullName,
                  style: TextStyle(
                    color: AppColors.text(context),
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  officer.title,
                  style: TextStyle(
                    color: AppColors.textMuted(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if ((officer.age ?? '').isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF2A2000)
                    : AppColors.lightSurfaceWarm,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.primary.withOpacity(.3)),
              ),
              child: Text(
                'Age ${officer.age}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PeerCard extends StatelessWidget {
  final PeerCompany item;

  const _PeerCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final isPositive = item.percentChange >= 0;
    final changeColor = isPositive
        ? AppColors.lightSuccess
        : AppColors.lightDanger;

    return _InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 48,
                  height: 48,
                  color: AppColors.isDark(context)
                      ? const Color(0xFF1F2937)
                      : const Color(0xFFF3F4F6),
                  child: item.imageUrl.isNotEmpty
                      ? Image.network(
                          item.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Center(
                            child: Text(
                              item.companyName.isNotEmpty
                                  ? item.companyName[0].toUpperCase()
                                  : '?',
                              style: TextStyle(
                                color: AppColors.text(context),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(
                            item.companyName.isNotEmpty
                                ? item.companyName[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              color: AppColors.text(context),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.companyName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.text(context),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.overallRating,
                      style: TextStyle(
                        color: AppColors.textMuted(context),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '₹${item.price.toStringAsFixed(2)}',
            style: TextStyle(
              color: AppColors.text(context),
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: changeColor.withOpacity(.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${isPositive ? '+' : ''}${item.percentChange.toStringAsFixed(2)}%',
              style: TextStyle(
                color: changeColor,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Spacer(),
          _peerRow(context, 'Rating', item.overallRating),
          const SizedBox(height: 6),
          _peerRow(
            context,
            'P/E',
            item.priceToEarningsValueRatio.toStringAsFixed(2),
          ),
          const SizedBox(height: 6),
          _peerRow(context, 'MCap', item.marketCap.toStringAsFixed(0)),
        ],
      ),
    );
  }

  Widget _peerRow(BuildContext context, String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.textMuted(context),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          value.isNotEmpty ? value : '--',
          style: TextStyle(
            color: AppColors.text(context),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _RecentNewsCard extends StatefulWidget {
  final RecentNewsItem item;

  const _RecentNewsCard({required this.item});

  @override
  State<_RecentNewsCard> createState() => _RecentNewsCardState();
}

class _RecentNewsCardState extends State<_RecentNewsCard> {
  bool _expanded = true; // by default see more open

  String _formatDate(String raw) {
    if (raw.trim().isEmpty) return '--';
    try {
      final dt = DateTime.parse(raw).toLocal();
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];

      final h = dt.hour == 0
          ? 12
          : dt.hour > 12
          ? dt.hour - 12
          : dt.hour;
      final amPm = dt.hour >= 12 ? 'PM' : 'AM';

      return '${dt.day.toString().padLeft(2, '0')} '
          '${months[dt.month - 1]} ${dt.year} • '
          '$h:${dt.minute.toString().padLeft(2, '0')} $amPm';
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    final thumbUrl = item.thumbnailImage.isNotEmpty
        ? item.thumbnailImage
        : item.listimage.isNotEmpty
        ? item.listimage
        : item.bigImage;

    final hasImage = thumbUrl.isNotEmpty;
    final hasVideo =
        item.videoBody != null && item.videoBody!.trim().isNotEmpty;

    return _InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasImage || hasVideo)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (hasImage)
                    Image.network(
                      thumbUrl,
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: double.infinity,
                        height: 180,
                        color: AppColors.isDark(context)
                            ? const Color(0xFF1F2937)
                            : const Color(0xFFF3F4F6),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: AppColors.textMuted(context),
                          size: 30,
                        ),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      height: 180,
                      color: AppColors.isDark(context)
                          ? const Color(0xFF1F2937)
                          : const Color(0xFFF3F4F6),
                    ),
                  if (hasVideo)
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                ],
              ),
            ),

          if (hasImage || hasVideo) const SizedBox(height: 12),

          Text(
            item.headline,
            style: TextStyle(
              color: AppColors.text(context),
              fontSize: 15,
              fontWeight: FontWeight.w900,
              height: 1.35,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: Text(
                  _formatDate(
                    item.lastPublishedDate.isNotEmpty
                        ? item.lastPublishedDate
                        : item.date,
                  ),
                  style: TextStyle(
                    color: AppColors.textMuted(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (item.timeToRead > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${item.timeToRead} min read',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 10),

          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: Text(
              item.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textMuted(context),
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
            secondChild: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.summary,
                  style: TextStyle(
                    color: AppColors.textMuted(context),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
                if (hasVideo) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.isDark(context)
                          ? const Color(0xFF111827)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.videocam_rounded,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Video content available',
                            style: TextStyle(
                              color: AppColors.text(context),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 10),

          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _expanded ? 'See less' : 'See more',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
