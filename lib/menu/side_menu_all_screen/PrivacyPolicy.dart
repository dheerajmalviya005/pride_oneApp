import 'dart:math';
import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_scaffold.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final maxW = min(520.0, MediaQuery.of(context).size.width);
    final isDark = AppColors.isDark(context);

    return AppScaffold(
      title: "Privacy Policy",
      menuKey: "privacy_policy",
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
          child: Center(
            child: SizedBox(
              width: maxW,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ================= HERO =================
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
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.14)
                            : Colors.white.withOpacity(0.35),
                      ),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                          color: Colors.black.withOpacity(isDark ? 0.28 : 0.16),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            AppIcons.lock,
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
                                "Your Data, Our Responsibility",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.lightText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "How Pride Trading Consultancy Pvt. Ltd. manages your information and the terms for using this website and associated web properties.",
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

                  const SizedBox(height: 10),

                  // ================= TAGS =================
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: const [
                      _TagChip(text: "Privacy", active: true),
                      _TagChip(text: "Website Usage"),
                      _TagChip(text: "User Content"),
                      _TagChip(text: "Jurisdiction"),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // ================= INFO STRIP =================
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF2A2412)
                          : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF5C4B17)
                            : const Color(0xFFFDE68A),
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
                            "Privacy Policy & Website Usage: How Pride Trading Consultancy Pvt. Ltd. manages your information and the use of this website.",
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

                  const SizedBox(height: 12),

                  // ================= SUMMARY =================
                  const _Card(child: _SummaryAtGlance()),

                  // ================= PRIVACY & TERMS =================
                  _Card(
                    header: _SectionHeader(
                      title: "Privacy & Terms",
                      chipIcon: AppIcons.fileText,
                      chipText: "Policy",
                      chipBg: const Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: const _PrivacyIntro(),
                  ),

                  // ================= GENERAL INFORMATION =================
                  const _Card(
                    header: _SectionHeader(
                      title: "General Information",
                      chipIcon: AppIcons.info,
                      chipText: "Overview",
                      chipBg: Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: _GeneralInformation(),
                  ),

                  // ================= LIMITATION OF LIABILITY =================
                  _Card(
                    header: _SectionHeader(
                      title: "Limitation of Liability",
                      chipIcon: AppIcons.alertTriangle,
                      chipText: "Important",
                      chipBg: isDark
                          ? const Color(0xFF2A1616)
                          : const Color(0xFFFEF2F2),
                      chipFg: const Color(0xFFB91C1C),
                    ),
                    child: const _LimitationOfLiability(),
                  ),

                  // ================= DOWNLOADS =================
                  const _Card(
                    header: _SectionHeader(
                      title: "Downloads & Website Content Usage",
                      chipIcon: AppIcons.download,
                      chipText: "Content",
                      chipBg: Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: _DownloadsUsage(),
                  ),

                  // ================= MODIFICATION =================
                  const _Card(
                    header: _SectionHeader(
                      title: "Modification or Discontinuation of Services",
                      chipIcon: AppIcons.settings,
                      chipText: "Services",
                      chipBg: Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: _ModificationServices(),
                  ),

                  // ================= REGISTRATION =================
                  const _Card(
                    header: _SectionHeader(
                      title: "Registration",
                      chipIcon: AppIcons.user,
                      chipText: "Account",
                      chipBg: Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: _Registration(),
                  ),

                  // ================= USER CONTENT =================
                  const _Card(
                    header: _SectionHeader(
                      title: "Privacy Policy & User Content",
                      chipIcon: AppIcons.messageCircle,
                      chipText: "User Data",
                      chipBg: Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: _UserContent(),
                  ),

                  // ================= JURISDICTION =================
                  const _Card(
                    header: _SectionHeader(
                      title: "Jurisdiction",
                      chipIcon: AppIcons.scale,
                      chipText: "Legal",
                      chipBg: Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: _Jurisdiction(),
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
                                "This Privacy & Website Usage Policy is part of the overall Terms of Service of Pride Trading Consultancy Pvt. Ltd.\nFor queries, write to ",
                          ),
                          TextSpan(
                            text: "compliance@pridecons.com",
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.text(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/* ============================== COMPONENTS ============================== */

class _TagChip extends StatelessWidget {
  final String text;
  final bool active;
  const _TagChip({required this.text, this.active = false});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final bg = active
        ? AppColors.primary
        : (isDark ? AppColors.darkSurface : const Color(0xFFFFFBEB));
    final bd = active ? AppColors.primary : AppColors.border(context);
    final fg = active ? AppColors.white : AppColors.textMuted(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: bd.withOpacity(active ? 1 : 0.6)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget? header;
  final Widget child;
  const _Card({this.header, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border(context).withOpacity(0.85)),
        boxShadow: [
          BoxShadow(
            blurRadius: 7,
            offset: const Offset(0, 3),
            color: Colors.black.withOpacity(isDark ? 0.16 : 0.04),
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
    final isDark = AppColors.isDark(context);
    final resolvedChipBg =
        chipBg ?? (isDark ? AppColors.darkSurface : const Color(0xFFFEF3C7));
    final resolvedChipFg = chipFg ?? AppColors.primary;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.text(context).withOpacity(0.92),
            ),
          ),
        ),
        if (chipText != null && chipIcon != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: resolvedChipBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(chipIcon, size: 12, color: resolvedChipFg),
                const SizedBox(width: 6),
                Text(
                  chipText!,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: resolvedChipFg,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SummaryAtGlance extends StatelessWidget {
  const _SummaryAtGlance();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Summary at a Glance",
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.text(context),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "Key points from the privacy policy and website usage terms.",
          style: TextStyle(fontSize: 11, color: AppColors.textMuted(context)),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border(context)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: const [
              _TableRow(isHeader: true, left: "Aspect", right: "Key Note"),
              _TableRow(
                left: "Information",
                right:
                    "Website content is for general information and use only, and may change without notice.",
              ),
              _TableRow(
                left: "Liability",
                right:
                    "Use of website content, downloads, and services is at your own risk and responsibility.",
              ),
              _TableRow(
                left: "User Content",
                right:
                    "User-provided or submitted content remains the responsibility of the user.",
              ),
              _TableRow(
                isLast: true,
                left: "Legal Scope",
                right:
                    "This policy forms part of the Terms of Service and is subject to jurisdiction as stated.",
                strongRight: true,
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
    final isDark = AppColors.isDark(context);
    final bg = isHeader
        ? (isDark ? AppColors.darkSurface : const Color(0xFFF3F4F6))
        : isLast
            ? (isDark ? const Color(0xFF2A2412) : const Color(0xFFFFF7ED))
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
                fontSize: isHeader ? 10 : 11,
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

/* ============================== CONTENT BLOCKS ============================== */

TextStyle _bold(BuildContext context) =>
    TextStyle(fontWeight: FontWeight.w800, color: AppColors.text(context));

class _P extends StatelessWidget {
  final List<InlineSpan> children;
  const _P({required this.children});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 11,
          height: 1.45,
          color: AppColors.textMuted(context),
        ),
        children: children,
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String? text;
  final List<InlineSpan>? rich;
  final bool smallDot;

  const _Bullet({this.text, this.rich, this.smallDot = false});

  @override
  Widget build(BuildContext context) {
    final dotSize = smallDot ? 4.0 : 5.0;
    final dotTop = smallDot ? 6.0 : 5.0;
    final dotRight = smallDot ? 7.0 : 8.0;

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: dotSize,
            height: dotSize,
            margin: EdgeInsets.only(top: dotTop, right: dotRight),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Expanded(
            child: rich != null
                ? RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: AppColors.text(context),
                      ),
                      children: rich!,
                    ),
                  )
                : Text(
                    text ?? "",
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

class _PrivacyIntro extends StatelessWidget {
  const _PrivacyIntro();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _P(
          children: [
            TextSpan(
              text: "How Pride Trading Consultancy Pvt. Ltd.",
              style: _bold(context),
            ),
            const TextSpan(
              text:
                  " manages your information and the use of this website. This Privacy & Website Usage Policy explains the basic terms applicable to users of this website and associated web properties.",
            ),
          ],
        ),
      ],
    );
  }
}

class _GeneralInformation extends StatelessWidget {
  const _GeneralInformation();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _P(
          children: [
            TextSpan(
              text:
                  "The content of the pages of this website is for your general information and use only. It is subject to change without notice.",
            ),
          ],
        ),
      ],
    );
  }
}

class _LimitationOfLiability extends StatelessWidget {
  const _LimitationOfLiability();

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _P(
          children: [
            TextSpan(
              text:
                  "Your use of any information, material, services, or features on this website is entirely at your own risk, for which Pride Trading Consultancy Pvt. Ltd. shall not be liable unless otherwise expressly stated under applicable law.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2A1616) : const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark ? const Color(0xFF6B2C2C) : const Color(0xFFFCA5A5),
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
                  "You are responsible for ensuring that any products, services, or information available through this website meet your specific requirements.",
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.35,
                    color: isDark
                        ? const Color(0xFFFCA5A5)
                        : const Color(0xFF991B1B),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DownloadsUsage extends StatelessWidget {
  const _DownloadsUsage();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _P(
          children: [
            TextSpan(
              text:
                  "Any downloadable material, content, forms, or resources provided through this website are made available for convenience and informational use only.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        const _Bullet(
          text:
              "You are responsible for verifying suitability, accuracy, and compatibility before downloading or using any content.",
        ),
        const _Bullet(
          text:
              "Unauthorized reproduction, redistribution, or misuse of website content may violate applicable laws and company terms.",
        ),
      ],
    );
  }
}

class _ModificationServices extends StatelessWidget {
  const _ModificationServices();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _P(
          children: [
            TextSpan(
              text:
                  "Pride Trading Consultancy Pvt. Ltd. may modify, suspend, update, or discontinue any part of the website, associated services, or web properties at any time without prior notice.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        const _Bullet(
          text:
              "We do not guarantee uninterrupted availability of any feature, section, page, or digital service.",
        ),
      ],
    );
  }
}

class _Registration extends StatelessWidget {
  const _Registration();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _P(
          children: [
            TextSpan(
              text:
                  "Where registration or account creation is required, users must provide information that is accurate, current, and complete.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        const _Bullet(
          text:
              "You are responsible for maintaining the confidentiality of your account credentials.",
        ),
        const _Bullet(
          text:
              "Any activity carried out through your registered account may be treated as activity authorized by you.",
        ),
      ],
    );
  }
}

class _UserContent extends StatelessWidget {
  const _UserContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _P(
          children: [
            TextSpan(
              text:
                  "Any information, feedback, content, comments, or submissions shared by users through the website may be stored, processed, or used for operational, support, compliance, and service-related purposes in accordance with company policy and applicable law.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        const _Bullet(
          text:
              "Users are solely responsible for the legality, accuracy, and appropriateness of any content submitted by them.",
        ),
        const _Bullet(
          text:
              "Pride Trading Consultancy Pvt. Ltd. may remove or restrict user content that is unlawful, harmful, misleading, abusive, or otherwise inappropriate.",
        ),
      ],
    );
  }
}

class _Jurisdiction extends StatelessWidget {
  const _Jurisdiction();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _P(
          children: [
            TextSpan(
              text:
                  "This Privacy & Website Usage Policy is part of the overall Terms of Service of Pride Trading Consultancy Pvt. Ltd.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        _P(
          children: [
            const TextSpan(text: "For queries, write to "),
            TextSpan(
              text: "compliance@pridecons.com",
              style: _bold(context),
            ),
            const TextSpan(text: "."),
          ],
        ),
      ],
    );
  }
}