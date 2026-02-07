import 'dart:math';

class Candle {
  final int timestamp;
  final double open, high, low, close;
  final double? volume;

  Candle({required this.timestamp, required this.open, required this.high, required this.low, required this.close, this.volume});
}

class IndicatorPack {
  final Map<String, List<double?>> overlays;

  final Map<String, List<double?>> panels;

  final Map<String, Map<String, List<double?>>> groups;

  IndicatorPack({required this.overlays, required this.panels, required this.groups});
}

class IndicatorEngine {
  // =========================
  // PUBLIC: compute 30+ indicators
  // =========================
  static IndicatorPack computeAll(
    List<Candle> candles, {
    int emaFast = 12,
    int emaSlow = 26,
    int macdSignal = 9,
    int rsiLen = 14,
    int stochLen = 14,
    int stochSmoothK = 3,
    int stochSmoothD = 3,
    int atrLen = 14,
    int adxLen = 14,
    int cciLen = 20,
    int bbLen = 20,
    double bbK = 2.0,
    int kcLen = 20,
    double kcK = 2.0,
    int donLen = 20,
    int ichimokuTenkan = 9,
    int ichimokuKijun = 26,
    int ichimokuSenkouB = 52,
    double supertrendMult = 3.0,
    int supertrendAtr = 10,
    double sarStep = 0.02,
    double sarMax = 0.2,
    int trixLen = 15,
    int fisherLen = 9,
    int cmfLen = 20,
    int mfiLen = 14,
  }) {
    final n = candles.length;
    final outOver = <String, List<double?>>{};
    final outPan = <String, List<double?>>{};
    final outGrp = <String, Map<String, List<double?>>>{};

    if (n == 0) {
      return IndicatorPack(overlays: outOver, panels: outPan, groups: outGrp);
    }

    final open = candles.map((c) => c.open).toList(growable: false);
    final high = candles.map((c) => c.high).toList(growable: false);
    final low = candles.map((c) => c.low).toList(growable: false);
    final close = candles.map((c) => c.close).toList(growable: false);
    final vol = candles.map((c) => c.volume).toList(growable: false);

    // 1) SMA
    outOver["sma_20"] = sma(close, 20);
    // 2) EMA
    outOver["ema_$emaFast"] = ema(close, emaFast);
    outOver["ema_$emaSlow"] = ema(close, emaSlow);
    // 3) WMA
    outOver["wma_20"] = wma(close, 20);
    // 4) RMA (Wilder)
    outOver["rma_20"] = rma(close, 20);
    // 5) DEMA
    outOver["dema_20"] = dema(close, 20);
    // 6) TEMA
    outOver["tema_20"] = tema(close, 20);
    // 7) HMA
    outOver["hma_20"] = hma(close, 20);

    // 8) RSI
    outPan["rsi_$rsiLen"] = rsiWilder(close, rsiLen);

    // 9) Stochastic %K/%D
    final st = stochastic(high, low, close, stochLen, stochSmoothK, stochSmoothD);
    outPan["stoch_k"] = st.k;
    outPan["stoch_d"] = st.d;

    // 10) Stoch RSI
    final srsi = stochRsi(close, rsiLen, stochLen, stochSmoothK, stochSmoothD);
    outPan["stochrsi_k"] = srsi.k;
    outPan["stochrsi_d"] = srsi.d;

    // 11) MACD (line/signal/hist)
    final macd = macdLine(close, emaFast, emaSlow, macdSignal);
    outPan["macd"] = macd.macd;
    outPan["macd_signal"] = macd.signal;
    outPan["macd_hist"] = macd.hist;

    // 12) True Range
    outPan["tr"] = trueRange(high, low, close);
    // 13) ATR
    outPan["atr_$atrLen"] = atr(high, low, close, atrLen);

    // 14) ADX (+DI, -DI, ADX)
    final adx = adxIndicator(high, low, close, adxLen);
    outPan["+di"] = adx.plusDi;
    outPan["-di"] = adx.minusDi;
    outPan["adx_$adxLen"] = adx.adx;

    // 15) CCI
    outPan["cci_$cciLen"] = cci(high, low, close, cciLen);

    // 16) ROC
    outPan["roc_12"] = roc(close, 12);
    // 17) Momentum
    outPan["mom_10"] = momentum(close, 10);

    // 18) Williams %R
    outPan["williamsr_14"] = williamsR(high, low, close, 14);

    // 19) Bollinger Bands
    final bb = bollingerBands(close, bbLen, bbK);
    outOver["bb_up"] = bb.upper;
    outOver["bb_mid"] = bb.middle;
    outOver["bb_lo"] = bb.lower;

    // 20) Keltner Channels
    final kc = keltnerChannels(high, low, close, kcLen, kcK);
    outOver["kc_up"] = kc.upper;
    outOver["kc_mid"] = kc.middle;
    outOver["kc_lo"] = kc.lower;

    // 21) Donchian Channels
    final dc = donchianChannels(high, low, donLen);
    outOver["don_up"] = dc.upper;
    outOver["don_mid"] = dc.middle;
    outOver["don_lo"] = dc.lower;

    // 22) Ichimoku (group)
    final ichi = ichimoku(high, low, close, ichimokuTenkan, ichimokuKijun, ichimokuSenkouB);
    outGrp["ichimoku"] = {"tenkan": ichi.tenkan, "kijun": ichi.kijun, "senkou_a": ichi.senkouA, "senkou_b": ichi.senkouB, "chikou": ichi.chikou};

    // 23) Parabolic SAR
    outOver["sar"] = parabolicSar(high, low, sarStep, sarMax);

    // 24) Supertrend (line + direction)
    final stp = supertrend(high, low, close, supertrendAtr, supertrendMult);
    outOver["supertrend"] = stp.line;
    outPan["supertrend_dir"] = stp.dir; // +1 / -1 (as double)

    // 25) Awesome Oscillator (AO)
    outPan["ao"] = awesomeOscillator(high, low);

    // 26) Accelerator Oscillator (AC)
    outPan["ac"] = acceleratorOscillator(high, low);

    // 27) TRIX
    outPan["trix_$trixLen"] = trix(close, trixLen);

    // 28) Fisher Transform
    outPan["fisher_$fisherLen"] = fisherTransform(high, low, fisherLen);

    // 29) VWAP (needs volume)
    outOver["vwap"] = vwap(high, low, close, vol);

    // 30) OBV (needs volume)
    outPan["obv"] = obv(close, vol);

    // 31) Accumulation/Distribution (AD) (needs volume)
    outPan["ad"] = accumulationDistribution(high, low, close, vol);

    // 32) Chaikin Money Flow (CMF) (needs volume)
    outPan["cmf_$cmfLen"] = chaikinMoneyFlow(high, low, close, vol, cmfLen);

    // 33) Money Flow Index (MFI) (needs volume)
    outPan["mfi_$mfiLen"] = moneyFlowIndex(high, low, close, vol, mfiLen);

    // 34) Typical Price
    outPan["typical_price"] = typicalPrice(high, low, close);

    // 35) Median Price
    outPan["median_price"] = medianPrice(high, low);

    return IndicatorPack(overlays: outOver, panels: outPan, groups: outGrp);
  }

