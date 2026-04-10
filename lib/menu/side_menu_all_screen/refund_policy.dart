import 'dart:math';
import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_scaffold.dart';

class RefundPolicyScreen extends StatelessWidget {
  const RefundPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final maxW = min(520.0, MediaQuery.of(context).size.width);
    final isDark = AppColors.isDark(context);

    return AppScaffold(
      title: "Refund Policy",
      menuKey: "refund_policy",
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 3, 14, 24),
          child: Center(
            child: SizedBox(
              width: maxW,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryAlt],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.border(context).withOpacity(0.85),
                      ),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                          color: Colors.black.withOpacity(
                            isDark ? 0.20 : 0.12,
                          ),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            AppIcons.refreshCw,
                            size: 22,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Clear & Transparent Refund Policy",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.lightText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "This policy explains when a refund is possible and the conditions under which subscription fees are non-refundable for research and advisory services provided by Pride Trading Consultancy Pvt. Ltd.",
                                style: TextStyle(
                                  fontSize: 11,
                                  height: 1.35,
                                  color: AppColors.lightTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ================= INFO STRIP =================
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF334155)
                            : const Color(0xFFFED7AA),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(
                            AppIcons.info,
                            size: 14,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            "Refund Policy for Pride Trading Consultancy Pvt. Ltd. Please read this refund & termination policy carefully before subscribing to any research or advisory services.",
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.35,
                              color: AppColors.text(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ================= SUMMARY TABLE CARD =================
                  const _Card(child: _RefundSummaryTable()),

                  // ================= DETAILED POLICY CARD =================
                  _Card(
                    header: _SectionHeader(
                      title: "Detailed Policy",
                      chipIcon: AppIcons.shield,
                      chipText: "Regulatory aligned",
                      chipBg: const Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: const _DetailedPolicy(),
                  ),

                  // ================= CONTACT NOTE =================
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF2A2412)
                          : const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF5C4B17)
                            : const Color(0xFFFDE68A),
                      ),
                    ),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.4,
                          color: AppColors.text(context),
                        ),
                        children: [
                          const TextSpan(
                            text:
                                "For any clarification regarding this policy, you may write to ",
                          ),
                          TextSpan(
                            text: "compliance@pridecons.com",
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.text(context),
                            ),
                          ),
                          const TextSpan(
                            text: ".\nFeel Free To Call Us: ",
                          ),
                          TextSpan(
                            text: "+91-9662767575",
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.text(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/* ============================== CARD + SECTION HEADER ============================== */

class _Card extends StatelessWidget {
  final Widget? header;
  final Widget child;
  const _Card({this.header, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border(context).withOpacity(0.85)),
        boxShadow: [
          BoxShadow(
            blurRadius: 8,
            offset: const Offset(0, 3),
            color: AppColors.isDark(context)
                ? Colors.black.withOpacity(0.2)
                : Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null) ...[header!, const SizedBox(height: 10)],
          child,
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData? chipIcon;
  final String? chipText;
  final Color? chipBg;
  final Color? chipFg;

  const _SectionHeader({
    required this.title,
    this.chipIcon,
    this.chipText,
    this.chipBg,
    this.chipFg,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.text(context).withOpacity(0.92),
            ),
          ),
        ),
        if (chipText != null && chipIcon != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: chipBg ?? const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(chipIcon, size: 12, color: chipFg ?? AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  chipText!,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: chipFg ?? AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/* ============================== SUMMARY TABLE ============================== */

class _RefundSummaryTable extends StatelessWidget {
  const _RefundSummaryTable();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Summary at a Glance",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.text(context),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "Quick overview of key refund & termination terms.",
          style: TextStyle(fontSize: 11, color: AppColors.textMuted(context)),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border(context)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: const [
              _TableRow(isHeader: true, left: "Clause", right: "Description"),
              _TableRow(
                left: "Termination by SEBI",
                right:
                    "RA may suspend or terminate services if its registration is suspended or cancelled by SEBI.",
              ),
              _TableRow(
                left: "Pro-rata Refund",
                right:
                    "If suspension exceeds 60 days or registration is cancelled, refund is payable on a pro-rata basis for the remaining subscription period.",
              ),
              _TableRow(
                left: "Before Payment",
                right:
                    "Clients should read service details, Terms & Conditions, Privacy Policy and Refund Policy before subscribing.",
              ),
              _TableRow(
                isLast: true,
                strongRight: true,
                left: "General Refund Rule",
                right:
                    "Except in regulatory suspension / cancellation cases stated above, once payment is made and services are activated, the amount is non-refundable.",
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TableRow extends StatelessWidget {
  final bool isHeader;
  final bool isLast;
  final bool strongRight;
  final String left;
  final String right;

  const _TableRow({
    this.isHeader = false,
    this.isLast = false,
    this.strongRight = false,
    required this.left,
    required this.right,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isHeader
        ? (AppColors.isDark(context)
            ? const Color(0xFF1E293B)
            : const Color(0xFFF3F4F6))
        : isLast
            ? (AppColors.isDark(context)
                ? const Color(0xFF2A1E1E)
                : const Color(0xFFFFF7ED))
            : AppColors.card(context);

    final borderColor = AppColors.border(context);

    return Container(
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          bottom: BorderSide(
            color: isLast ? Colors.transparent : borderColor,
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 11,
            child: Text(
              left,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: isHeader ? 0.6 : 0,
                color: AppColors.text(context),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 19,
            child: Text(
              right,
              style: TextStyle(
                fontSize: 11,
                height: 1.35,
                fontWeight: strongRight ? FontWeight.w800 : FontWeight.w600,
                color: strongRight
                    ? AppColors.text(context)
                    : AppColors.textMuted(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================== DETAILED POLICY ============================== */

class _DetailedPolicy extends StatelessWidget {
  const _DetailedPolicy();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Block(
          icon: AppIcons.slash,
          title: "Termination of Service & Pro-Rata Refund",
          children: const [
            _P(
              text:
                  "The Research Analyst (“RA”) may suspend or terminate the rendering of research services to the client on account of suspension or cancellation of the registration of the RA by SEBI. In such cases, the RA shall refund the residual amount to the client.",
            ),
            SizedBox(height: 8),
            _P(
              text:
                  "In case of suspension of the certificate of registration of the RA for more than 60 (sixty) days or cancellation of the RA registration, the RA shall refund the fees, on a pro rata basis, for the period from the effective date of cancellation / suspension till the end of the subscription period.",
            ),
          ],
        ),
        const SizedBox(height: 10),
        _Block(
          icon: AppIcons.fileText,
          title: "General Refund Policy",
          children: const [
            _P(
              text:
                  "We strongly recommend that before making a payment, our visitors and potential clients:",
            ),
            SizedBox(height: 6),
            _Bullet(
              text: "Read all information about our services and support.",
            ),
            _Bullet(text: "Read our Terms and Conditions."),
            _Bullet(text: "Read our Privacy Policy and Refund Policy."),
          ],
        ),
        const SizedBox(height: 10),
        _Block(
          icon: AppIcons.xCircle,
          title: "Non-Refundable Subscription Fees",
          children: [
            Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.isDark(context)
                    ? const Color(0xFF2A1E1E)
                    : const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.isDark(context)
                      ? const Color(0xFF7F1D1D)
                      : const Color(0xFFFECACA),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      AppIcons.alertTriangle,
                      size: 14,
                      color: const Color(0xFFB91C1C),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Except in cases of regulatory suspension / cancellation as specified above, there is no refund possible in any case whatsoever. Once a payment has been made and services have been activated, the amount is non-refundable.",
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.35,
                        color: AppColors.isDark(context)
                            ? const Color(0xFFFCA5A5)
                            : const Color(0xFF991B1B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _Block(
          icon: AppIcons.info,
          title: "Important Note Before Payment",
          children: const [
            _P(
              text:
                  "Kindly make the payment only after reading all terms and conditions, disclaimers and this refund policy.",
            ),
          ],
        ),
      ],
    );
  }
}

/* ============================== SMALL UI PARTS ============================== */

class _Block extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;

  const _Block({
    required this.icon,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.isDark(context)
                    ? const Color(0xFF2A2A2A)
                    : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 11, color: AppColors.primary),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text(context),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...children,
      ],
    );
  }
}

class _P extends StatelessWidget {
  final String text;
  const _P({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        height: 1.45,
        color: AppColors.textMuted(context),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 5,
            height: 5,
            margin: const EdgeInsets.only(top: 5, right: 8),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                color: AppColors.text(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}