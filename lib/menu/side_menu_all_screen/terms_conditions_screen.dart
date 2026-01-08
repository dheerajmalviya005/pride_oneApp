// lib/screens/terms/terms_conditions_screen.dart
import 'package:flutter/material.dart';

import '../../core/constants/app_icons.dart';
import '../../widgets/app_scaffold.dart';

class TermsConditionsScreen extends StatefulWidget {
  const TermsConditionsScreen({super.key});

  @override
  State<TermsConditionsScreen> createState() => _TermsConditionsScreenState();
}

class _TermsConditionsScreenState extends State<TermsConditionsScreen> {
  int? expandedId;

  void toggleExpand(int id) {
    setState(() => expandedId = (expandedId == id) ? null : id);
  }

  // ✅ same dummy data as RN
  final List<_TermItem> termsData = const [
    _TermItem(
      id: 1,
      title: "General Information",
      content:
          "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt.",
    ),
    _TermItem(
      id: 2,
      title: "General Information",
      content:
          "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt.",
    ),
    _TermItem(
      id: 3,
      title: "Liability Disclaimer",
      content:
          "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit.",
    ),
    _TermItem(
      id: 4,
      title: "General Information",
      content:
          "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt.",
    ),
  ];

  final List<_RefundItem> refundData = const [
    _RefundItem(
      id: 1,
      title: "IMPORTANT NOTICE",
      content:
          "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt",
      isImportant: true,
    ),
    _RefundItem(
      id: 2,
      title: "No Cancellation",
      content:
          "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt",
      isImportant: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final bool isWeb = w >= 900;
    final double sidePad = isWeb ? 18 : 14;

    return AppScaffold(
      title: "Terms & Conditions",
      menuKey: "terms",
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(sidePad, 8, sidePad, 22),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWeb ? 680 : double.infinity,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ===================== TOP HEADER =====================
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Terms & Conditions",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF000000),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7A600),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            "${termsData.length}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ===================== TERMS LIST =====================
                  ...termsData.map((item) {
                    final isExpanded = expandedId == item.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ExpandCard(
                        isExpanded: isExpanded,
                        title: item.title,
                        content: item.content,
                        onTap: () => toggleExpand(item.id),
                      ),
                    );
                  }),

                  // ===================== REFUND POLICY =====================
                  const SizedBox(height: 6),
                  const Text(
                    "Refund Policy",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF000000),
                    ),
                  ),
                  const SizedBox(height: 12),

                  ...refundData.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: _RefundCard(item: item),
                    );
                  }),

                  // ===================== BEFORE MAKING PAYMENT =====================
                  const SizedBox(height: 4),
                  const Text(
                    "Before Making Payment",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF000000),
                    ),
                  ),
                  const SizedBox(height: 10),

                  _BeforePaymentCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ===========================================================
// Widgets
// ===========================================================

class _ExpandCard extends StatelessWidget {
  final bool isExpanded;
  final String title;
  final String content;
  final VoidCallback onTap;

  const _ExpandCard({
    required this.isExpanded,
    required this.title,
    required this.content,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isExpanded
                  ? const Color(0xFFF7A600)
                  : const Color(0xFFEEEEEE),
              width: 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  // icon circle
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7A600),
                      borderRadius: BorderRadius.circular(38),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      // ✅ if your AppIcons has gavel use it, else use a safe one
                      // AppIcons.featherGavel,
                      AppIcons.featherFileText,
                      size: 26,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF000000),
                      ),
                    ),
                  ),

                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 40,
                    color: const Color(0xFF333333),
                  ),
                ],
              ),

              if (isExpanded) ...[
                const SizedBox(height: 8),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF444444),
                    height: 1.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RefundCard extends StatelessWidget {
  final _RefundItem item;
  const _RefundCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final borderColor = item.isImportant
        ? const Color(0xFFFF0008)
        : const Color(0xFFFDAF17);
    final bg = item.isImportant ? const Color(0xFFFFF1F1) : Colors.white;
    final iconBg = item.isImportant
        ? const Color(0xFFFF0008)
        : const Color(0xFFF7A600);
    final titleColor = item.isImportant
        ? const Color(0xFFFF0008)
        : const Color(0xFF000000);
    final contentColor = item.isImportant
        ? const Color(0xFFFF0008)
        : const Color(0xFF444444);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Icon(
                  AppIcons.featherAlertCircle,
                  size: 18,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.content,
            style: TextStyle(
              fontSize: 14,
              color: contentColor,
              height: 1.4,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _BeforePaymentCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF7A600), width: 1),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7A600),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(
                  //----------------------------------------------------------------------
                  AppIcons.featherBarChart2,
                  //------------------------------------------------------------------change the ico to    featherCreditCard
                  size: 22,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),

              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFFF0008),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.error_outline, size: 20, color: Colors.red),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          "Lorem ipsum dolor sit amet, consectetur adipiscing elit,",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Color(0xFFFF0008),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt",
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF444444),
              height: 1.4,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt",
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF444444),
              height: 1.4,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================
// Models
// ===========================================================

class _TermItem {
  final int id;
  final String title;
  final String content;

  const _TermItem({
    required this.id,
    required this.title,
    required this.content,
  });
}

class _RefundItem {
  final int id;
  final String title;
  final String content;
  final bool isImportant;

  const _RefundItem({
    required this.id,
    required this.title,
    required this.content,
    required this.isImportant,
  });
}