  // ===========================================================
  //  BASIC UTILITIES
  // ===========================================================

  static List<double?> sma(List<double> src, int len) {
    final out = List<double?>.filled(src.length, null);
    if (len <= 0) return out;
    double sum = 0;
    for (int i = 0; i < src.length; i++) {
      sum += src[i];
      if (i >= len) sum -= src[i - len];
      if (i >= len - 1) out[i] = sum / len;
    }
    return out;
  }

  static List<double?> ema(List<double> src, int len) {
    final out = List<double?>.filled(src.length, null);
    if (len <= 0 || src.isEmpty) return out;
    final a = 2.0 / (len + 1.0);

    double sum = 0;
    for (int i = 0; i < src.length; i++) {
      sum += src[i];
      if (i == len - 1) {
        double prev = sum / len; // init SMA
        out[i] = prev;
        for (int j = i + 1; j < src.length; j++) {
          final cur = a * src[j] + (1 - a) * prev;
          out[j] = cur;
          prev = cur;
        }
        break;
      }
    }
    return out;
  }

  static List<double?> rma(List<double> src, int len) {
    final out = List<double?>.filled(src.length, null);
    if (len <= 0 || src.isEmpty) return out;

    double sum = 0;
    for (int i = 0; i < src.length; i++) {
      sum += src[i];
      if (i == len - 1) {
        double prev = sum / len;
        out[i] = prev;
        for (int j = i + 1; j < src.length; j++) {
          final cur = (prev * (len - 1) + src[j]) / len;
          out[j] = cur;
          prev = cur;
        }
        break;
      }
    }
    return out;
  }

  static List<double?> wma(List<double> src, int len) {
    final out = List<double?>.filled(src.length, null);
    if (len <= 0) return out;
    final wSum = len * (len + 1) / 2;
    for (int i = len - 1; i < src.length; i++) {
      double acc = 0;
      int w = 1;
      for (int j = i - len + 1; j <= i; j++) {
        acc += src[j] * w;
        w++;
      }
      out[i] = acc / wSum;
    }
    return out;
  }

