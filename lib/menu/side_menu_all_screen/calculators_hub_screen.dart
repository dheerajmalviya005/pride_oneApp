// lib/screens/calculators/calculators_hub_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/colors.dart';
import '../../widgets/app_scaffold.dart';

class CalculatorsHubScreen extends StatefulWidget {
  const CalculatorsHubScreen({super.key});

  @override
  State<CalculatorsHubScreen> createState() => _CalculatorsHubScreenState();
}

class _CalculatorsHubScreenState extends State<CalculatorsHubScreen> {
  int _tab = 0;

  // SIP inputs
  final _sipMonthly = TextEditingController(text: "5000");
  final _sipYears = TextEditingController(text: "10");
  final _sipRate = TextEditingController(text: "12");

  // Share Market inputs (Simple P/L)
  final _qty = TextEditingController(text: "10");
  final _buy = TextEditingController(text: "100");
  final _sell = TextEditingController(text: "120");

  // Finance inputs (Loan EMI)
  final _loan = TextEditingController(text: "500000");
  final _loanRate = TextEditingController(text: "11");
  final _loanYears = TextEditingController(text: "5");

  // General inputs (Percent / GST)
  final _percentBase = TextEditingController(text: "1000");
  final _percentRate = TextEditingController(text: "18");

  @override
  void dispose() {
    _sipMonthly.dispose();
    _sipYears.dispose();
    _sipRate.dispose();
    _qty.dispose();
    _buy.dispose();
    _sell.dispose();
    _loan.dispose();
    _loanRate.dispose();
    _loanYears.dispose();
    _percentBase.dispose();
    _percentRate.dispose();
    super.dispose();
  }

  double _num(TextEditingController c) {
    final s = c.text.trim().replaceAll(",", "");
    return double.tryParse(s) ?? 0.0;
  }
@override
void initState() {
  super.initState();

  final controllers = [
    _sipMonthly,
    _sipYears,
    _sipRate,
    _qty,
    _buy,
    _sell,
    _loan,
    _loanRate,
    _loanYears,
    _percentBase,
    _percentRate,
  ];

  for (final c in controllers) {
    c.addListener(_rebuild);
  }
}

void _rebuild() {
  if (mounted) setState(() {});
}
  // ------------------ SIP CALC ------------------
  _SipResult _calcSip() {
    final pmt = _num(_sipMonthly);
    final years = _num(_sipYears);
    final rate = _num(_sipRate);

    final n = (years * 12).round();
    final r = (rate / 100) / 12;

    if (pmt <= 0 || n <= 0 || r <= 0) {
      return const _SipResult(invested: 0, total: 0, gain: 0);
    }

    // FV = P * [((1+r)^n - 1)/r] * (1+r)
    final fv = pmt * ((pow(1 + r, n) - 1) / r) * (1 + r);
    final invested = pmt * n;
    final gain = fv - invested;

    return _SipResult(invested: invested, total: fv, gain: gain);
  }

  // ------------------ SHARE P/L ------------------
  _PlResult _calcPL() {
    final qty = _num(_qty);
    final buy = _num(_buy);
    final sell = _num(_sell);

    final invested = qty * buy;
    final proceeds = qty * sell;
    final profit = proceeds - invested;
    final pct = invested == 0 ? 0.0 : (profit / invested) * 100.0;

    return _PlResult(
      invested: invested,
      proceeds: proceeds,
      profit: profit,
      pct: pct,
    );
  }

  // ------------------ LOAN EMI ------------------
  _EmiResult _calcEmi() {
    final principal = _num(_loan);
    final years = _num(_loanYears);
    final rate = _num(_loanRate);

    final n = (years * 12).round();
    final r = (rate / 100) / 12;

    if (principal <= 0 || n <= 0 || r <= 0) {
      return const _EmiResult(emi: 0, totalPay: 0, interest: 0);
    }

    // EMI = P*r*(1+r)^n / [(1+r)^n - 1]
    final powv = pow(1 + r, n);
    final emi = principal * r * powv / (powv - 1);
    final totalPay = emi * n;
    final interest = totalPay - principal;

    return _EmiResult(emi: emi, totalPay: totalPay, interest: interest);
  }

