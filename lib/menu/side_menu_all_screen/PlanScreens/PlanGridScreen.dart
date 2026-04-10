import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/colors.dart';
import '../../../widgets/app_scaffold.dart';
import './PremiumPlanSheetModel/PremiumPlanSheet.dart';
import '../../../services/user_service.dart';
import '../../../widgets/loader.dart';
import 'dart:io';
import 'package:flutter_cashfree_pg_sdk/api/cferrorresponse/cferrorresponse.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfwebcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';

import '../../../app/routes.dart';
import './PremiumPlanSheetModel/payment_status_screen.dart';

/* ===============================
   MODELS
================================ */
class PlanItem {
  final String id;
  final String title;
  final String badge;
  final int price;

  final int? includedCalls;

  final List<String> services;
  final String description;
  final String tierKey;
  final IconData icon;

  const PlanItem({
    required this.id,
    required this.title,
    required this.badge,
    required this.price,
    this.includedCalls,
    required this.services,
    required this.description,
    required this.tierKey,
    required this.icon,
  });
}

class PlanGridScreen extends StatefulWidget {
  const PlanGridScreen({super.key});

  @override
  State<PlanGridScreen> createState() => _PlanGridScreenState();
}

class _PlanGridScreenState extends State<PlanGridScreen> {
  static const List<Map<String, String>> _categories = [
    {"key": "premium", "label": "PREMIUM"},
    {"key": "ultra", "label": "ULTRA PREMIUM"},
  ];
  final UserService _service = UserService();
  late final CFPaymentGatewayService _gateway;
  String? _currentOrderId;
  List<PlanItem> _data = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _gateway = CFPaymentGatewayService();

    _gateway.setCallback(
      (String orderId) async {
        final effectiveOrderId =
            orderId.trim().isNotEmpty && orderId != "order_id_not_found"
            ? orderId
            : (_currentOrderId ?? "");

        if (effectiveOrderId.isEmpty) return;

        _currentOrderId = effectiveOrderId;
        await _checkPaymentStatusFromParent(effectiveOrderId);
      },
      (CFErrorResponse error, String orderId) async {
        final effectiveOrderId =
            orderId.trim().isNotEmpty && orderId != "order_id_not_found"
            ? orderId
            : (_currentOrderId ?? "");

        if (effectiveOrderId.isEmpty) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                error.getMessage() ?? "Unable to start payment checkout.",
              ),
            ),
          );
          return;
        }

        _currentOrderId = effectiveOrderId;
        await _checkPaymentStatusFromParent(
          effectiveOrderId,
          fromFailure: true,
        );
      },
    );

    _fetchPlans();
  }