  static List<double?> dema(List<double> src, int len) {
    final e1 = ema(src, len);
    final e1v = _toNonNullList(e1);
    final e2 = ema(e1v, len);

    final out = List<double?>.filled(src.length, null);
    for (int i = 0; i < src.length; i++) {
      if (e1[i] == null || e2[i] == null) continue;
      out[i] = 2 * e1[i]! - e2[i]!;
    }
    return out;
  }

  static List<double?> tema(List<double> src, int len) {
    final e1 = ema(src, len);
    final e1v = _toNonNullList(e1);
    final e2 = ema(e1v, len);
    final e2v = _toNonNullList(e2);
    final e3 = ema(e2v, len);

    final out = List<double?>.filled(src.length, null);
    for (int i = 0; i < src.length; i++) {
      if (e1[i] == null || e2[i] == null || e3[i] == null) continue;
      out[i] = 3 * e1[i]! - 3 * e2[i]! + e3[i]!;
    }
    return out;
  }

  static List<double?> hma(List<double> src, int len) {
    if (len <= 1) return src.map((e) => e as double?).toList();
    final half = max(1, (len / 2).floor());
    final sqrtLen = max(1, sqrt(len).floor());

    final w1 = wma(src, half);
    final w2 = wma(src, len);

    final diff = List<double>.filled(src.length, 0);
    for (int i = 0; i < src.length; i++) {
      final a = w1[i];
      final b = w2[i];
      if (a == null || b == null) {
        diff[i] = src[i];
      } else {
        diff[i] = 2 * a - b;
      }
    }
    return wma(diff, sqrtLen);
  }

  static List<double?> roc(List<double> src, int len) {
    final out = List<double?>.filled(src.length, null);
    if (len <= 0) return out;
    for (int i = len; i < src.length; i++) {
      final prev = src[i - len];
      if (prev == 0) continue;
      out[i] = ((src[i] - prev) / prev) * 100.0;
    }
    return out;
  }

  static List<double?> momentum(List<double> src, int len) {
    final out = List<double?>.filled(src.length, null);
    if (len <= 0) return out;
    for (int i = len; i < src.length; i++) {
      out[i] = src[i] - src[i - len];
    }
    return out;
  }

  static List<double?> typicalPrice(List<double> h, List<double> l, List<double> c) {
    final out = List<double?>.filled(c.length, null);
    for (int i = 0; i < c.length; i++) {
      out[i] = (h[i] + l[i] + c[i]) / 3.0;
    }
    return out;
  }

  static List<double?> medianPrice(List<double> h, List<double> l) {
    final out = List<double?>.filled(h.length, null);
    for (int i = 0; i < h.length; i++) {
      out[i] = (h[i] + l[i]) / 2.0;
    }
    return out;
  }

  // ===========================================================
  // RSI / STOCH / STOCHRSI
  // ===========================================================

  static List<double?> rsiWilder(List<double> closes, int len) {
    final out = List<double?>.filled(closes.length, null);
    if (closes.length < len + 1) return out;

    final gains = List<double>.filled(closes.length, 0);
    final losses = List<double>.filled(closes.length, 0);

    for (int i = 1; i < closes.length; i++) {
      final ch = closes[i] - closes[i - 1];
      gains[i] = ch > 0 ? ch : 0;
      losses[i] = ch < 0 ? -ch : 0;
    }

    final avgGain = rma(gains, len);
    final avgLoss = rma(losses, len);

    for (int i = 0; i < closes.length; i++) {
      final g = avgGain[i];
      final l = avgLoss[i];
      if (g == null || l == null) continue;

      if (l == 0) {
        out[i] = 100;
      } else {
        final rs = g / l;
        out[i] = 100 - (100 / (1 + rs));
      }
    }
    return out;
  }

  static _StochResult stochastic(List<double> high, List<double> low, List<double> close, int kLen, int smoothK, int smoothD) {
    final rawK = List<double?>.filled(close.length, null);
    for (int i = kLen - 1; i < close.length; i++) {
      double hh = high[i];
      double ll = low[i];
      for (int j = i - kLen + 1; j <= i; j++) {
        hh = max(hh, high[j]);
        ll = min(ll, low[j]);
      }
      final den = (hh - ll);
      if (den == 0) {
        rawK[i] = 0;
      } else {
        rawK[i] = ((close[i] - ll) / den) * 100.0;
      }
    }

    final kSm = sma(_toNonNullList(rawK), smoothK);
    final dSm = sma(_toNonNullList(kSm), smoothD);

    return _StochResult(k: kSm, d: dSm);
  }

