import 'dart:math';
import 'dart:typed_data';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../core/constants/colors.dart';
import '../../../../core/toast/toast_provider.dart';
import '../../../../widgets/indicator_engine.dart' as ind;
import '../../../../widgets/indicator_overlay_painter.dart';
import '../../../../services/user_service.dart';

enum ChartKind {
  candles,
  hollowCandles,
  bars,
  highLow,
  columns,
  line,
  area,
  baseline,
}

class Candle {
  final int timestamp;
  final double open, high, low, close;
  final double volume;

  Candle({
    required this.timestamp,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });
}

class SnapTradeWidget extends StatefulWidget {
  final String timeframe;
  final String preset;
  final String symbol;
  final String name;
  final String imageUrl;

  final VoidCallback? onTimeframePress;
  final VoidCallback? onCandlesPress;
  final VoidCallback? onFxPress;
  final VoidCallback? onGridPress;
  final VoidCallback? onUndo;
  final VoidCallback? onRedo;
  final VoidCallback? onPresetPress;

  const SnapTradeWidget({
    super.key,
    this.timeframe = "1d",
    this.preset = "Default",
    required this.symbol,
    required this.name,
    required this.imageUrl,
    this.onTimeframePress,
    this.onCandlesPress,
    this.onFxPress,
    this.onGridPress,
    this.onUndo,
    this.onRedo,
    this.onPresetPress,
  });

  @override
  State<SnapTradeWidget> createState() => _SnapTradeWidgetState();
}

class _SnapTradeWidgetState extends State<SnapTradeWidget> {
  static const double desiredCandlePx = 14;
  static const double candleBodyPx = 12;
  static const double wickStroke = 1.2;
  static const double bodyRadius = 2;

  final _svc = UserService();
  final _nf = intl.NumberFormat('#,##0.00', 'en_US');
  final ScreenshotController _shot = ScreenshotController();

  bool _loading = true;
  String? _error;
  List<Candle> fullData = [];

  int viewSize = 20;
  int viewStart = 0;
  double chartWidth = 0;
  double _axisStartSize = 0;

  ChartKind _chartKind = ChartKind.candles;

  ind.IndicatorPack? _indPack;
  bool _indReady = false;

  final Set<String> _enabledOverlays = {};
  static const List<String> _intervalOptions = [
    '1m',
    '5m',
    '15m',
    '30m',
    '1h',
    '1d',
    '1w',
    '1mo',
  ];

  late String _selectedInterval;

  bool _crosshairOn = false;
  int _crossIdx = 0;
  Offset _crossLocal = Offset.zero;

  @override
  void initState() {
    super.initState();
    _selectedInterval = widget.timeframe.trim().isEmpty
        ? '1d'
        : widget.timeframe.trim();
    _loadCandles();
  }

double _toSafeDouble(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString().trim()) ?? 0;
}

Candle _sanitizeCandle(Map<String, dynamic> m) {
  final open = _toSafeDouble(m['o']);
  final close = _toSafeDouble(m['c']);
  double high = _toSafeDouble(m['h']);
  double low = _toSafeDouble(m['l']);
  final volume = _toSafeDouble(m['v']);

  final maxOc = max(open, close);
  final minOc = min(open, close);

  // Basic invalid fixes
  if (high <= 0) high = maxOc;
  if (low <= 0) low = minOc;

  // High/low must include open/close
  if (high < maxOc) high = maxOc;
  if (low > minOc) low = minOc;

  // Extreme bad API values ko ignore karo
  final ref = max(maxOc.abs(), 1.0);

  // Example: open/close ~ 1000 but high 999999 aa gaya
  if (high > ref * 20) {
    high = maxOc;
  }

  // Example: low negative ya absurdly tiny
  if (low < 0 || low < ref / 20) {
    low = minOc;
  }

  // Safety
  if (low > high) {
    final tHigh = max(maxOc, minOc);
    final tLow = min(maxOc, minOc);
    high = tHigh;
    low = tLow;
  }

  return Candle(
    timestamp: _parseTimestamp(m['t']),
    open: open,
    high: high,
    low: low,
    close: close,
    volume: volume,
  );
}





  List<ind.Candle> _mapToIndCandles(List<Candle> vd) {
    return vd
        .map(
          (c) => ind.Candle(
            timestamp: c.timestamp,
            open: c.open,
            high: c.high,
            low: c.low,
            close: c.close,
            volume: c.volume,
          ),
        )
        .toList();
  }

  void _recomputeIndicators(List<Candle> vd) {
    if (vd.isEmpty) {
      _indReady = false;
      _indPack = null;
      return;
    }

    final mapped = _mapToIndCandles(vd);
    _indPack = ind.IndicatorEngine.computeAll(
      mapped,
      emaFast: 12,
      emaSlow: 26,
      rsiLen: 14,
      bbLen: 20,
    );
    _indReady = true;
  }

  Future<void> _loadCandles() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final symbol = widget.symbol.trim().toLowerCase();
      final interval = _selectedInterval.trim().isEmpty
          ? '1d'
          : _selectedInterval.trim();
      final res = await _svc.getHistoricalCandles(
        symbol: symbol,
        interval: interval,
      );

      final rawList = (res['data'] ?? []) as List<dynamic>;

