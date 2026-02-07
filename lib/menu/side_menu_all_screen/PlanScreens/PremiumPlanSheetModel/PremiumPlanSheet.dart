import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';

class SheetSpec {
  final String label;
  final String value;
  final bool dim;

  const SheetSpec({required this.label, required this.value, this.dim = false});
}

class PremiumPlanSheet extends StatefulWidget {
  final String title;
  final List<String> tags;
  final List<SheetSpec> specs;
  final VoidCallback onBuy;
  final String buyText;

  const PremiumPlanSheet({super.key, required this.title, required this.tags, required this.specs, required this.onBuy, this.buyText = "Buy"});

  @override
  State<PremiumPlanSheet> createState() => _PremiumPlanSheetState();
}

class _PremiumPlanSheetState extends State<PremiumPlanSheet> {
  late final TextEditingController _priceCtrl;

  int _price = 0;
  int _calls = 0;

  @override
  void initState() {
    super.initState();

    // specs se initial price pick
    final pSpec = widget.specs.firstWhere(
      (s) => s.label.toUpperCase().contains("PRICE"),
      orElse: () => const SheetSpec(label: "PRICE", value: "₹ 0"),
    );

    _price = _parsePrice(pSpec.value);
    _calls = _calcCallsFromPrice(_price);

    _priceCtrl = TextEditingController(text: _price.toString());
    _priceCtrl.addListener(_onPriceChanged);
  }

  @override
  void dispose() {
    _priceCtrl.removeListener(_onPriceChanged);
    _priceCtrl.dispose();
    super.dispose();
  }

  int _parsePrice(String v) {
    // "₹ 24,999" -> 24999
    final digits = v.replaceAll(RegExp(r"[^0-9]"), "");
    return int.tryParse(digits) ?? 0;
  }

  int _calcCallsFromPrice(int price) {
    // ✅ same mapping you showed earlier (edit as per your business)
    if (price <= 25000) return 85;
    if (price <= 75000) return 50;
    if (price <= 150000) return 125;

    final base = 125;
    final extra = ((price - 150000) / 1000).floor();
    return base + extra;
  }

  void _onPriceChanged() {
    final p = int.tryParse(_priceCtrl.text.trim()) ?? 0;
    final c = _calcCallsFromPrice(p);

    if (p != _price || c != _calls) {
      setState(() {
        _price = p;
        _calls = c;
      });
    }
  }

  String _formatINR(int n) {
    final s = n.toString();
    if (s.length <= 3) return s;
    final last3 = s.substring(s.length - 3);
    final rest = s.substring(0, s.length - 3);
    final buf = StringBuffer();
    for (int i = 0; i < rest.length; i++) {
      final idxFromEnd = rest.length - i;
      buf.write(rest[i]);
      if (idxFromEnd > 1 && idxFromEnd % 2 == 1) buf.write(",");
    }
    return "${buf.toString()},$last3";
  }

  @override
  Widget build(BuildContext context) {
    final brand = AppColors.primary;
    final text = AppColors.text(context);
    final subText = AppColors.textMuted(context);
    final divider = AppColors.border(context);
    final card = AppColors.card(context);

    return SafeArea(
      top: false,
      bottom: false, // ✅ bottom 0 feel
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
        decoration: BoxDecoration(
          color: card,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(22), topRight: Radius.circular(22)),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 46,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(color: divider.withOpacity(0.9), borderRadius: BorderRadius.circular(999)),
                ),
              ),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: text),
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(999),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(Icons.close, size: 22, color: text),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final t in widget.tags)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: brand, width: 1.5),
                        color: card,
                      ),
                      child: Text(
                        t,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: text, letterSpacing: 0.2),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 14),
              Container(height: 1, color: divider.withOpacity(0.6)),
              const SizedBox(height: 10),

              // ✅ INCLUDED CALLS (auto from price)
              _Row(
                label: "INCLUDED CALLS",
                valueWidget: Text(
                  "$_calls",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: text),
                ),
                subText: subText,
              ),
              const SizedBox(height: 10),
              Container(height: 1, color: divider.withOpacity(0.6)),
              const SizedBox(height: 10),

              // ✅ PRICE (editable)
              _Row(
                label: "PRICE",
                valueWidget: SizedBox(
                  width: 140,
                  child: TextField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixText: "₹ ",
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: divider.withOpacity(0.7)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: brand, width: 1.2),
                      ),
                    ),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: text),
                  ),
                ),
                subText: subText,
              ),

              // बाकी specs (PRICE वाले को skip कर दिया क्योंकि editable है)
              for (int i = 0; i < widget.specs.length; i++) ...[
                if (!widget.specs[i].label.toUpperCase().contains("PRICE")) ...[
                  const SizedBox(height: 10),
                  Container(height: 1, color: divider.withOpacity(0.6)),
                  const SizedBox(height: 10),
                  _Row(
                    label: widget.specs[i].label,
                    valueWidget: Text(
                      widget.specs[i].label.toUpperCase().contains("PRICE") ? "₹ ${_formatINR(_price)}" : widget.specs[i].value,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: text),
                    ),
                    subText: subText,
                    dim: widget.specs[i].dim,
                  ),
                ],
              ],

              const SizedBox(height: 18),

              Center(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.86,
                  child: ElevatedButton(
                    onPressed: widget.onBuy,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brand,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                    ),
                    child: Text(
                      widget.buyText,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final Widget valueWidget;
  final bool dim;
  final Color subText;

  const _Row({required this.label, required this.valueWidget, required this.subText, this.dim = false});

  @override
  Widget build(BuildContext context) {
    final labelColor = dim ? const Color(0xFFC7C9CD) : subText;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label.toUpperCase(),
              style: TextStyle(fontSize: 14.23, fontWeight: FontWeight.w700, color: labelColor, letterSpacing: 0.3),
            ),
          ),
          valueWidget,
        ],
      ),
    );
  }
}