  static _StochResult stochRsi(List<double> close, int rsiLen, int stochLen, int smoothK, int smoothD) {
    final rsi = rsiWilder(close, rsiLen);
    final rsiV = _toNonNullList(rsi);

    final rawK = List<double?>.filled(close.length, null);
    for (int i = stochLen - 1; i < rsiV.length; i++) {
      double hh = rsiV[i];
      double ll = rsiV[i];
      for (int j = i - stochLen + 1; j <= i; j++) {
        hh = max(hh, rsiV[j]);
        ll = min(ll, rsiV[j]);
      }
      final den = (hh - ll);
      if (den == 0) {
        rawK[i] = 0;
      } else {
        rawK[i] = ((rsiV[i] - ll) / den) * 100.0;
      }
    }

    final kSm = sma(_toNonNullList(rawK), smoothK);
    final dSm = sma(_toNonNullList(kSm), smoothD);

    return _StochResult(k: kSm, d: dSm);
  }

  // ===========================================================
  // MACD
  // ===========================================================

  static _MacdResult macdLine(List<double> close, int fast, int slow, int signal) {
    final ef = ema(close, fast);
    final es = ema(close, slow);

    final macd = List<double?>.filled(close.length, null);
    for (int i = 0; i < close.length; i++) {
      if (ef[i] == null || es[i] == null) continue;
      macd[i] = ef[i]! - es[i]!;
    }

    final sig = ema(_toNonNullList(macd), signal);

    final hist = List<double?>.filled(close.length, null);
    for (int i = 0; i < close.length; i++) {
      if (macd[i] == null || sig[i] == null) continue;
      hist[i] = macd[i]! - sig[i]!;
    }

    return _MacdResult(macd: macd, signal: sig, hist: hist);
  }

  // ===========================================================
  // ATR / TR
  // ===========================================================

  static List<double?> trueRange(List<double> high, List<double> low, List<double> close) {
    final out = List<double?>.filled(close.length, null);
    for (int i = 0; i < close.length; i++) {
      if (i == 0) {
        out[i] = high[i] - low[i];
      } else {
        final tr1 = high[i] - low[i];
        final tr2 = (high[i] - close[i - 1]).abs();
        final tr3 = (low[i] - close[i - 1]).abs();
        out[i] = max(tr1, max(tr2, tr3));
      }
    }
    return out;
  }

  static List<double?> atr(List<double> high, List<double> low, List<double> close, int len) {
    final tr = trueRange(high, low, close);
    final trV = _toNonNullList(tr);
    return rma(trV, len);
  }

  // ===========================================================
  // ADX
  // ===========================================================

  static _AdxResult adxIndicator(List<double> high, List<double> low, List<double> close, int len) {
    final n = close.length;
    final plusDm = List<double>.filled(n, 0);
    final minusDm = List<double>.filled(n, 0);

    for (int i = 1; i < n; i++) {
      final upMove = high[i] - high[i - 1];
      final downMove = low[i - 1] - low[i];
      plusDm[i] = (upMove > downMove && upMove > 0) ? upMove : 0;
      minusDm[i] = (downMove > upMove && downMove > 0) ? downMove : 0;
    }

    final tr = trueRange(high, low, close);
    final atrV = rma(_toNonNullList(tr), len);

    final plusDi = List<double?>.filled(n, null);
    final minusDi = List<double?>.filled(n, null);

    final smPlusDm = rma(plusDm, len);
    final smMinusDm = rma(minusDm, len);

    for (int i = 0; i < n; i++) {
      if (atrV[i] == null || atrV[i] == 0) continue;
      final a = atrV[i]!;
      final p = smPlusDm[i];
      final m = smMinusDm[i];
      if (p == null || m == null) continue;
      plusDi[i] = 100.0 * (p / a);
      minusDi[i] = 100.0 * (m / a);
    }

    final dx = List<double?>.filled(n, null);
    for (int i = 0; i < n; i++) {
      final p = plusDi[i];
      final m = minusDi[i];
      if (p == null || m == null) continue;
      final den = (p + m);
      if (den == 0) continue;
      dx[i] = 100.0 * ((p - m).abs() / den);
    }

    final adx = rma(_toNonNullList(dx), len);

    return _AdxResult(plusDi: plusDi, minusDi: minusDi, adx: adx);
  }

  // ===========================================================
  // CCI
  // ===========================================================