final parsed = rawList.map((e) {
  final m = Map<String, dynamic>.from(e as Map);
  return _sanitizeCandle(m);
}).toList();

      parsed.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      setState(() {
        fullData = parsed;
        _loading = false;
        _crosshairOn = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        if (chartWidth > 0 && fullData.isNotEmpty) {
          _setInitialByWidth(chartWidth);
        } else {
          setState(() {
            viewSize = fullData.length < 20 ? fullData.length : 20;
            viewStart = fullData.length > viewSize
                ? fullData.length - viewSize
                : 0;
          });
        }
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
        fullData = [];
      });
    }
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

    final dateOnly = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s);
    if (dateOnly != null) {
      final y = int.parse(dateOnly.group(1)!);
      final m = int.parse(dateOnly.group(2)!);
      final d = int.parse(dateOnly.group(3)!);

      // Daily candle ko IST market close ke around anchor karo
      return DateTime(y, m, d, 15, 30).millisecondsSinceEpoch;
    }

    final dt = DateTime.tryParse(s);
    if (dt != null) return dt.toLocal().millisecondsSinceEpoch;

    return DateTime.now().millisecondsSinceEpoch;
  }

  Map<String, List<double?>> _buildOverlaysForPainter() {
    if (!_indReady || _indPack == null) return <String, List<double?>>{};

    final out = <String, List<double?>>{};
    _indPack!.overlays.forEach((k, v) {
      if (_enabledOverlays.contains(k)) out[k] = v;
    });

    final stDir =
        _indPack!.overlays["supertrend_dir"] ??
        _indPack!.panels["supertrend_dir"];

    if (stDir != null && _enabledOverlays.contains("supertrend_dir")) {
      out["supertrend_dir"] = stDir;
    }

    return out;
  }

  Map<String, Map<String, List<double?>>> _buildGroupsForPainter() {
    if (!_indReady || _indPack == null) return {};
    return _indPack!.groups;
  }

  void _openChartTypeSheet() {
    HapticFeedback.lightImpact();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        Widget tile({
          required IconData icon,
          required String label,
          required ChartKind kind,
        }) {
          final selected = _chartKind == kind;

          return InkWell(
            onTap: () {
              Navigator.pop(ctx);
              setState(() => _chartKind = kind);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFFF1F5F9) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected
                      ? const Color(0xFF0F172A)
                      : const Color(0xFFE5E7EB),
                  width: selected ? 1.2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: const Color(0xFF0F172A)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  if (selected)
                    const Icon(
                      Icons.check_circle,
                      size: 18,
                      color: Color(0xFF16A34A),
                    ),
                ],
              ),
            ),
          );
        }

        final h = MediaQuery.of(ctx).size.height;

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: h * 0.82),
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 14,
              right: 14,
              top: 14,
              bottom: 18 + MediaQuery.of(ctx).padding.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 12),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Chart Type",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  runSpacing: 10,
                  children: [
                    tile(
                      icon: Icons.candlestick_chart,
                      label: "Candles",
                      kind: ChartKind.candles,
                    ),
                    tile(
                      icon: Icons.candlestick_chart_outlined,
                      label: "Hollow Candles",
                      kind: ChartKind.hollowCandles,
                    ),
                    tile(
                      icon: Icons.stacked_line_chart,
                      label: "Bars (OHLC)",
                      kind: ChartKind.bars,
                    ),
                    tile(
                      icon: Icons.height,
                      label: "High–Low",
                      kind: ChartKind.highLow,
                    ),
                    tile(
                      icon: Icons.bar_chart_rounded,
                      label: "Columns",
                      kind: ChartKind.columns,
                    ),
                    tile(
                      icon: Icons.show_chart,
                      label: "Line",
                      kind: ChartKind.line,
                    ),
                    tile(
                      icon: Icons.area_chart,
                      label: "Area",
                      kind: ChartKind.area,
                    ),
                    tile(
                      icon: Icons.horizontal_rule,
                      label: "Baseline",
                      kind: ChartKind.baseline,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openIndicatorsSheet() {
    HapticFeedback.lightImpact();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, modalSetState) {
            Widget chip(String key, String label) {
              final enabled = _enabledOverlays.contains(key);

              return InkWell(
                onTap: () {
                  setState(() {
                    if (enabled) {
                      _enabledOverlays.remove(key);
                    } else {
                      _enabledOverlays.add(key);
                    }
                  });

                  modalSetState(() {});
                },
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: enabled
                        ? const Color(0xFF0F172A)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: enabled
                          ? const Color(0xFF0F172A)
                          : const Color(0xFFE5E7EB),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        enabled ? Icons.check_circle : Icons.circle_outlined,
                        size: 16,
                        color: enabled ? Colors.white : const Color(0xFF0F172A),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: enabled
                              ? Colors.white
                              : const Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final h = MediaQuery.of(ctx).size.height;

            return ConstrainedBox(
              constraints: BoxConstraints(maxHeight: h * 0.82),
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: 14,
                  right: 14,
                  top: 14,
                  bottom: 18 + MediaQuery.of(ctx).padding.bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Indicators (Overlays)",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        chip("ema_12", "EMA 12"),
                        chip("ema_26", "EMA 26"),
                        chip("sma_20", "SMA 20"),
                        chip("wma_20", "WMA 20"),
                        chip("rma_20", "RMA 20"),
                        chip("dema_20", "DEMA 20"),
                        chip("tema_20", "TEMA 20"),
                        chip("hma_20", "HMA 20"),
                        chip("vwap", "VWAP"),
                        chip("bb_up", "BB Upper"),
                        chip("bb_mid", "BB Middle"),
                        chip("bb_lo", "BB Lower"),
                        chip("kc_up", "Keltner Up"),
                        chip("kc_mid", "Keltner Mid"),
                        chip("kc_lo", "Keltner Low"),
                        chip("don_up", "Donchian Up"),
                        chip("don_mid", "Donchian Mid"),
                        chip("don_lo", "Donchian Low"),
                        chip("sar", "Parabolic SAR"),
                        chip("supertrend", "Supertrend"),
                        chip("supertrend_dir", "ST Direction"),
                        chip("ichimoku", "Ichimoku"),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _enabledOverlays.clear();
                              });
                              modalSetState(() {});
                            },
                            child: const Text("Reset"),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text("Done"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Candle> get visibleData {
    if (fullData.isEmpty) return const [];
    final start = max(0, min(viewStart, max(fullData.length - 1, 0)));
    final end = min(start + viewSize, fullData.length);
    return fullData.sublist(start, end);
  }

  void _setInitialByWidth(double w) {
    if (w <= 0) return;
    final minSize = 10;
    final maxAllowed = max(minSize, min(fullData.length, 2000));
    final desired = (w / desiredCandlePx).round().clamp(minSize, maxAllowed);

    setState(() {
      viewSize = desired;
      viewStart = max(fullData.length - desired, 0);
    });
  }

  void _panChange(double dx) {
    if (chartWidth <= 0 || visibleData.isEmpty) return;

    final pxPerCandle = chartWidth / max(viewSize, 1);
    final deltaCandles = dx / pxPerCandle;

    final int nextStart = (viewStart - deltaCandles)
        .round()
        .clamp(0, max(fullData.length - viewSize, 0))
        .toInt();

    setState(() => viewStart = nextStart);
  }

  void _pinchScale(double scale) {
    final minSize = 10;
    final maxSize = max(40, fullData.length);

    final scaledSize = (viewSize / scale).round();
    final int nextSize = scaledSize
        .clamp(minSize, min(maxSize, fullData.length))
        .toInt();

    if (nextSize == viewSize) return;

    final center = viewStart + viewSize / 2;
    var nextStart = (center - nextSize / 2).round();
    nextStart = nextStart.clamp(0, max(fullData.length - nextSize, 0)).toInt();

    setState(() {
      viewSize = nextSize;
      viewStart = nextStart;
    });
  }

  void _doubleTapZoom() {
    final minSize = 10;
    final maxSize = max(40, fullData.length);

    final int next = (viewSize * 0.85).round().clamp(
      minSize,
      min(maxSize, fullData.length),
    );

    if (next == viewSize) return;

    final center = viewStart + viewSize / 2;
    var nextStart = (center - next / 2).round();
    nextStart = nextStart.clamp(0, max(fullData.length - next, 0)).toInt();

    setState(() {
      viewSize = next;
      viewStart = nextStart;
    });
  }

  void _axisZoomBegin() => _axisStartSize = viewSize.toDouble();

  void _axisZoomChange(double dy) {
    final minSize = 10;
    final maxSize = max(40, fullData.length);

    final factor = 1 + (dy * 0.005);
    var next = (_axisStartSize * factor).round();
    next = next.clamp(minSize, min(maxSize, fullData.length));

    if (next == viewSize) return;

    final center = viewStart + viewSize / 2;
    var nextStart = (center - next / 2).round();
    nextStart = nextStart.clamp(0, max(fullData.length - next, 0));

    setState(() {
      viewSize = next;
      viewStart = nextStart;
    });
  }

  Future<bool> _requestPhotosPermission() async {
    final p = await Permission.photos.request();
    if (p.isGranted) return true;
    final s = await Permission.storage.request();
    return s.isGranted;
  }

  Future<void> _captureAndSave() async {
    try {
      HapticFeedback.mediumImpact();
      await _requestPhotosPermission();

      final Uint8List? bytes = await _shot.capture(pixelRatio: 2.0);
      if (bytes == null) throw Exception("Capture failed");

      final dir = await getTemporaryDirectory();
      final file = File(
        "${dir.path}/snaptrade_${DateTime.now().millisecondsSinceEpoch}.png",
      );
      await file.writeAsBytes(bytes);

      await Share.shareXFiles([XFile(file.path)], text: "SnapTrade Chart");
    } catch (e) {
      toastCtrl.showToast(
        const ToastOptions(
          type: "error",
          title: "Error",
          message: "Unable to capture/share screenshot.",
          durationMs: 4000,
        ),
      );
    }
  }

  String _fmtTime(int ts) {
    final d = DateTime.fromMillisecondsSinceEpoch(ts);
    return intl.DateFormat("dd MMM yyyy").format(d);
  }

  String _fmtClock(int ts) {
    final d = DateTime.fromMillisecondsSinceEpoch(ts);
    String pad(int n) => n < 10 ? "0$n" : "$n";
    return "${pad(d.hour)}:${pad(d.minute)}:${pad(d.second)}";
  }

  List<_XLabel> _buildDateLabels(List<Candle> vd) {
    if (vd.isEmpty) return const [];

    final count = vd.length;
    final indices = <int>{0, count ~/ 4, count ~/ 2, count * 3 ~/ 4, count - 1}
      ..removeWhere((i) => i < 0 || i >= count);

    final sorted = indices.toList()..sort();

    return sorted.map((i) {
      final dt = DateTime.fromMillisecondsSinceEpoch(vd[i].timestamp);
      return _XLabel(index: i, text: intl.DateFormat("dd MMM").format(dt));
    }).toList();
  }

_MinMaxTicks _minMaxTicks(List<Candle> data) {
  if (data.isEmpty) {
    return const _MinMaxTicks(0, 1, [1, 0.8, 0.6, 0.4, 0.2, 0]);
  }

  final validLows = data
      .map((d) => d.low)
      .where((v) => v.isFinite && v > 0)
      .toList();

  final validHighs = data
      .map((d) => d.high)
      .where((v) => v.isFinite && v > 0)
      .toList();

  if (validLows.isEmpty || validHighs.isEmpty) {
    return const _MinMaxTicks(0, 1, [1, 0.8, 0.6, 0.4, 0.2, 0]);
  }

  double rawMin = validLows.reduce(min);
  double rawMax = validHighs.reduce(max);

  if (rawMax <= rawMin) {
    rawMax = rawMin + 1;
  }

  final pad = max(1.0, (rawMax - rawMin) * 0.03);
  double minY = rawMin - pad;
  double maxY = rawMax + pad;

  double roundDown(double v) => (v / 10).floor() * 10.0;
  double roundUp(double v) => (v / 10).ceil() * 10.0;

  minY = roundDown(minY);
  maxY = roundUp(maxY);

  if (maxY <= minY) {
    maxY = minY + 10;
  }

  const steps = 5;
  final ticks = List.generate(steps + 1, (i) {
    final v = minY + ((maxY - minY) * i) / steps;
    return v;
  }).reversed.toList();

  return _MinMaxTicks(minY, maxY, ticks);
}

  void _crossStart(Offset localPos, double chartW, int n) {
    setState(() {
      _crosshairOn = true;
      _crossLocal = localPos;
      _crossIdx = _xToIndex(localPos.dx, chartW, n);
    });
  }

  void _crossMove(Offset localPos, double chartW, int n) {
    if (!_crosshairOn) return;
    setState(() {
      _crossLocal = localPos;
      _crossIdx = _xToIndex(localPos.dx, chartW, n);
    });
  }

  void _crossEnd() {
    setState(() => _crosshairOn = false);
  }

  int _xToIndex(double x, double chartW, int n) {
    if (n <= 1 || chartW <= 0) return 0;
    final step = chartW / n;
    final i = (x / step).floor();
    return i.clamp(0, n - 1);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 40),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadCandles,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (fullData.isEmpty) {
      return const Center(child: Text('No candle data available'));
    }

    final td = Directionality.of(context);
    final text = AppColors.text(context);
    final sub = AppColors.textMuted(context);
    final border = AppColors.border(context);

    final vd = visibleData;
    _recomputeIndicators(vd);

    final mm = _minMaxTicks(vd);
    final last = vd.isNotEmpty ? vd.last : null;
    final sel = vd.isNotEmpty ? vd[_crossIdx.clamp(0, vd.length - 1)] : null;
    final shown = _crosshairOn ? sel : last;

    final price = shown?.close ?? 0;

    double prevClose = shown != null
        ? (vd.indexOf(shown) > 0 ? vd[vd.indexOf(shown) - 1].close : shown.open)
        : 0;

    final ch = shown == null ? 0 : (shown.close - prevClose);
    final chPct = prevClose == 0 ? 0 : (ch / prevClose) * 100;
    final changeClr = ch >= 0
        ? const Color(0xFF16A34A)
        : const Color(0xFFDC2626);

    final o = shown?.open ?? 0;
    final h = shown?.high ?? 0;
    final l = shown?.low ?? 0;
    final c = shown?.close ?? 0;

    return Screenshot(
      controller: _shot,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        color: Colors.white,
        child: Column(
          children: [
            const SizedBox(height: 14),

            _TopToolsRow(
              timeframe: _selectedInterval,
              // preset: widget.preset,
              onTimeframePress: () {
                widget.onTimeframePress?.call();
                _openIntervalSheet();
              },
              onCandlesPress: _openChartTypeSheet,
              onFxPress: () {
                widget.onFxPress?.call();
                _openIndicatorsSheet();
              },
              onGridPress: widget.onGridPress,
              // onUndo: widget.onUndo,
              // onRedo: widget.onRedo,
              onPresetPress: widget.onPresetPress,
              onCamera: _captureAndSave,
            ),

            const SizedBox(height: 8),

            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.name.isNotEmpty
                        ? widget.name
                        : widget.symbol.toUpperCase(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.symbol.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: sub,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "O ${_nf.format(o)}  H ${_nf.format(h)}  L ${_nf.format(l)}",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: text.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        "C ${_nf.format(c)}",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: changeClr,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "${ch >= 0 ? "+" : ""}${ch.toStringAsFixed(2)} (${chPct >= 0 ? "+" : ""}${chPct.toStringAsFixed(2)}%)",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: changeClr,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Volume ${shown?.volume.toStringAsFixed(0) ?? '0'}",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: text.withOpacity(0.55),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            Expanded(
              child: LayoutBuilder(
                builder: (context, cBox) {
                  chartWidth = cBox.maxWidth - 56;

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (chartWidth > 0 &&
                        viewSize == 20 &&
                        viewStart == 0 &&
                        fullData.isNotEmpty) {
                      _setInitialByWidth(chartWidth);
                    }
                  });

                  return LayoutBuilder(
                    builder: (context, box) {
                      final chartH = box.maxHeight;
                      final xAxisH = 22.0;

                      final range = (mm.maxY - mm.minY).abs() < 0.0001
                          ? 1.0
                          : (mm.maxY - mm.minY);

                      final yLast =
                          ((mm.maxY - price) / range).clamp(0.0, 1.0) *
                          (chartH - xAxisH);

                      final n = vd.length;
                      final step = (n <= 0) ? 1.0 : chartWidth / n;
                      final crossX = (_crossIdx * step) + (step / 2);

                      double yOf(double p) {
                        final t = ((p - mm.minY) / range).clamp(0.0, 1.0);
                        return (chartH - xAxisH) * (1 - t);
                      }

                      final crossY = shown == null ? 0.0 : yOf(shown.close);

                      return GestureDetector(
                        onDoubleTap: _doubleTapZoom,
                        onScaleUpdate: (d) {
                          if (d.scale != 1.0) _pinchScale(d.scale);
                        },
                        onHorizontalDragUpdate: (d) {
                          if (!_crosshairOn) _panChange(d.delta.dx);
                        },
                        onLongPressStart: (d) =>
                            _crossStart(d.localPosition, chartWidth, n),
                        onLongPressMoveUpdate: (d) =>
                            _crossMove(d.localPosition, chartWidth, n),
                        onLongPressEnd: (_) => _crossEnd(),
                        child: Stack(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Stack(
                                    children: [
                                      _ChartSwitch(
                                        kind: _chartKind,
                                        candles: vd,
                                        minY: mm.minY,
                                        maxY: mm.maxY,
                                        candleBodyPx: candleBodyPx,
                                        wickStroke: wickStroke,
                                        bodyRadius: bodyRadius,
                                        showXAxis: true,
                                        xLabels: _buildDateLabels(vd),
                                        textDirection: td,
                                      ),
                                      if (_indReady && _indPack != null)
                                        IgnorePointer(
                                          child: CustomPaint(
                                            painter: IndicatorOverlayPainter(
                                              candles: _mapToIndCandles(vd),
                                              minY: mm.minY,
                                              maxY: mm.maxY,
                                              overlays:
                                                  _buildOverlaysForPainter(),
                                              groups: _buildGroupsForPainter(),
                                              enabled: _enabledOverlays,
                                              xAxisHeight: 22,
                                            ),
                                            child: const SizedBox.expand(),
                                          ),
                                        ),
                                      if (_crosshairOn && vd.isNotEmpty)
                                        IgnorePointer(
                                          child: CustomPaint(
                                            painter: _CrosshairPainter(
                                              x: crossX,
                                              y: crossY,
                                              chartHeight: chartH - xAxisH,
                                              color: const Color(0xFF111827),
                                            ),
                                            child: const SizedBox.expand(),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onVerticalDragStart: (_) => _axisZoomBegin(),
                                  onVerticalDragUpdate: (d) =>
                                      _axisZoomChange(d.delta.dy),
                                  child: Container(
                                    width: 56,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    alignment: Alignment.centerRight,
                                    color: Colors.white,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: mm.ticks
                                          .map(
                                            (v) => Padding(
                                              padding: const EdgeInsets.only(
                                                right: 6,
                                              ),
                                              child: Text(
                                                _nf.format(v),
                                                textAlign: TextAlign.right,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Color(0xFF9CA3AF),
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            if (!_crosshairOn)
                              Positioned(
                                left: 0,
                                right: 56,
                                top: yLast,
                                child: IgnorePointer(
                                  child: SizedBox(
                                    height: 1,
                                    child: CustomPaint(
                                      painter: _DashedHLinePainter(
                                        color: const Color(0xFF16A34A),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                            Positioned(
                              top: (_crosshairOn ? crossY : yLast) - 12,
                              right: 56 - 6,
                              child: IgnorePointer(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _crosshairOn
                                        ? const Color(0xFF111827)
                                        : (ch >= 0
                                              ? const Color(0xFF16A34A)
                                              : const Color(0xFFDC2626)),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    _nf.format(price),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            if (_crosshairOn && shown != null)
                              Positioned(
                                left: 0,
                                right: 56,
                                bottom: 4,
                                child: IgnorePointer(
                                  child: Align(
                                    alignment: Alignment.center,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF111827),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        _fmtTime(shown.timestamp),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Container(
                //   padding: const EdgeInsets.symmetric(
                //     horizontal: 8,
                //     vertical: 4,
                //   ),
                //   decoration: BoxDecoration(
                //     color: const Color(0xFFF9FAFB),
                //     borderRadius: BorderRadius.circular(8),
                //     border: Border.all(color: border, width: 1),
                //   ),
                //   child: Row(
                //     children: [
                //       Text(
                //         "Date Range",
                //         style: TextStyle(
                //           color: sub,
                //           fontSize: 11,
                //           fontWeight: FontWeight.w800,
                //         ),
                //       ),
                //       const SizedBox(width: 4),
                //       Icon(Icons.expand_more, size: 16, color: sub),
                //     ],
                //   ),
                // ),
                Text(
                  "${_fmtClock(DateTime.now().millisecondsSinceEpoch)} (UTC+5:30)",
                  style: TextStyle(
                    color: sub,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      color: text,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                    children: [
                      const TextSpan(text: "% log "),
                      TextSpan(
                        text: "AUTO",
                        style: TextStyle(
                          color: sub,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _openIntervalSheet() {
    HapticFeedback.lightImpact();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 14,
            right: 14,
            top: 14,
            bottom: 18 + MediaQuery.of(ctx).padding.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Select Interval",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _intervalOptions.map((item) {
                  final selected = _selectedInterval == item;

                  return InkWell(
                    onTap: () {
                      Navigator.pop(ctx);

                      if (_selectedInterval == item) return;

                      setState(() {
                        _selectedInterval = item;
                        _crosshairOn = false;
                        viewStart = 0;
                        viewSize = 20;
                      });

                      _loadCandles();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF0F172A)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? const Color(0xFF0F172A)
                              : const Color(0xFFE5E7EB),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (selected) ...[
                            const Icon(
                              Icons.check_circle,
                              size: 16,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            item,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: selected
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MinMaxTicks {
  final double minY;
  final double maxY;
  final List<double> ticks;
  const _MinMaxTicks(this.minY, this.maxY, this.ticks);
}

class _XLabel {
  final int index;
  final String text;
  const _XLabel({required this.index, required this.text});
}

class _CrosshairPainter extends CustomPainter {
  final double x;
  final double y;
  final double chartHeight;
  final Color color;

  _CrosshairPainter({
    required this.x,
    required this.y,
    required this.chartHeight,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color.withOpacity(0.55)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(x, 0), Offset(x, chartHeight), p);
    canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
  }

  @override
  bool shouldRepaint(covariant _CrosshairPainter oldDelegate) {
    return oldDelegate.x != x ||
        oldDelegate.y != y ||
        oldDelegate.chartHeight != chartHeight ||
        oldDelegate.color != color;
  }
}

class _GrowwCandleChart extends StatelessWidget {
  final List<Candle> candles;
  final double minY;
  final double maxY;
  final TextDirection textDirection;
  final double candleBodyPx;
  final double wickStroke;
  final double bodyRadius;
  final bool showXAxis;
  final List<_XLabel> xLabels;

  const _GrowwCandleChart({
    required this.candles,
    required this.minY,
    required this.maxY,
    required this.candleBodyPx,
    required this.wickStroke,
    required this.bodyRadius,
    required this.showXAxis,
    required this.xLabels,
    required this.textDirection,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GrowwCandlePainter(
        candles: candles,
        minY: minY,
        maxY: maxY,
        candleBodyPx: candleBodyPx,
        wickStroke: wickStroke,
        bodyRadius: bodyRadius,
        showXAxis: showXAxis,
        xLabels: xLabels,
        textDirection: textDirection,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _ChartSwitch extends StatelessWidget {
  final ChartKind kind;
  final List<Candle> candles;
  final double minY;
  final double maxY;
  final TextDirection textDirection;
  final double candleBodyPx;
  final double wickStroke;
  final double bodyRadius;
  final bool showXAxis;
  final List<_XLabel> xLabels;

  const _ChartSwitch({
    required this.kind,
    required this.candles,
    required this.minY,
    required this.maxY,
    required this.candleBodyPx,
    required this.wickStroke,
    required this.bodyRadius,
    required this.showXAxis,
    required this.xLabels,
    required this.textDirection,
  });

  @override
  Widget build(BuildContext context) {
    switch (kind) {
      case ChartKind.candles:
        return _GrowwCandleChart(
          candles: candles,
          minY: minY,
          maxY: maxY,
          candleBodyPx: candleBodyPx,
          wickStroke: wickStroke,
          bodyRadius: bodyRadius,
          showXAxis: showXAxis,
          xLabels: xLabels,
          textDirection: textDirection,
        );
      case ChartKind.hollowCandles:
        return CustomPaint(
          painter: _HollowCandlePainter(
            candles: candles,
            minY: minY,
            maxY: maxY,
            candleBodyPx: candleBodyPx,
            wickStroke: wickStroke,
            bodyRadius: bodyRadius,
            showXAxis: showXAxis,
            xLabels: xLabels,
            textDirection: textDirection,
          ),
          child: const SizedBox.expand(),
        );
      case ChartKind.bars:
        return CustomPaint(
          painter: _OhlcBarPainter(
            candles: candles,
            minY: minY,
            maxY: maxY,
            showXAxis: showXAxis,
            xLabels: xLabels,
            textDirection: textDirection,
          ),
          child: const SizedBox.expand(),
        );
      case ChartKind.highLow:
        return CustomPaint(
          painter: _HighLowPainter(
            candles: candles,
            minY: minY,
            maxY: maxY,
            showXAxis: showXAxis,
            xLabels: xLabels,
            textDirection: textDirection,
          ),
          child: const SizedBox.expand(),
        );
      case ChartKind.columns:
        return CustomPaint(
          painter: _ColumnsPainter(
            candles: candles,
            minY: minY,
            maxY: maxY,
            showXAxis: showXAxis,
            xLabels: xLabels,
            textDirection: textDirection,
          ),
          child: const SizedBox.expand(),
        );
      case ChartKind.line:
        return CustomPaint(
          painter: _LinePainter(
            candles: candles,
            minY: minY,
            maxY: maxY,
            showXAxis: showXAxis,
            xLabels: xLabels,
            textDirection: textDirection,
          ),
          child: const SizedBox.expand(),
        );
      case ChartKind.area:
        return CustomPaint(
          painter: _AreaPainter(
            candles: candles,
            minY: minY,
            maxY: maxY,
            showXAxis: showXAxis,
            xLabels: xLabels,
            textDirection: textDirection,
          ),
          child: const SizedBox.expand(),
        );
      case ChartKind.baseline:
        return CustomPaint(
          painter: _BaselinePainter(
            candles: candles,
            minY: minY,
            maxY: maxY,
            showXAxis: showXAxis,
            xLabels: xLabels,
            textDirection: textDirection,
          ),
          child: const SizedBox.expand(),
        );
    }
  }
}

class _HollowCandlePainter extends _GrowwCandlePainter {
  _HollowCandlePainter({
    required super.candles,
    required super.minY,
    required super.maxY,
    required super.candleBodyPx,
    required super.wickStroke,
    required super.bodyRadius,
    required super.showXAxis,
    required super.xLabels,
    required super.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty) return;

    const green = Color(0xFF16A34A);
    const red = Color(0xFFDC2626);
    const axisLine = Color(0xFFE5E7EB);
    const label = Color(0xFF9CA3AF);

    final xAxisH = showXAxis ? 22.0 : 0.0;
    final chartH = max(1.0, size.height - xAxisH);
    final range = (maxY - minY).abs() < 0.00001 ? 1.0 : (maxY - minY);

    double yOf(double price) {
      final t = ((price - minY) / range).clamp(0.0, 1.0);
      return chartH * (1 - t);
    }

    final n = candles.length;
    final step = size.width / n;
    final bodyW = min(candleBodyPx, step * 0.90);

    if (showXAxis) {
      final p = Paint()
        ..color = axisLine
        ..strokeWidth = 0.8;
      canvas.drawLine(Offset(0, chartH), Offset(size.width, chartH), p);
    }

    for (int i = 0; i < n; i++) {
      final c = candles[i];
      final isUp = c.close >= c.open;

      final wickPaint = Paint()
        ..color = isUp ? green : red
        ..strokeWidth = wickStroke
        ..strokeCap = StrokeCap.round;

      final fillPaint = Paint()..color = red;
      final strokePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = green;

      final x = (i * step) + step / 2;
      final yHigh = yOf(c.high);
      final yLow = yOf(c.low);
      final yOpen = yOf(c.open);
      final yClose = yOf(c.close);

      canvas.drawLine(Offset(x, yHigh), Offset(x, yLow), wickPaint);

      final top = min(yOpen, yClose);
      final bottom = max(yOpen, yClose);
      final rect = Rect.fromLTWH(
        x - bodyW / 2,
        top,
        bodyW,
        max(2.0, bottom - top),
      );
      final rr = RRect.fromRectAndRadius(rect, Radius.circular(bodyRadius));

      if (isUp) {
        canvas.drawRRect(rr, strokePaint);
      } else {
        canvas.drawRRect(rr, fillPaint);
      }
    }

    if (showXAxis && xLabels.isNotEmpty) {
      for (final xl in xLabels) {
        final x = (xl.index * step) + step / 2;
        final tp = TextPainter(
          text: TextSpan(
            text: xl.text,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: label,
            ),
          ),
          textDirection: textDirection,
        )..layout();

        final dx = (x - tp.width / 2).clamp(0.0, size.width - tp.width);
        tp.paint(canvas, Offset(dx, chartH + 4));
      }
    }
  }
}

class _OhlcBarPainter extends CustomPainter {
  final List<Candle> candles;
  final double minY, maxY;
  final bool showXAxis;
  final List<_XLabel> xLabels;
  final TextDirection textDirection;

  _OhlcBarPainter({
    required this.candles,
    required this.minY,
    required this.maxY,
    required this.showXAxis,
    required this.xLabels,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty) return;

    const green = Color(0xFF16A34A);
    const red = Color(0xFFDC2626);
    const axisLine = Color(0xFFE5E7EB);
    const label = Color(0xFF9CA3AF);

    final xAxisH = showXAxis ? 22.0 : 0.0;
    final chartH = max(1.0, size.height - xAxisH);
    final range = (maxY - minY).abs() < 0.00001 ? 1.0 : (maxY - minY);

    double yOf(double price) {
      final t = ((price - minY) / range).clamp(0.0, 1.0);
      return chartH * (1 - t);
    }

    final n = candles.length;
    final step = size.width / n;

    if (showXAxis) {
      final p = Paint()
        ..color = axisLine
        ..strokeWidth = 0.8;
      canvas.drawLine(Offset(0, chartH), Offset(size.width, chartH), p);
    }

    for (int i = 0; i < n; i++) {
      final c = candles[i];
      final isUp = c.close >= c.open;

      final p = Paint()
        ..color = isUp ? green : red
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;

      final x = (i * step) + step / 2;
      final yHigh = yOf(c.high);
      final yLow = yOf(c.low);
      final yOpen = yOf(c.open);
      final yClose = yOf(c.close);

      canvas.drawLine(Offset(x, yHigh), Offset(x, yLow), p);
      canvas.drawLine(Offset(x - step * 0.25, yOpen), Offset(x, yOpen), p);
      canvas.drawLine(Offset(x, yClose), Offset(x + step * 0.25, yClose), p);
    }

    if (showXAxis && xLabels.isNotEmpty) {
      for (final xl in xLabels) {
        final x = (xl.index * step) + step / 2;
        final tp = TextPainter(
          text: TextSpan(
            text: xl.text,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: label,
            ),
          ),
          textDirection: textDirection,
        )..layout();

        final dx = (x - tp.width / 2).clamp(0.0, size.width - tp.width);
        tp.paint(canvas, Offset(dx, chartH + 4));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _OhlcBarPainter oldDelegate) => true;
}

class _HighLowPainter extends CustomPainter {
  final List<Candle> candles;
  final double minY, maxY;
  final bool showXAxis;
  final List<_XLabel> xLabels;
  final TextDirection textDirection;

  _HighLowPainter({
    required this.candles,
    required this.minY,
    required this.maxY,
    required this.showXAxis,
    required this.xLabels,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty) return;

    const axisLine = Color(0xFFE5E7EB);
    const label = Color(0xFF9CA3AF);
    const stroke = Color(0xFF0F172A);

    final xAxisH = showXAxis ? 22.0 : 0.0;
    final chartH = max(1.0, size.height - xAxisH);
    final range = (maxY - minY).abs() < 0.00001 ? 1.0 : (maxY - minY);

    double yOf(double price) {
      final t = ((price - minY) / range).clamp(0.0, 1.0);
      return chartH * (1 - t);
    }

    final n = candles.length;
    final step = size.width / n;

    if (showXAxis) {
      final p = Paint()
        ..color = axisLine
        ..strokeWidth = 0.8;
      canvas.drawLine(Offset(0, chartH), Offset(size.width, chartH), p);
    }

    final p = Paint()
      ..color = stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < n; i++) {
      final c = candles[i];
      final x = (i * step) + step / 2;
      canvas.drawLine(Offset(x, yOf(c.high)), Offset(x, yOf(c.low)), p);
    }

    if (showXAxis && xLabels.isNotEmpty) {
      for (final xl in xLabels) {
        final x = (xl.index * step) + step / 2;
        final tp = TextPainter(
          text: TextSpan(
            text: xl.text,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: label,
            ),
          ),
          textDirection: textDirection,
        )..layout();

        final dx = (x - tp.width / 2).clamp(0.0, size.width - tp.width);
        tp.paint(canvas, Offset(dx, chartH + 4));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HighLowPainter oldDelegate) => true;
}

class _ColumnsPainter extends CustomPainter {
  final List<Candle> candles;
  final double minY, maxY;
  final bool showXAxis;
  final List<_XLabel> xLabels;
  final TextDirection textDirection;

  _ColumnsPainter({
    required this.candles,
    required this.minY,
    required this.maxY,
    required this.showXAxis,
    required this.xLabels,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty) return;

    const axisLine = Color(0xFFE5E7EB);
    const label = Color(0xFF9CA3AF);

    final xAxisH = showXAxis ? 22.0 : 0.0;
    final chartH = max(1.0, size.height - xAxisH);
    final range = (maxY - minY).abs() < 0.00001 ? 1.0 : (maxY - minY);

    double yOf(double price) {
      final t = ((price - minY) / range).clamp(0.0, 1.0);
      return chartH * (1 - t);
    }

    final n = candles.length;
    final step = size.width / n;

    if (showXAxis) {
      final p = Paint()
        ..color = axisLine
        ..strokeWidth = 0.8;
      canvas.drawLine(Offset(0, chartH), Offset(size.width, chartH), p);
    }

    for (int i = 0; i < n; i++) {
      final c = candles[i];
      final xCenter = (i * step) + step / 2;
      final w = step * 0.65;
      final y = yOf(c.close);
      final rect = Rect.fromLTWH(xCenter - w / 2, y, w, chartH - y);

      final paint = Paint()..color = const Color(0xFF0F172A).withOpacity(0.12);

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        paint,
      );
    }

    if (showXAxis && xLabels.isNotEmpty) {
      for (final xl in xLabels) {
        final x = (xl.index * step) + step / 2;
        final tp = TextPainter(
          text: TextSpan(
            text: xl.text,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: label,
            ),
          ),
          textDirection: textDirection,
        )..layout();

        final dx = (x - tp.width / 2).clamp(0.0, size.width - tp.width);
        tp.paint(canvas, Offset(dx, chartH + 4));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ColumnsPainter oldDelegate) => true;
}

class _LinePainter extends CustomPainter {
  final List<Candle> candles;
  final double minY, maxY;
  final bool showXAxis;
  final List<_XLabel> xLabels;
  final TextDirection textDirection;

  _LinePainter({
    required this.candles,
    required this.minY,
    required this.maxY,
    required this.showXAxis,
    required this.xLabels,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.length < 2) return;

    const axisLine = Color(0xFFE5E7EB);
    const label = Color(0xFF9CA3AF);

    final xAxisH = showXAxis ? 22.0 : 0.0;
    final chartH = max(1.0, size.height - xAxisH);
    final range = (maxY - minY).abs() < 0.00001 ? 1.0 : (maxY - minY);

    double yOf(double price) {
      final t = ((price - minY) / range).clamp(0.0, 1.0);
      return chartH * (1 - t);
    }

    final n = candles.length;
    final step = size.width / (n - 1);

    if (showXAxis) {
      final p = Paint()
        ..color = axisLine
        ..strokeWidth = 0.8;
      canvas.drawLine(Offset(0, chartH), Offset(size.width, chartH), p);
    }

    final path = Path();
    for (int i = 0; i < n; i++) {
      final x = i * step;
      final y = yOf(candles[i].close);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final pLine = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, pLine);

    if (showXAxis && xLabels.isNotEmpty) {
      for (final xl in xLabels) {
        final x = (xl.index * (size.width / n)) + (size.width / n) / 2;
        final tp = TextPainter(
          text: TextSpan(
            text: xl.text,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: label,
            ),
          ),
          textDirection: textDirection,
        )..layout();

        final dx = (x - tp.width / 2).clamp(0.0, size.width - tp.width);
        tp.paint(canvas, Offset(dx, chartH + 4));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) => true;
}

class _AreaPainter extends _LinePainter {
  _AreaPainter({
    required super.candles,
    required super.minY,
    required super.maxY,
    required super.showXAxis,
    required super.xLabels,
    required super.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.length < 2) return;

    final xAxisH = showXAxis ? 22.0 : 0.0;
    final chartH = max(1.0, size.height - xAxisH);
    final range = (maxY - minY).abs() < 0.00001 ? 1.0 : (maxY - minY);

    double yOf(double price) {
      final t = ((price - minY) / range).clamp(0.0, 1.0);
      return chartH * (1 - t);
    }

    final n = candles.length;
    final step = size.width / (n - 1);

    final linePath = Path();
    for (int i = 0; i < n; i++) {
      final x = i * step;
      final y = yOf(candles[i].close);
      if (i == 0) {
        linePath.moveTo(x, y);
      } else {
        linePath.lineTo(x, y);
      }
    }

    final areaPath = Path.from(linePath)
      ..lineTo(size.width, chartH)
      ..lineTo(0, chartH)
      ..close();

    final fill = Paint()..color = const Color(0xFF0F172A).withOpacity(0.10);
    canvas.drawPath(areaPath, fill);

    final stroke = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    canvas.drawPath(linePath, stroke);
  }
}

class _BaselinePainter extends _LinePainter {
  _BaselinePainter({
    required super.candles,
    required super.minY,
    required super.maxY,
    required super.showXAxis,
    required super.xLabels,
    required super.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    super.paint(canvas, size);

    final xAxisH = showXAxis ? 22.0 : 0.0;
    final chartH = max(1.0, size.height - xAxisH);

    final p = Paint()
      ..color = const Color(0xFFE5E7EB)
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(0, chartH * 0.5),
      Offset(size.width, chartH * 0.5),
      p,
    );
  }
}

class _GrowwCandlePainter extends CustomPainter {
  final List<Candle> candles;
  final double minY;
  final double maxY;
  final TextDirection textDirection;
  final double candleBodyPx;
  final double wickStroke;
  final double bodyRadius;
  final bool showXAxis;
  final List<_XLabel> xLabels;

  _GrowwCandlePainter({
    required this.candles,
    required this.minY,
    required this.maxY,
    required this.candleBodyPx,
    required this.wickStroke,
    required this.bodyRadius,
    required this.showXAxis,
    required this.xLabels,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty) return;

    const green = Color(0xFF16A34A);
    const red = Color(0xFFDC2626);
    const axisLine = Color(0xFFE5E7EB);
    const label = Color(0xFF9CA3AF);

    final xAxisH = showXAxis ? 22.0 : 0.0;
    final chartH = max(1.0, size.height - xAxisH);
    final range = (maxY - minY).abs() < 0.00001 ? 1.0 : (maxY - minY);

    double yOf(double price) {
      final t = ((price - minY) / range).clamp(0.0, 1.0);
      return chartH * (1 - t);
    }

    final n = candles.length;
    final step = size.width / n;
    final bodyW = min(candleBodyPx, step * 0.90);

    if (showXAxis) {
      final p = Paint()
        ..color = axisLine
        ..strokeWidth = 0.8;
      canvas.drawLine(Offset(0, chartH), Offset(size.width, chartH), p);
    }

    for (int i = 0; i < n; i++) {
      final c = candles[i];
      final isUp = c.close >= c.open;

      final bodyPaint = Paint()..color = isUp ? green : red;
      final wickPaint = Paint()
        ..color = isUp ? green : red
        ..strokeWidth = wickStroke
        ..strokeCap = StrokeCap.round;

      final x = (i * step) + step / 2;
      final yHigh = yOf(c.high);
      final yLow = yOf(c.low);
      final yOpen = yOf(c.open);
      final yClose = yOf(c.close);

      canvas.drawLine(Offset(x, yHigh), Offset(x, yLow), wickPaint);

      final top = min(yOpen, yClose);
      final bottom = max(yOpen, yClose);

      final rect = Rect.fromLTWH(
        x - bodyW / 2,
        top,
        bodyW,
        max(2.0, bottom - top),
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(bodyRadius)),
        bodyPaint,
      );
    }

    if (showXAxis && xLabels.isNotEmpty) {
      for (final xl in xLabels) {
        final x = (xl.index * step) + step / 2;
        final tp = TextPainter(
          text: TextSpan(
            text: xl.text,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: label,
            ),
          ),
          textDirection: textDirection,
        )..layout();

        final dx = (x - tp.width / 2).clamp(0.0, size.width - tp.width);
        tp.paint(canvas, Offset(dx, chartH + 4));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GrowwCandlePainter old) {
    return old.candles != candles ||
        old.minY != minY ||
        old.maxY != maxY ||
        old.candleBodyPx != candleBodyPx ||
        old.wickStroke != wickStroke ||
        old.bodyRadius != bodyRadius ||
        old.showXAxis != showXAxis ||
        old.xLabels != xLabels;
  }
}

class _TopToolsRow extends StatelessWidget {
  final String timeframe;
  // final String preset;
  final VoidCallback? onTimeframePress;
  final VoidCallback? onCandlesPress;
  final VoidCallback? onFxPress;
  final VoidCallback? onGridPress;
  // final VoidCallback? onUndo;
  // final VoidCallback? onRedo;
  final VoidCallback? onPresetPress;
  final VoidCallback onCamera;

  const _TopToolsRow({
    required this.timeframe,
    // required this.preset,
    required this.onTimeframePress,
    required this.onCandlesPress,
    required this.onFxPress,
    required this.onGridPress,
    // required this.onUndo,
    // required this.onRedo,
    required this.onPresetPress,
    required this.onCamera,
  });

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFFFDAF17);
    const icon = Color(0xFF0F172A);
    const sub = Color(0xFF6B7280);

    Widget divider() => Container(
      width: 2,
      height: 20,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: brand,
        borderRadius: BorderRadius.circular(2),
      ),
    );

    Widget iconBtn(IconData ic, VoidCallback? onTap) => InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Icon(ic, size: 18, color: icon),
      ),
    );

    return SizedBox(
      width: double.infinity,
      child: Row(
        children: [
          InkWell(
            onTap: onTimeframePress,
            child: Text(
              timeframe,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: icon,
              ),
            ),
          ),
          divider(),
          iconBtn(Icons.candlestick_chart, onCandlesPress),
          divider(),
          InkWell(
            onTap: onFxPress,
            child: const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Text(
                "FX",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: icon,
                ),
              ),
            ),
          ),
          iconBtn(Icons.grid_view_rounded, onGridPress),
          divider(),
          // iconBtn(Icons.undo_rounded, onUndo),
          // iconBtn(Icons.redo_rounded, onRedo),
          // InkWell(
          //   onTap: onPresetPress,
          //   child: Padding(
          //     padding: const EdgeInsets.only(
          //       left: 8,
          //       right: 6,
          //       top: 2,
          //       bottom: 2,
          //     ),
          //     child: Row(
          //       children: [
          //         Text(
          //           preset,
          //           style: const TextStyle(
          //             fontSize: 13,
          //             fontWeight: FontWeight.w700,
          //             color: icon,
          //           ),
          //         ),
          //         const SizedBox(width: 4),
          //         const Icon(Icons.expand_more, size: 16, color: sub),
          //       ],
          //     ),
          //   ),
          // ),
          // divider(),
          iconBtn(Icons.camera_alt, onCamera),
        ],
      ),
    );
  }
}

class _DashedHLinePainter extends CustomPainter {
  final Color color;
  final double dashWidth;
  final double dashSpace;

  const _DashedHLinePainter({
    required this.color,
    this.dashWidth = 6,
    this.dashSpace = 4,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;

    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), p);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