  // ------------------ PERCENT/GST ------------------
  _PercentResult _calcPercent() {
    final base = _num(_percentBase);
    final rate = _num(_percentRate);

    final value = base * (rate / 100);
    final total = base + value;

    return _PercentResult(base: base, rate: rate, add: value, total: total);
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final bool isWeb = w >= 900;
    final double sidePad = isWeb ? 18 : 14;

    return AppScaffold(
      title: "Calculators",
      menuKey: "calculator",
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(sidePad, 12, sidePad, 22),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWeb ? 820 : double.infinity,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TopTabs(
                    index: _tab,
                    onChange: (i) => setState(() => _tab = i),
                  ),
                  const SizedBox(height: 12),

                  if (_tab == 0)
  _SipCard(
    monthly: _sipMonthly,
    years: _sipYears,
    rate: _sipRate,
    result: _calcSip(),
  ),

                  if (_tab == 1)
                    _ShareCard(
                      qty: _qty,
                      buy: _buy,
                      sell: _sell,
                      result: _calcPL(),
                    ),

                  if (_tab == 2)
                    _EmiCard(
                      loan: _loan,
                      rate: _loanRate,
                      years: _loanYears,
                      result: _calcEmi(),
                    ),

                  if (_tab == 3)
                    _PercentCard(
                      base: _percentBase,
                      rate: _percentRate,
                      result: _calcPercent(),
                    ),

                  const SizedBox(height: 16),

                  _InfoStrip(
                    leftTitle: "Tip",
                    leftValue: "Values update live as you type.",
                    rightTitle: "Note",
                    rightValue: "Use SIP + EMI for planning.",
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopTabs extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChange;

  const _TopTabs({required this.index, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final bg = isDark ? AppColors.darkCard : const Color(0xFFFFF4D9);
    final active = const Color(0xFFFFB718);
    final inactive = isDark ? Colors.white70 : const Color(0xFF777777);

    Widget tab({
      required int i,
      required IconData icon,
      required String label,
    }) {
      final isOn = index == i;
      return Expanded(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onChange(i),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isOn ? active : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 18, color: isOn ? Colors.white : inactive),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: isOn ? Colors.white : inactive,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          tab(i: 0, icon: AppIcons.featherTrendingUp, label: "SIP"),
          tab(i: 1, icon: AppIcons.featherBarChart2, label: "Share P/L"),
          tab(i: 2, icon: AppIcons.featherCopy, label: "EMI"),
          tab(i: 3, icon: AppIcons.featherBarChart2, label: "Percent"),
        ],
      ),
    );
  }
}

// ===========================================================
// SIP
// ===========================================================

class _SipCard extends StatelessWidget {
  final TextEditingController monthly;
  final TextEditingController years;
  final TextEditingController rate;
  final _SipResult result;

  const _SipCard({
    required this.monthly,
    required this.years,
    required this.rate,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final invested = result.invested;
    final gain = result.gain;
    final total = result.total;

    final data = <_ChartSlice>[
      _ChartSlice("Invested", invested),
      _ChartSlice("Gain", max(0, gain)),
    ];

    return _CalcCardShell(
      title: "SIP Calculator",
      subtitle: "Monthly investment growth (compound).",
      icon: AppIcons.featherTrendingUp,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _Field(label: "Monthly (₹)", controller: monthly),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Field(label: "Years", controller: years),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _Field(label: "Expected Return (% p.a.)", controller: rate),
          const SizedBox(height: 14),
          _ChartWithStats(
            title: "Breakdown",
            slices: data,
            footerRows: [
              _KV("Invested", _money(invested)),
              _KV("Estimated Gain", _money(gain)),
              _KV("Total Value", _money(total), bold: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _SipResult {
  final double invested;
  final double total;
  final double gain;
  const _SipResult({
    required this.invested,
    required this.total,
    required this.gain,
  });
}

// ===========================================================
// SHARE P/L
// ===========================================================

class _ShareCard extends StatelessWidget {
  final TextEditingController qty;
  final TextEditingController buy;
  final TextEditingController sell;
  final _PlResult result;

  const _ShareCard({
    required this.qty,
    required this.buy,
    required this.sell,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final invested = result.invested;
    final proceeds = result.proceeds;
    final profit = result.profit;

    final data = <_ChartSlice>[
      _ChartSlice("Invested", max(0, invested)),
      _ChartSlice(profit >= 0 ? "Profit" : "Loss", max(0, profit.abs())),
    ];

    return _CalcCardShell(
      title: "Share Market P/L",
      subtitle: "Quick profit / loss overview.",
      icon: AppIcons.featherBarChart2,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _Field(label: "Quantity", controller: qty),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Field(label: "Buy (₹)", controller: buy),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _Field(label: "Sell (₹)", controller: sell),

          const SizedBox(height: 14),

          _ChartWithStats(
            title: "Breakdown",
            slices: data,
            footerRows: [
              _KV("Invested", _money(invested)),
              _KV("Proceeds", _money(proceeds)),
              _KV(profit >= 0 ? "Profit" : "Loss", _money(profit), bold: true),
              _KV("P/L %", "${result.pct.toStringAsFixed(2)}%"),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlResult {
  final double invested;
  final double proceeds;
  final double profit;
  final double pct;
  const _PlResult({
    required this.invested,
    required this.proceeds,
    required this.profit,
    required this.pct,
  });
}

// ===========================================================
// EMI
// ===========================================================

class _EmiCard extends StatelessWidget {
  final TextEditingController loan;
  final TextEditingController rate;
  final TextEditingController years;
  final _EmiResult result;

  const _EmiCard({
    required this.loan,
    required this.rate,
    required this.years,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final principal = _toNum(loan.text);
    final interest = max(0.0, result.interest);
    final total = result.totalPay;

    final data = <_ChartSlice>[
      _ChartSlice("Principal", max(0.0, principal)),
      _ChartSlice("Interest", interest),
    ];

    return _CalcCardShell(
      title: "Loan EMI",
      subtitle: "Monthly EMI + interest breakup.",
      icon: AppIcons.featherCopy,
      child: Column(
        children: [
          _Field(label: "Loan Amount (₹)", controller: loan),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _Field(label: "Rate (% p.a.)", controller: rate),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Field(label: "Years", controller: years),
              ),
            ],
          ),

          const SizedBox(height: 14),

          _ChartWithStats(
            title: "Breakdown",
            slices: data,
            footerRows: [
              _KV("Monthly EMI", _money(result.emi), bold: true),
              _KV("Total Payment", _money(total)),
              _KV("Total Interest", _money(result.interest)),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmiResult {
  final double emi;
  final double totalPay;
  final double interest;
  const _EmiResult({
    required this.emi,
    required this.totalPay,
    required this.interest,
  });
}

// ===========================================================
// PERCENT / GST
// ===========================================================

class _PercentCard extends StatelessWidget {
  final TextEditingController base;
  final TextEditingController rate;
  final _PercentResult result;

  const _PercentCard({
    required this.base,
    required this.rate,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final data = <_ChartSlice>[
      _ChartSlice("Base", max(0, result.base)),
      _ChartSlice("${result.rate.toStringAsFixed(0)}% Add", max(0, result.add)),
    ];

    return _CalcCardShell(
      title: "Percent / GST",
      subtitle: "Quick % add-on calculation.",
      icon: AppIcons.featherBarChart2,
      child: Column(
        children: [
          _Field(label: "Base Amount (₹)", controller: base),
          const SizedBox(height: 10),
          _Field(label: "Percent (%)", controller: rate),

          const SizedBox(height: 14),

          _ChartWithStats(
            title: "Breakdown",
            slices: data,
            footerRows: [
              _KV("Base", _money(result.base)),
              _KV("Add", _money(result.add)),
              _KV("Total", _money(result.total), bold: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _PercentResult {
  final double base;
  final double rate;
  final double add;
  final double total;
  const _PercentResult({
    required this.base,
    required this.rate,
    required this.add,
    required this.total,
  });
}

// ===========================================================
// COMMON UI
// ===========================================================

class _CalcCardShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;

  const _CalcCardShell({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final bg = AppColors.card(context);
    final border = AppColors.border(context);
    final isDark = AppColors.isDark(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 0.6),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.18)
                : const Color(0x0D000000),
            blurRadius: 10,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7A600),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  const _Field({
    required this.label,
    required this.controller,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final border = AppColors.border(context);
    final isDark = AppColors.isDark(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.text(context),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          onChanged: onChanged,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: TextStyle(color: AppColors.text(context)),
          cursorColor: const Color(0xFFF7A600),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: isDark ? AppColors.darkSurface : Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: border, width: 0.8),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Color(0xFFF7A600),
                width: 1.2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ===========================================================
// CHART + TABLE
// ===========================================================

class _ChartWithStats extends StatelessWidget {
  final String title;
  final List<_ChartSlice> slices;
  final List<_KV> footerRows;

  const _ChartWithStats({
    required this.title,
    required this.slices,
    required this.footerRows,
  });

  @override
  Widget build(BuildContext context) {
    final total = slices.fold<double>(0, (p, e) => p + max(0, e.value));
    final show = total > 0;
    final isDark = AppColors.isDark(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFEEEEEE),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text(context),
                  ),
                ),
              ),
              Text(
                show ? _money(total) : "—",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // chart + legend
          LayoutBuilder(
            builder: (context, c) {
              final isWide = c.maxWidth >= 520;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: isWide ? 180 : 140,
                    height: isWide ? 180 : 140,
                    child: show
                        ? _PieChart(slices: slices)
                        : const _EmptyChart(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      children: slices.map((s) {
                        final v = max(0, s.value);
                        final pct = total == 0 ? 0 : (v / total) * 100;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: s.color,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  s.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text(context),
                                  ),
                                ),
                              ),
                              Text(
                                "${pct.toStringAsFixed(1)}%",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textMuted(context),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: isDark ? AppColors.darkBorder : const Color(0xFFEEEEEE),
          ),
          const SizedBox(height: 10),

          ...footerRows.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      r.k,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text(context),
                      ),
                    ),
                  ),
                  Text(
                    r.v,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: r.bold ? FontWeight.w900 : FontWeight.w700,
                      color: r.bold
                          ? AppColors.text(context)
                          : AppColors.textMuted(context),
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

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Center(
        child: Text(
          "Enter values",
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.textMuted(context),
          ),
        ),
      ),
    );
  }
}

class _PieChart extends StatelessWidget {
  final List<_ChartSlice> slices;
  const _PieChart({required this.slices});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _PiePainter(slices, context));
  }
}

class _PiePainter extends CustomPainter {
  final List<_ChartSlice> slices;
  final BuildContext context;
  _PiePainter(this.slices, this.context);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = min(size.width, size.height) / 2;

    final total = slices.fold<double>(0, (p, e) => p + max(0, e.value));
    if (total <= 0) return;

    double start = -pi / 2;

    for (final s in slices) {
      final v = max(0, s.value);
      if (v == 0) continue;

      final sweep = (v / total) * 2 * pi;
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = s.color;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        true,
        paint,
      );

      start += sweep;
    }

    final hole = Paint()
      ..color = AppColors.isDark(context)
          ? AppColors.darkSurface
          : Colors.white;
    canvas.drawCircle(center, radius * 0.62, hole);
  }

  @override
  bool shouldRepaint(covariant _PiePainter oldDelegate) => true;
}

class _ChartSlice {
  final String label;
  final double value;
  final Color color;

  _ChartSlice(this.label, this.value) : color = _autoColor(label);

  static Color _autoColor(String seed) {
    final h = seed.codeUnits.fold<int>(0, (p, c) => p + c) % 360;
    return HSLColor.fromAHSL(1, h.toDouble(), 0.60, 0.55).toColor();
  }
}

class _KV {
  final String k;
  final String v;
  final bool bold;
  const _KV(this.k, this.v, {this.bold = false});
}

class _InfoStrip extends StatelessWidget {
  final String leftTitle;
  final String leftValue;
  final String rightTitle;
  final String rightValue;

  const _InfoStrip({
    required this.leftTitle,
    required this.leftValue,
    required this.rightTitle,
    required this.rightValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(context), width: 0.6),
      ),
      child: Row(
        children: [
          Expanded(
            child: _MiniNote(title: leftTitle, value: leftValue),
          ),
          Container(width: 1, height: 34, color: AppColors.border(context)),
          const SizedBox(width: 10),
          Expanded(
            child: _MiniNote(title: rightTitle, value: rightValue),
          ),
        ],
      ),
    );
  }
}

class _MiniNote extends StatelessWidget {
  final String title;
  final String value;

  const _MiniNote({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppColors.text(context),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted(context),
          ),
        ),
      ],
    );
  }
}

// ===========================================================
// helpers
// ===========================================================

String _money(double v) {
  final neg = v < 0;
  final n = v.abs();

  String s = n.toStringAsFixed(0);
  final chars = s.split('');
  final out = <String>[];
  for (int i = 0; i < chars.length; i++) {
    out.add(chars[i]);
    final left = chars.length - i - 1;
    if (left > 0 && left % 3 == 0) out.add(',');
  }
  final res = out.join();
  return "${neg ? "-" : ""}₹$res";
}

double _toNum(String s) => double.tryParse(s.trim().replaceAll(",", "")) ?? 0.0;