  static List<double?> cci(List<double> high, List<double> low, List<double> close, int len) {
    final tp = List<double>.filled(close.length, 0);
    for (int i = 0; i < close.length; i++) {
      tp[i] = (high[i] + low[i] + close[i]) / 3.0;
    }

    final smaTp = sma(tp, len);
    final out = List<double?>.filled(close.length, null);

    for (int i = len - 1; i < close.length; i++) {
      final m = smaTp[i];
      if (m == null) continue;

      double md = 0;
      for (int j = i - len + 1; j <= i; j++) {
        md += (tp[j] - m).abs();
      }
      md /= len;
      if (md == 0) continue;

      out[i] = (tp[i] - m) / (0.015 * md);
    }
    return out;
  }

  // ===========================================================
  // Williams %R
  // ===========================================================

  static List<double?> williamsR(List<double> high, List<double> low, List<double> close, int len) {
    final out = List<double?>.filled(close.length, null);
    for (int i = len - 1; i < close.length; i++) {
      double hh = high[i];
      double ll = low[i];
      for (int j = i - len + 1; j <= i; j++) {
        hh = max(hh, high[j]);
        ll = min(ll, low[j]);
      }
      final den = (hh - ll);
      if (den == 0) continue;
      out[i] = -100.0 * ((hh - close[i]) / den);
    }
    return out;
  }

  // ===========================================================
  // Bollinger Bands
  // ===========================================================

  static _BandResult bollingerBands(List<double> close, int len, double k) {
    final mid = sma(close, len);
    final sd = rollingStdDev(close, len);

    final up = List<double?>.filled(close.length, null);
    final lo = List<double?>.filled(close.length, null);

    for (int i = 0; i < close.length; i++) {
      final m = mid[i];
      final s = sd[i];
      if (m == null || s == null) continue;
      up[i] = m + k * s;
      lo[i] = m - k * s;
    }
    return _BandResult(upper: up, middle: mid, lower: lo);
  }

  static List<double?> rollingStdDev(List<double> src, int len) {
    final out = List<double?>.filled(src.length, null);
    if (len <= 1) return out;

    for (int i = len - 1; i < src.length; i++) {
      final start = i - len + 1;
      double mean = 0;
      for (int j = start; j <= i; j++) mean += src[j];
      mean /= len;

      double varSum = 0;
      for (int j = start; j <= i; j++) {
        final d = src[j] - mean;
        varSum += d * d;
      }
      out[i] = sqrt(varSum / len);
    }
    return out;
  }

  // ===========================================================
  // Keltner Channels (EMA(mid) + ATR*k)
  // ===========================================================

  static _BandResult keltnerChannels(List<double> high, List<double> low, List<double> close, int len, double k) {
    final mid = ema(close, len);
    final atrv = atr(high, low, close, len);
    final up = List<double?>.filled(close.length, null);
    final lo = List<double?>.filled(close.length, null);

    for (int i = 0; i < close.length; i++) {
      if (mid[i] == null || atrv[i] == null) continue;
      up[i] = mid[i]! + k * atrv[i]!;
      lo[i] = mid[i]! - k * atrv[i]!;
    }
    return _BandResult(upper: up, middle: mid, lower: lo);
  }

  // ===========================================================
  // Donchian Channels
  // ===========================================================

  static _BandResult donchianChannels(List<double> high, List<double> low, int len) {
    final up = List<double?>.filled(high.length, null);
    final lo = List<double?>.filled(high.length, null);
    final mid = List<double?>.filled(high.length, null);

    for (int i = len - 1; i < high.length; i++) {
      double hh = high[i];
      double ll = low[i];
      for (int j = i - len + 1; j <= i; j++) {
        hh = max(hh, high[j]);
        ll = min(ll, low[j]);
      }
      up[i] = hh;
      lo[i] = ll;
      mid[i] = (hh + ll) / 2.0;
    }
    return _BandResult(upper: up, middle: mid, lower: lo);
  }

  // ===========================================================
  // Ichimoku
  // ===========================================================