IconData _planIconFromServices(List<dynamic> services, String planType) {
  final normalized = services
      .map((e) => e.toString().trim().toLowerCase())
      .toList();

  final hasCash = normalized.any((s) => s.contains("cash"));
  final hasFuture = normalized.any((s) => s.contains("future"));
  final hasOption = normalized.any((s) => s.contains("option"));
  final hasBullion = normalized.any((s) => s.contains("bullion"));
  final hasBaseMetal = normalized.any(
    (s) => s.contains("basemetal") || s.contains("base metal"),
  );
  final hasEnergy = normalized.any((s) => s.contains("energy"));

  if (hasCash) return Icons.currency_rupee_rounded;
  if (hasFuture) return Icons.trending_up_rounded;
  if (hasOption) return Icons.bar_chart_rounded;
  if (hasBullion) return Icons.workspace_premium_rounded;
  if (hasBaseMetal) return Icons.precision_manufacturing_rounded;
  if (hasEnergy) return Icons.bolt_rounded;

  return planType == "ULTRA_PREMIUM"
      ? Icons.rocket_launch_outlined
      : Icons.emoji_events_outlined;
}

  Future<void> _fetchPlans() async {
    try {
      final res = await _service.getServicePlans();
      final List plans = res["data"] ?? [];

      final mapped = plans.map<PlanItem>((e) {
        final planType = (e["plan_type"] ?? "").toString();

        String tier;
        switch (planType) {
          case "PREMIUM":
            tier = "premium";
            break;
          case "ULTRA_PREMIUM":
            tier = "ultra";
            break;
          default:
            tier = "premium";
        }

        return PlanItem(
          id: e["id"].toString(),
          title: e["name"] ?? "",
          badge: planType.replaceAll("_", " "),
          price: (e["discounted_price"] is num)
              ? (e["discounted_price"] as num).toInt()
              : 0,
          includedCalls: e["CALL"],
          services: List<String>.from(e["service_type"] ?? []),
          description: e["description"] ?? "",
          tierKey: tier,
          icon: _planIconFromServices(
            List<dynamic>.from(e["service_type"] ?? const []),
            planType,
          ),
        );
      }).toList();

      setState(() {
        _data = mapped;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  String tab = "premium";
  List<PlanItem> get filtered {
    return _data
        .where((p) => p.tierKey.toLowerCase() == tab.toLowerCase())
        .toList();
  }

  int _calcCallsFromPrice(int price) {
    if (price <= 25000) return 85;
    if (price <= 75000) return 50;
    if (price <= 150000) return 125;

    final base = 125;
    final extra = ((price - 150000) / 1000).floor();
    return base + extra;
  }

  int _callsFor(PlanItem item) =>
      item.includedCalls ?? _calcCallsFromPrice(item.price);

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

  Future<void> _openPlanSheet(PlanItem item) async {
    final calls = _callsFor(item);

    final tags = <String>[
      item.badge.toUpperCase(),
      ...item.services.map((s) => s.toUpperCase()),
    ];

    final specs = <SheetSpec>[
      SheetSpec(label: "INCLUDED CALLS", value: "$calls"),
      SheetSpec(label: "PRICE", value: "₹ ${_formatINR(item.price)}"),
      SheetSpec(label: "PLAN", value: item.title),
    ];

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.45),
      isScrollControlled: true,
      useSafeArea: false,
      builder: (_) => PremiumPlanSheet(
        title: item.title,
        tags: tags,
        specs: specs,
        serviceId: item.id,
        name: "User Name",
        email: "user@email.com",
        number: "9999999999",
        pricePerCall: item.includedCalls != null && item.includedCalls! > 0
            ? item.price ~/ item.includedCalls!
            : 1000,
      ),
    );

    if (result != null) {
      final sessionId = result["sessionId"]?.toString() ?? "";
      final orderId = result["orderId"]?.toString() ?? "";
      final webUrl = result["webUrl"]?.toString() ?? "";

      if (sessionId.isNotEmpty && orderId.isNotEmpty) {
        await Future.delayed(const Duration(milliseconds: 300));

        await startCashfreeFromParent(
          context: context,
          sessionId: sessionId,
          orderId: orderId,
          webUrl: webUrl,
        );
      }
    }
  }

  Future<void> startCashfreeFromParent({
    required BuildContext context,
    required String sessionId,
    required String orderId,
    String? webUrl,
  }) async {
    try {
      _currentOrderId = orderId;

      final session = CFSessionBuilder()
          .setEnvironment(CFEnvironment.PRODUCTION)
          .setOrderId(orderId)
          .setPaymentSessionId(sessionId)
          .build();
      final payment = CFWebCheckoutPaymentBuilder().setSession(session).build();

      await _gateway.doPayment(payment);
    } catch (e) {
      debugPrint("Cashfree Exception: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Cashfree exception: $e")));
    }
  }

  Future<void> _checkPaymentStatusFromParent(
    String orderId, {
    bool fromFailure = false,
  }) async {
    try {
      final res = await _service.getPaymentStatus(orderId);

      final String orderStatus = (res["order_status"] ?? res["status"] ?? "")
          .toString()
          .toUpperCase();

      final bool isPaid = res["is_paid"] == true;

      if (!mounted) return;

      if (isPaid || orderStatus == "PAID" || orderStatus == "SUCCESS") {
        Navigator.pushNamed(
          context,
          AppRoutes.paymentStatus,
          arguments: {
            "status": PaymentResultStatus.success,
            "title": "Payment Successful",
            "message":
                "Your payment has been completed successfully. Your order is confirmed.",
            "orderId": orderId,
          },
        );
      } else if (orderStatus == "FAILED" ||
          orderStatus == "FAILURE" ||
          orderStatus == "CANCELLED") {
        Navigator.pushNamed(
          context,
          AppRoutes.paymentStatus,
          arguments: {
            "status": PaymentResultStatus.failed,
            "title": "Payment Failed",
            "message":
                "We could not complete your payment. Please try again with the same or another payment method.",
            "orderId": orderId,
          },
        );
      } else {
        Navigator.pushNamed(
          context,
          AppRoutes.paymentStatus,
          arguments: {
            "status": PaymentResultStatus.pending,
            "title": "Payment Pending",
            "message": fromFailure
                ? "Your payment is still being verified. Please check again in a moment."
                : "We are waiting for payment confirmation from the gateway.",
            "orderId": orderId,
          },
        );
      }
    } catch (e) {
      if (!mounted) return;

      Navigator.pushNamed(
        context,
        AppRoutes.paymentStatus,
        arguments: {
          "status": PaymentResultStatus.pending,
          "title": "Payment Status Pending",
          "message":
              "We are unable to verify the payment right now. Please check again after some time.",
          "orderId": orderId,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final subText = AppColors.textMuted(context);
    final card = AppColors.card(context);
    final border = AppColors.border(context);
    final isDark = AppColors.isDark(context);

    return AppScaffold(
      title: "Plans",
      menuKey: "plans",
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: 14),
              _TabsWrap(tab: tab, onChange: (k) => setState(() => tab = k)),
              const SizedBox(height: 14),
              Expanded(
                child: _loading
                    ? const SkeletonList(
                        itemCount: 6,
                        padding: EdgeInsets.fromLTRB(14, 0, 14, 24),
                        gap: 14,
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 14),
                        itemBuilder: (context, i) {
                          final item = filtered[i];
                          return _PlanCardRow(
                            item: item,
                            calls: _callsFor(item),
                            brand: AppColors.primary,
                            text: text,
                            subText: subText,
                            card: card,
                            border: border,
                            formatINR: _formatINR,
                            onGetStarted: () => _openPlanSheet(item),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ===============================
   TABS (AppColors based)
================================ */
class _TabsWrap extends StatelessWidget {
  final String tab;
  final ValueChanged<String> onChange;

  const _TabsWrap({required this.tab, required this.onChange});

  static const List<Map<String, String>> _cats = [
    {"key": "premium", "label": "PREMIUM"},
    {"key": "ultra", "label": "ULTRA PREMIUM"},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final brand = AppColors.primary;
    final text = AppColors.text(context);
    final subText = AppColors.textMuted(context);
    final card = AppColors.card(context);
    final wrapBorder = isDark
        ? AppColors.darkBorder
        : AppColors.lightSurfaceWarm;
    final activeBg = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurfaceWarm;

    return Container(
      padding: const EdgeInsets.all(6),
      margin: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: wrapBorder, width: 1),
        color: card,
      ),
      child: Row(
        children: [
          for (int i = 0; i < _cats.length; i++) ...[
            Expanded(
              child: InkWell(
                onTap: () => onChange(_cats[i]["key"]!),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tab == _cats[i]["key"] ? activeBg : card,
                    borderRadius: BorderRadius.circular(12),
                    border: tab == _cats[i]["key"]
                        ? Border.all(color: brand, width: 1)
                        : null,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        _cats[i]["label"]!,
                        maxLines: 1,
                        softWrap: false,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: tab == _cats[i]["key"] ? text : subText,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (i != _cats.length - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

/* ===============================
   ROW CARD (AppColors + no overflow)
================================ */
class _PlanCardRow extends StatefulWidget {
  final PlanItem item;
  final int calls;

  final Color brand;
  final Color text;
  final Color subText;
  final Color card;
  final Color border;

  final String Function(int) formatINR;
  final VoidCallback onGetStarted;

  const _PlanCardRow({
    required this.item,
    required this.calls,
    required this.brand,
    required this.text,
    required this.subText,
    required this.card,
    required this.border,
    required this.formatINR,
    required this.onGetStarted,
  });

  @override
  State<_PlanCardRow> createState() => _PlanCardRowState();
}

class _PlanCardRowState extends State<_PlanCardRow> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    final success = AppColors.success(context);
    final successSoft = AppColors.isDark(context)
        ? const Color(0xFF0F1A12)
        : AppColors.lightSuccessSoft;

    final softBlue = AppColors.isDark(context)
        ? const Color(0xFF0F172A)
        : const Color(0xFFF2F7FF);
    final softBlueBorder = AppColors.isDark(context)
        ? const Color(0xFF1F2A44)
        : const Color(0xFFCAE2FF);
    final iconColor = AppColors.isDark(context)
        ? const Color(0xFF7AA7FF)
        : const Color(0xFF1677FF);

    String shortText(String text, int wordLimit) {
      final words = text.split(' ');
      if (words.length <= wordLimit) return text;
      return "${words.take(wordLimit).join(' ')}...";
    }

   IconData _serviceIcon(String service) {
  final s = service.trim().toLowerCase();

  if (s.contains("cash")) {
    return Icons.currency_rupee_rounded;
  }
  if (s.contains("future")) {
    return Icons.trending_up_rounded;
  }
  if (s.contains("option")) {
    return Icons.bar_chart_rounded;
  }
  if (s.contains("bullion")) {
    return Icons.workspace_premium_rounded;
  }
  if (s.contains("basemetal") || s.contains("base metal")) {
    return Icons.precision_manufacturing_rounded;
  }
  if (s.contains("energy")) {
    return Icons.bolt_rounded;
  }

  return Icons.check_circle;
}

   Color _serviceIconColor(String service, BuildContext context) {
  final s = service.trim().toLowerCase();

  if (s.contains("cash")) {
    return const Color(0xFF16A34A);
  }
  if (s.contains("future")) {
    return const Color(0xFF2563EB);
  }
  if (s.contains("option")) {
    return const Color(0xFFF59E0B);
  }
  if (s.contains("bullion")) {
    return const Color(0xFFD4A017);
  }
  if (s.contains("basemetal") || s.contains("base metal")) {
    return const Color(0xFF8B5E3C);
  }
  if (s.contains("energy")) {
    return const Color(0xFFEF4444);
  }

  return AppColors.success(context);
}
    bool expanded = false;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: widget.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: widget.border.withOpacity(0.7), width: 1),
        boxShadow: [
          if (!AppColors.isDark(context))
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 14,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: softBlue,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: softBlueBorder, width: 1),
                ),
                child: Icon(item.icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: widget.text,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.isDark(context)
                            ? const Color(0xFF1C232E)
                            : AppColors.lightSurfaceWarm,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: widget.brand.withOpacity(0.35),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        item.badge,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: widget.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.isDark(context)
                      ? const Color(0xFF1A1A1A)
                      : const Color(0xFFF7F7F7),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: widget.border.withOpacity(0.8),
                    width: 1,
                  ),
                ),
                child: Text(
                  "Rs.${widget.formatINR(item.price)}/-",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: widget.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: softBlue,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: softBlueBorder, width: 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "Recomendations ",
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: widget.text,
                    ),
                  ),
                ),
                Text(
                  "${widget.calls}",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: iconColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Services",
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: widget.text,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final s in item.services)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: successSoft,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: success.withOpacity(0.35),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _serviceIcon(s),
                        color: _serviceIconColor(s, context),
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        s,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: widget.text,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              expanded ? item.description : shortText(item.description, 20),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: widget.subText,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 6),
          if (item.description.split(' ').length > 20)
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: () => setState(() => expanded = !expanded),
                child: Text(
                  expanded ? "Show less" : "Show more",
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: iconColor,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.onGetStarted,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.brand,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    "Pay Now",
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 10),
                  Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
