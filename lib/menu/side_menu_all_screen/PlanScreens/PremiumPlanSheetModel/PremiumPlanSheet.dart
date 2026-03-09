import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import 'mitc_modal.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../services/user_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_cashfree_pg_sdk/api/cferrorresponse/cferrorresponse.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfdropcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';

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
  final String buyText;
  final int pricePerCall;

  final String serviceId;
  final String name;
  final String email;
  final String number;

  const PremiumPlanSheet({
    super.key,
    required this.title,
    required this.tags,
    required this.specs,
    required this.pricePerCall,
    required this.serviceId,
    required this.name,
    required this.email,
    required this.number,
    this.buyText = "Buy",
  });

  @override
  State<PremiumPlanSheet> createState() => _PremiumPlanSheetState();
}

class _PremiumPlanSheetState extends State<PremiumPlanSheet> {
  late final TextEditingController _priceCtrl;
  bool _agreed = false;
  bool _isLoading = false;

  int _price = 0;
  int _calls = 0;

  @override
  void initState() {
    super.initState();

    final pSpec = widget.specs.firstWhere(
      (s) => s.label.toUpperCase().contains("PRICE"),
      orElse: () => const SheetSpec(label: "PRICE", value: "₹ 0"),
    );

    _price = _parsePrice(pSpec.value);
    _calls = _calcCallsFromPrice(_price);

    _priceCtrl = TextEditingController(text: _price.toString());
    _priceCtrl.addListener(_onPriceChanged);
  }

  int _parsePrice(String v) {
    // "₹ 24,999" -> 24999
    final digits = v.replaceAll(RegExp(r"[^0-9]"), "");
    return int.tryParse(digits) ?? 0;
  }

  int _calcCallsFromPrice(int price) {
    if (widget.pricePerCall == 0) return 0;
    return price ~/ widget.pricePerCall;
  }

  void _onPriceChanged() {
    final p = int.tryParse(_priceCtrl.text.trim()) ?? 0;

    if (p != _price) {
      setState(() {
        _price = p;
        _calls = _calcCallsFromPrice(p); // ✅ calls update hoga
      });
    }
  }

  void _openMitcModal() async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => const MitcModal(),
    );

    if (result == true) {
      setState(() => _agreed = true);
    } else {
      setState(() => _agreed = false);
    }
  }

  Future<void> _handleBuy() async {
    if (!_agreed) return;

    setState(() => _isLoading = true);

    try {
      final res = await UserService().createPayment(
        name: widget.name,
        email: widget.email,
        number: widget.number,
        serviceId: int.parse(widget.serviceId),
        amount: _price,
      );

      print("FINAL RESPONSE IN UI: $res");

      final sessionId = res["payment_session_id"];
      final orderId = res["order_id"];

      if (sessionId == null || orderId == null) {
        throw Exception("Invalid Cashfree response");
      }

      // ✅ Start Cashfree Payment
      await _startCashfreePayment(sessionId, orderId);
    } catch (e) {
      print("HANDLE BUY ERROR: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Payment failed. Please try again.")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _startCashfreePayment(String sessionId, String orderId) async {
    try {
      final session = CFSessionBuilder()
          .setEnvironment(CFEnvironment.PRODUCTION)
          .setOrderId(orderId)
          .setPaymentSessionId(sessionId)
          .build();

      final payment = CFDropCheckoutPaymentBuilder()
          .setSession(session)
          .build();

      final gateway = CFPaymentGatewayService();

      gateway.setCallback(
        (String orderId) {
          print("PAYMENT SUCCESS ORDER ID: $orderId");

          if (mounted) {
            Navigator.pop(context);
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("Payment successful")));
          }
        },
        (CFErrorResponse error, String orderId) {
          print("PAYMENT FAILED ORDER ID: $orderId");
          print("ERROR: ${error.getMessage()}");

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Payment failed: ${error.getMessage()}")),
            );
          }
        },
      );

      gateway.doPayment(payment);
    } catch (e) {
      print("Cashfree Exception: $e");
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

    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: card,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(22),
              topRight: Radius.circular(22),
            ),
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 46,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: divider.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: text,
                        ),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: brand, width: 1.5),
                          color: card,
                        ),
                        child: Text(
                          t,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: text,
                            letterSpacing: 0.2,
                          ),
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
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: text,
                    ),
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
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: divider.withOpacity(0.7),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: brand, width: 1.2),
                        ),
                      ),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: text,
                      ),
                    ),
                  ),
                  subText: subText,
                ),

                for (int i = 0; i < widget.specs.length; i++) ...[
                  if (!widget.specs[i].label.toUpperCase().contains(
                    "PRICE",
                  )) ...[
                    const SizedBox(height: 10),
                    Container(height: 1, color: divider.withOpacity(0.6)),
                    const SizedBox(height: 10),
                    _Row(
                      label: widget.specs[i].label,
                      valueWidget: Text(
                        widget.specs[i].label.toUpperCase().contains("PRICE")
                            ? "₹ ${_formatINR(_price)}"
                            : widget.specs[i].value,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: text,
                        ),
                      ),
                      subText: subText,
                      dim: widget.specs[i].dim,
                    ),
                  ],
                ],
                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.center, // 👈 change here
                  children: [
                    Checkbox(
                      value: _agreed,
                      materialTapTargetSize:
                          MaterialTapTargetSize.shrinkWrap, // 👈 compact
                      visualDensity: VisualDensity.compact, // 👈 tight spacing
                      onChanged: (_) {
                        _openMitcModal();
                      },
                    ),
                    const SizedBox(width: 4), // 👈 small gap
                    Expanded(
                      child: GestureDetector(
                        onTap: _openMitcModal,
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              color: subText,
                              fontSize: 12,
                            ), // 10 thoda small tha
                            children: [
                              const TextSpan(text: "I agree to the "),
                              TextSpan(
                                text: "Terms & Conditions",
                                style: TextStyle(
                                  color: brand,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const TextSpan(
                                text:
                                    " and authorize contact for service updates",
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                Center(
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.86,
                    child: ElevatedButton(
                      onPressed: (!_agreed || _isLoading) ? null : _handleBuy,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brand,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              widget.buyText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                              ),
                            ),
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
}

class _Row extends StatelessWidget {
  final String label;
  final Widget valueWidget;
  final bool dim;
  final Color subText;

  const _Row({
    required this.label,
    required this.valueWidget,
    required this.subText,
    this.dim = false,
  });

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
              style: TextStyle(
                fontSize: 14.23,
                fontWeight: FontWeight.w700,
                color: labelColor,
                letterSpacing: 0.3,
              ),
            ),
          ),
          valueWidget,
        ],
      ),
    );
  }
}