  static _IchimokuResult ichimoku(List<double> high, List<double> low, List<double> close, int tenkanLen, int kijunLen, int senkouBLen) {
    List<double?> midHL(int len) {
      final out = List<double?>.filled(close.length, null);
      for (int i = len - 1; i < close.length; i++) {
        double hh = high[i];
        double ll = low[i];
        for (int j = i - len + 1; j <= i; j++) {
          hh = max(hh, high[j]);
          ll = min(ll, low[j]);
        }
        out[i] = (hh + ll) / 2.0;
      }
      return out;
    }

    final tenkan = midHL(tenkanLen);
    final kijun = midHL(kijunLen);
    final senkouBBase = midHL(senkouBLen);

    // Senkou A = (tenkan + kijun)/2 shifted forward kijunLen
    final senkouA = List<double?>.filled(close.length, null);
    for (int i = 0; i < close.length; i++) {
      if (tenkan[i] == null || kijun[i] == null) continue;
      final v = (tenkan[i]! + kijun[i]!) / 2.0;
      final idx = i + kijunLen;
      if (idx >= 0 && idx < close.length) senkouA[idx] = v;
    }

    // Senkou B shifted forward kijunLen
    final senkouB = List<double?>.filled(close.length, null);
    for (int i = 0; i < close.length; i++) {
      final v = senkouBBase[i];
      if (v == null) continue;
      final idx = i + kijunLen;
      if (idx >= 0 && idx < close.length) senkouB[idx] = v;
    }

    // Chikou = close shifted backward kijunLen
    final chikou = List<double?>.filled(close.length, null);
    for (int i = 0; i < close.length; i++) {
      final idx = i - kijunLen;
      if (idx >= 0 && idx < close.length) chikou[idx] = close[i];
    }

    return _IchimokuResult(tenkan: tenkan, kijun: kijun, senkouA: senkouA, senkouB: senkouB, chikou: chikou);
  }

  // ===========================================================
  // Parabolic SAR
  // ===========================================================

  static List<double?> parabolicSar(List<double> high, List<double> low, double step, double maxStep) {
    final n = high.length;
    final out = List<double?>.filled(n, null);
    if (n < 2) return out;

    bool uptrend = true;
    double af = step;
    double ep = high[0];
    double sar = low[0];

    out[0] = sar;

    for (int i = 1; i < n; i++) {
      sar = sar + af * (ep - sar);

      if (uptrend) {
        sar = min(sar, low[i - 1]);
        if (i >= 2) sar = min(sar, low[i - 2]);

        if (low[i] < sar) {
          uptrend = false;
          sar = ep;
          ep = low[i];
          af = step;
        } else {
          if (high[i] > ep) {
            ep = high[i];
            af = min(maxStep, af + step);
          }
        }
      } else {
        sar = max(sar, high[i - 1]);
        if (i >= 2) sar = max(sar, high[i - 2]);

        if (high[i] > sar) {
          uptrend = true;
          sar = ep;
          ep = high[i];
          af = step;
        } else {
          if (low[i] < ep) {
            ep = low[i];
            af = min(maxStep, af + step);
          }
        }
      }

      out[i] = sar;
    }

    return out;
  }

  // ===========================================================
  // Supertrend
  // ===========================================================

  static _SupertrendResult supertrend(List<double> high, List<double> low, List<double> close, int atrLen, double mult) {
    final n = close.length;
    final atrv = atr(high, low, close, atrLen);

    final hl2 = List<double>.generate(n, (i) => (high[i] + low[i]) / 2.0);
    final upperBand = List<double?>.filled(n, null);
    final lowerBand = List<double?>.filled(n, null);

    for (int i = 0; i < n; i++) {
      if (atrv[i] == null) continue;
      upperBand[i] = hl2[i] + mult * atrv[i]!;
      lowerBand[i] = hl2[i] - mult * atrv[i]!;
    }

    final finalUpper = List<double?>.filled(n, null);
    final finalLower = List<double?>.filled(n, null);

    for (int i = 0; i < n; i++) {
      if (i == 0) {
        finalUpper[i] = upperBand[i];
        finalLower[i] = lowerBand[i];
      } else {
        finalUpper[i] = (upperBand[i] != null && finalUpper[i - 1] != null && close[i - 1] > finalUpper[i - 1]!) ? upperBand[i] : min(upperBand[i] ?? double.infinity, finalUpper[i - 1] ?? double.infinity);

        finalLower[i] = (lowerBand[i] != null && finalLower[i - 1] != null && close[i - 1] < finalLower[i - 1]!) ? lowerBand[i] : max(lowerBand[i] ?? -double.infinity, finalLower[i - 1] ?? -double.infinity);
      }
    }

    final stLine = List<double?>.filled(n, null);
    final dir = List<double?>.filled(n, null);

    for (int i = 0; i < n; i++) {
      if (i == 0) {
        stLine[i] = finalUpper[i];
        dir[i] = 1;
      } else {
        final prev = stLine[i - 1];
        final fu = finalUpper[i];
        final fl = finalLower[i];
        if (prev == null || fu == null || fl == null) continue;

        if (prev == finalUpper[i - 1] && close[i] <= fu) {
          stLine[i] = fu;
          dir[i] = -1;
        } else if (prev == finalUpper[i - 1] && close[i] > fu) {
          stLine[i] = fl;
          dir[i] = 1;
        } else if (prev == finalLower[i - 1] && close[i] >= fl) {
          stLine[i] = fl;
          dir[i] = 1;
        } else if (prev == finalLower[i - 1] && close[i] < fl) {
          stLine[i] = fu;
          dir[i] = -1;
        } else {
          // fallback
          stLine[i] = close[i] >= fl ? fl : fu;
          dir[i] = close[i] >= fl ? 1 : -1;
        }
      }
    }

    return _SupertrendResult(line: stLine, dir: dir);
  }

