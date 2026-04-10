import 'dart:math';
import 'package:flutter/material.dart';
import 'indicator_engine.dart';

class IndicatorOverlayPainter extends CustomPainter {
  final List<Candle> candles;
  final double minY;
  final double maxY;

  final Map<String, List<double?>> overlays;

  final Map<String, Map<String, List<double?>>>? groups;

  final Set<String>? enabled;

  final double xAxisHeight;

  IndicatorOverlayPainter({required this.candles, required this.minY, required this.maxY, required this.overlays, this.groups, this.enabled, this.xAxisHeight = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.length < 2) return;

    final range = (maxY - minY).abs() < 0.00001 ? 1.0 : (maxY - minY);

    final chartH = max(1.0, size.height - xAxisHeight);

    double yOf(double price) {
      final t = ((price - minY) / range).clamp(0.0, 1.0);
      return chartH * (1 - t);
    }

    final n = candles.length;

    final step = size.width / max(n, 1);

    Offset pt(int i, double v) => Offset((i * step) + step / 2, yOf(v));

    void drawSeriesLine(List<double?> values, Paint paint) {
      final path = Path();
      bool started = false;

      final m = min(values.length, n);
      for (int i = 0; i < m; i++) {
        final v = values[i];
        if (v == null || v.isNaN || v.isInfinite) continue;

        final p = pt(i, v);
        if (!started) {
          path.moveTo(p.dx, p.dy);
          started = true;
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }

      if (started) canvas.drawPath(path, paint);
    }

    void drawSeriesSegmentedByDir({required List<double?> values, required List<double?> dir, required Paint upPaint, required Paint downPaint}) {
      final m = min(min(values.length, dir.length), n);
      for (int i = 1; i < m; i++) {
        final a = values[i - 1], b = values[i];
        if (a == null || b == null) continue;

        final d = (dir[i] ?? 1) >= 0 ? 1 : -1;
        final paint = (d == 1) ? upPaint : downPaint;

        final p1 = pt(i - 1, a);
        final p2 = pt(i, b);
        canvas.drawLine(p1, p2, paint);
      }
    }

    Paint mk(Color c, {double w = 1.3, double op = 1.0}) => Paint()
      ..color = c.withOpacity(op)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;

    final paintByKey = <String, Paint>{
      "ema_12": mk(const Color(0xFF2563EB), w: 1.4),
      "ema_26": mk(const Color(0xFF7C3AED), w: 1.4),
      "sma_20": mk(const Color(0xFF0F172A), w: 1.2, op: 0.55),
      "wma_20": mk(const Color(0xFF0EA5E9), w: 1.2, op: 0.70),
      "rma_20": mk(const Color(0xFF64748B), w: 1.1, op: 0.70),
      "dema_20": mk(const Color(0xFFF97316), w: 1.2, op: 0.70),
      "tema_20": mk(const Color(0xFF10B981), w: 1.2, op: 0.70),
      "hma_20": mk(const Color(0xFFEF4444), w: 1.2, op: 0.70),

      

      "vwap": mk(const Color(0xFF0F172A), w: 1.2, op: 0.55),

      "bb_up": mk(const Color(0xFF0F172A), w: 1.1, op: 0.18),
      "bb_lo": mk(const Color(0xFF0F172A), w: 1.1, op: 0.18),
      "bb_mid": mk(const Color(0xFF0F172A), w: 1.1, op: 0.25),

      "kc_up": mk(const Color(0xFF0F172A), w: 1.1, op: 0.16),
      "kc_lo": mk(const Color(0xFF0F172A), w: 1.1, op: 0.16),
      "kc_mid": mk(const Color(0xFF0F172A), w: 1.1, op: 0.22),

      "don_up": mk(const Color(0xFF0F172A), w: 1.1, op: 0.14),
      "don_lo": mk(const Color(0xFF0F172A), w: 1.1, op: 0.14),
      "don_mid": mk(const Color(0xFF0F172A), w: 1.1, op: 0.20),

      "sar": mk(const Color(0xFF0F172A), w: 1.0, op: 0.50),

      "supertrend": mk(const Color(0xFF0F172A), w: 1.6, op: 0.9),
    };

    Paint fallbackPaint(String key) {
      final h = key.hashCode.abs();
      final palette = <Color>[const Color(0xFF2563EB), const Color(0xFF7C3AED), const Color(0xFF0EA5E9), const Color(0xFF10B981), const Color(0xFFF59E0B), const Color(0xFFEF4444), const Color(0xFF0F172A)];
      final c = palette[h % palette.length];
      return mk(c, w: 1.15, op: 0.55);
    }

    bool isEnabled(String key) => enabled == null || enabled!.contains(key);

    if (isEnabled("supertrend") && overlays["supertrend"] != null && overlays["supertrend_dir"] != null) {
      drawSeriesSegmentedByDir(values: overlays["supertrend"]!, dir: overlays["supertrend_dir"]!, upPaint: mk(const Color(0xFF16A34A), w: 1.6, op: 0.95), downPaint: mk(const Color(0xFFDC2626), w: 1.6, op: 0.95));
    }

    overlays.forEach((key, values) {
      if (key == "supertrend_dir") return;
      if (key == "supertrend") {
        if (overlays["supertrend_dir"] != null) return;
      }

      if (!isEnabled(key)) return;

      if (values.isEmpty) return;

      final paint = paintByKey[key] ?? fallbackPaint(key);
      drawSeriesLine(values, paint);
    });

    final g = groups?["ichimoku"];
    if (g != null) {
      if (enabled == null || enabled!.contains("ichimoku")) {
        if (g["tenkan"] != null) {
          drawSeriesLine(g["tenkan"]!, mk(const Color(0xFF2563EB), w: 1.1, op: 0.55));
        }
        if (g["kijun"] != null) {
          drawSeriesLine(g["kijun"]!, mk(const Color(0xFFF97316), w: 1.1, op: 0.55));
        }

        if (g["senkou_a"] != null) {
          drawSeriesLine(g["senkou_a"]!, mk(const Color(0xFF16A34A), w: 1.0, op: 0.40));
        }
        if (g["senkou_b"] != null) {
          drawSeriesLine(g["senkou_b"]!, mk(const Color(0xFFDC2626), w: 1.0, op: 0.40));
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant IndicatorOverlayPainter oldDelegate) {
    return oldDelegate.candles != candles || oldDelegate.minY != minY || oldDelegate.maxY != maxY || oldDelegate.overlays != overlays || oldDelegate.groups != groups || oldDelegate.enabled != enabled || oldDelegate.xAxisHeight != xAxisHeight;
  }
}