  // ===========================================================
  // AO / AC
  // ===========================================================

  static List<double?> awesomeOscillator(List<double> high, List<double> low) {
    final med = List<double>.generate(high.length, (i) => (high[i] + low[i]) / 2.0);
    final sma5 = sma(med, 5);
    final sma34 = sma(med, 34);
    final out = List<double?>.filled(high.length, null);
    for (int i = 0; i < high.length; i++) {
      if (sma5[i] == null || sma34[i] == null) continue;
      out[i] = sma5[i]! - sma34[i]!;
    }
    return out;
  }

  static List<double?> acceleratorOscillator(List<double> high, List<double> low) {
    final ao = awesomeOscillator(high, low);
    final aoV = _toNonNullList(ao);
    final sma5ao = sma(aoV, 5);

    final out = List<double?>.filled(high.length, null);
    for (int i = 0; i < high.length; i++) {
      if (ao[i] == null || sma5ao[i] == null) continue;
      out[i] = ao[i]! - sma5ao[i]!;
    }
    return out;
  }

  // ===========================================================
  // TRIX
  // ===========================================================

  static List<double?> trix(List<double> close, int len) {
    final e1 = ema(close, len);
    final e2 = ema(_toNonNullList(e1), len);
    final e3 = ema(_toNonNullList(e2), len);

    final out = List<double?>.filled(close.length, null);
    for (int i = 1; i < close.length; i++) {
      if (e3[i] == null || e3[i - 1] == null) continue;
      if (e3[i - 1] == 0) continue;
      out[i] = ((e3[i]! - e3[i - 1]!) / e3[i - 1]!) * 100.0;
    }
    return out;
  }

  // ===========================================================
  // Fisher Transform
  // ===========================================================

  static List<double?> fisherTransform(List<double> high, List<double> low, int len) {
    final n = high.length;
    final out = List<double?>.filled(n, null);
    double prevValue = 0;
    double prevFish = 0;

    for (int i = 0; i < n; i++) {
      if (i < len - 1) continue;

      double hh = high[i];
      double ll = low[i];
      for (int j = i - len + 1; j <= i; j++) {
        hh = max(hh, high[j]);
        ll = min(ll, low[j]);
      }

      final price = (high[i] + low[i]) / 2.0;
      final den = (hh - ll);
      double x = den == 0 ? 0 : (2 * ((price - ll) / den) - 1);
      // smoothing (classic)
      x = 0.33 * x + 0.67 * prevValue;
      prevValue = x;

      x = x.clamp(-0.999, 0.999);
      final fish = 0.5 * log((1 + x) / (1 - x)) + 0.5 * prevFish;
      prevFish = fish;

      out[i] = fish;
    }
    return out;
  }

  // ===========================================================
  // VOLUME BASED: VWAP / OBV / AD / CMF / MFI
  // ===========================================================

  static List<double?> vwap(List<double> high, List<double> low, List<double> close, List<double?> volume) {
    final out = List<double?>.filled(close.length, null);
    double cumPV = 0;
    double cumV = 0;

    for (int i = 0; i < close.length; i++) {
      final v = volume[i];
      if (v == null) continue;
      final tp = (high[i] + low[i] + close[i]) / 3.0;
      cumPV += tp * v;
      cumV += v;
      if (cumV == 0) continue;
      out[i] = cumPV / cumV;
    }
    return out;
  }

  static List<double?> obv(List<double> close, List<double?> volume) {
    final out = List<double?>.filled(close.length, null);
    if (close.isEmpty) return out;

    double cur = 0;
    out[0] = 0;

    for (int i = 1; i < close.length; i++) {
      final v = volume[i];
      if (v == null) continue;

      if (close[i] > close[i - 1])
        cur += v;
      else if (close[i] < close[i - 1])
        cur -= v;

      out[i] = cur;
    }
    return out;
  }

  static List<double?> accumulationDistribution(List<double> high, List<double> low, List<double> close, List<double?> volume) {
    final out = List<double?>.filled(close.length, null);
    double ad = 0;

    for (int i = 0; i < close.length; i++) {
      final v = volume[i];
      if (v == null) continue;
      final den = (high[i] - low[i]);
      if (den == 0) continue;
      final mfm = ((close[i] - low[i]) - (high[i] - close[i])) / den; // Money Flow Multiplier
      final mfv = mfm * v;
      ad += mfv;
      out[i] = ad;
    }
    return out;
  }

  static List<double?> chaikinMoneyFlow(List<double> high, List<double> low, List<double> close, List<double?> volume, int len) {
    final out = List<double?>.filled(close.length, null);
    if (len <= 0) return out;

    final mfv = List<double?>.filled(close.length, null);

    for (int i = 0; i < close.length; i++) {
      final v = volume[i];
      if (v == null) continue;
      final den = (high[i] - low[i]);
      if (den == 0) {
        mfv[i] = 0;
      } else {
        final mfm = ((close[i] - low[i]) - (high[i] - close[i])) / den;
        mfv[i] = mfm * v;
      }
    }

    for (int i = len - 1; i < close.length; i++) {
      double sumMfv = 0;
      double sumVol = 0;
      bool ok = true;

      for (int j = i - len + 1; j <= i; j++) {
        final v = volume[j];
        final m = mfv[j];
        if (v == null || m == null) {
          ok = false;
          break;
        }
        sumMfv += m;
        sumVol += v;
      }

      if (!ok || sumVol == 0) continue;
      out[i] = sumMfv / sumVol;
    }

    return out;
  }

  static List<double?> moneyFlowIndex(List<double> high, List<double> low, List<double> close, List<double?> volume, int len) {
    final out = List<double?>.filled(close.length, null);
    if (close.length < len + 1) return out;

    final tp = List<double>.generate(close.length, (i) => (high[i] + low[i] + close[i]) / 3.0);

    final posMF = List<double>.filled(close.length, 0);
    final negMF = List<double>.filled(close.length, 0);

    for (int i = 1; i < close.length; i++) {
      final v = volume[i];
      if (v == null) continue;
      final rawMF = tp[i] * v;
      if (tp[i] > tp[i - 1])
        posMF[i] = rawMF;
      else if (tp[i] < tp[i - 1])
        negMF[i] = rawMF;
    }

    for (int i = len; i < close.length; i++) {
      double p = 0, m = 0;
      bool ok = true;

      for (int j = i - len + 1; j <= i; j++) {
        // if volume missing => unsafe
        if (volume[j] == null) {
          ok = false;
          break;
        }
        p += posMF[j];
        m += negMF[j];
      }
      if (!ok) continue;

      if (m == 0) {
        out[i] = 100;
      } else {
        final mr = p / m;
        out[i] = 100 - (100 / (1 + mr));
      }
    }

    return out;
  }

  // ===========================================================
  // HELPERS
  // ===========================================================

  static List<double> _toNonNullList(List<double?> src) {
    // keep indices aligned: replace null with last known or 0
    final out = List<double>.filled(src.length, 0);
    double last = 0;
    for (int i = 0; i < src.length; i++) {
      final v = src[i];
      if (v == null) {
        out[i] = last;
      } else {
        last = v;
        out[i] = v;
      }
    }
    return out;
  }
}

// =========================
// Small result models
// =========================

class _BandResult {
  final List<double?> upper;
  final List<double?> middle;
  final List<double?> lower;
  _BandResult({required this.upper, required this.middle, required this.lower});
}

class _StochResult {
  final List<double?> k;
  final List<double?> d;
  _StochResult({required this.k, required this.d});
}

class _MacdResult {
  final List<double?> macd;
  final List<double?> signal;
  final List<double?> hist;
  _MacdResult({required this.macd, required this.signal, required this.hist});
}

class _AdxResult {
  final List<double?> plusDi;
  final List<double?> minusDi;
  final List<double?> adx;
  _AdxResult({required this.plusDi, required this.minusDi, required this.adx});
}

class _IchimokuResult {
  final List<double?> tenkan;
  final List<double?> kijun;
  final List<double?> senkouA;
  final List<double?> senkouB;
  final List<double?> chikou;
  _IchimokuResult({required this.tenkan, required this.kijun, required this.senkouA, required this.senkouB, required this.chikou});
}

class _SupertrendResult {
  final List<double?> line;
  final List<double?> dir;
  _SupertrendResult({required this.line, required this.dir});
}
