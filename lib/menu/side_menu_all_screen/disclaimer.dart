import 'dart:math';
import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_scaffold.dart';

class DisclaimerScreen extends StatelessWidget {
  const DisclaimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final maxW = min(520.0, MediaQuery.of(context).size.width);
    final isDark = AppColors.isDark(context);

    return AppScaffold(
      title: "Disclaimer",
      menuKey: "disclaimer",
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
                            AppIcons.alertCircle,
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
                                "Important Disclaimer",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.lightText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              RichText(
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: 11,
                                    height: 1.35,
                                    color: AppColors.lightTextMuted,
                                  ),
                                  children: [
                                    const TextSpan(
                                      text:
                                          "Please read this carefully before using ",
                                    ),
                                    TextSpan(
                                      text: "www.pridecons.com",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.lightText,
                                      ),
                                    ),
                                    const TextSpan(
                                      text: " or acting on our services.",
                                    ),
                                  ],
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
                      _TagChip(text: "Information Use", active: true),
                      _TagChip(text: "Risk"),
                      _TagChip(text: "No Advice"),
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
                            "By accessing or using this website and its services, you agree to be legally bound by the following disclaimer and user agreement.",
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

                  // ================= SUMMARY TABLE CARD =================
                  const _Card(child: _SummaryAtGlance()),

                  // ================= USE OF INFORMATION =================
                  const _Card(
                    header: _SectionHeader(
                      title: "Use of Information",
                      chipIcon: AppIcons.fileText,
                      chipText: "Website & Reports",
                      chipBg: Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: _UseOfInformation(),
                  ),

                  // ================= NO OFFER / CONFIDENTIALITY =================
                  _Card(
                    header: _SectionHeader(
                      title: "No Offer & Confidentiality",
                      chipIcon: AppIcons.lock,
                      chipText: "Important",
                      chipBg: isDark
                          ? const Color(0xFF163122)
                          : const Color(0xFFDCFCE7),
                      chipFg: AppColors.success(context),
                    ),
                    child: const _NoOffer(),
                  ),

                  // ================= WEBSITE CONTENT & LINKS =================
                  const _Card(
                    header: _SectionHeader(
                      title: "Website Content & Links",
                      chipIcon: AppIcons.link2,
                      chipText: "Third-party",
                      chipBg: Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: _WebsiteLinks(),
                  ),

                  // ================= TECH & SMS RISKS =================
                  const _Card(
                    header: _SectionHeader(
                      title: "Internet, SMS & Technical Risks",
                      chipIcon: AppIcons.wifiOff,
                      chipText: "Delivery",
                      chipBg: Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: _TechSmsRisks(),
                  ),

                  // ================= JURISDICTION =================
                  const _Card(
                    header: _SectionHeader(title: "Jurisdiction & Territory"),
                    child: _Jurisdiction(),
                  ),

                  // ================= TRADING RISK & NO ADVICE =================
                  _Card(
                    header: _SectionHeader(
                      title: "Trading Risk & No Advice",
                      chipIcon: AppIcons.trendingDown,
                      chipText: "High Risk",
                      chipBg: isDark
                          ? const Color(0xFF163122)
                          : const Color(0xFFDCFCE7),
                      chipFg: AppColors.success(context),
                    ),
                    child: const _TradingRisk(),
                  ),

                  // ================= CHAT ROOM & USER CONTENT =================
                  const _Card(
                    header: _SectionHeader(title: "Chat Room & User Content"),
                    child: _ChatRoom(),
                  ),

                  // ================= ACCURACY & PERFORMANCE =================
                  const _Card(
                    header: _SectionHeader(
                      title: "Accuracy, Research & Performance",
                    ),
                    child: _AccuracyPerf(),
                  ),

                  // ================= SERVICE & ADVICE DISCLAIMER =================
                  const _Card(
                    header: _SectionHeader(
                      title: "Service & Advice Disclaimer",
                    ),
                    child: _ServiceAdvice(),
                  ),

                  // ================= FINAL NOTE =================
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
                          height: 1.35,
                          color: AppColors.text(context),
                        ),
                        children: [
                          const TextSpan(
                            text:
                                "Any browsing, reading or use of information on ",
                          ),
                          TextSpan(
                            text: "www.pridecons.com",
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.text(context),
                            ),
                          ),
                          const TextSpan(
                            text:
                                " shall be deemed to be an acceptance of this Disclaimer in full.",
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
          "High-level view of the most important disclaimers.",
          style: TextStyle(fontSize: 11, color: AppColors.textMuted(context)),
        ),
        const SizedBox(height: 10),

        // Table
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border(context)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _TableRow(isHeader: true, left: "Aspect", right: "Key Note"),
              _TableRow(
                left: "Information",
                right:
                    "Believed to be reliable, but no guarantee of accuracy or completeness. Use at your own risk.",
              ),
              _TableRow(
                left: "Market Risk",
                right:
                    "Investments in equity & commodities are inherently risky. Loss of capital possible.",
              ),
              _TableRow(
                left: "No Advice",
                right:
                    "Content is for educational & informational use only. Not a recommendation or investment advice.",
              ),
              _TableRow(
                isLast: true,
                left: "Jurisdiction",
                right:
                    "Subject only to jurisdiction of courts at Indore, India. Intended specifically for users in India.",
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

class _UseOfInformation extends StatelessWidget {
  const _UseOfInformation();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _P(
          children: [
            const TextSpan(text: "The information and views on "),
            TextSpan(text: "www.pridecons.com", style: _bold(context)),
            const TextSpan(
              text:
                  " and in all services / reports are believed to be reliable, but Pride Trading Consultancy Pvt. Ltd. does not accept any responsibility or liability for errors of fact or opinion.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        _P(
          children: const [
            TextSpan(
              text:
                  "Users have the right and responsibility to choose products / services that suit their own profile. Any loss or profit arising out of acting on our information or recommendations is solely at the user’s risk.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        const _Bullet(
          text:
              "Information is based on analysis and sources we consider reliable, but we do not vouch for its completeness or accuracy.",
        ),
        _Bullet(
          rich: [
            const TextSpan(text: "Material is for "),
            TextSpan(
              text: "personal, educational & informational use only",
              style: _bold(context),
            ),
            const TextSpan(
              text:
                  " and should not be used as sole basis for any trading / investing decision.",
            ),
          ],
        ),
      ],
    );
  }
}

class _NoOffer extends StatelessWidget {
  const _NoOffer();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _P(
          children: [
            const TextSpan(text: "Pride Trading Consultancy Pvt. Ltd. does "),
            TextSpan(text: "not", style: _bold(context)),
            const TextSpan(
              text:
                  " purport to be an invitation or offer to buy or sell any financial instrument. Analysts or related persons may hold positions in recommended securities.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        _Bullet(
          rich: [
            const TextSpan(text: "Clients, third parties or anyone else "),
            TextSpan(
              text:
                  "cannot forward / share our calls, SMS, reports or information",
              style: _bold(context),
            ),
            const TextSpan(
              text:
                  " received directly or indirectly. Serious legal action may be taken if found so.",
            ),
          ],
        ),
      ],
    );
  }
}

class _WebsiteLinks extends StatelessWidget {
  const _WebsiteLinks();

  @override
  Widget build(BuildContext context) {
    final items = [
      "We do not guarantee accuracy, adequacy or completeness of any information and are not responsible for errors, omissions or results obtained from using such information.",
      "The site contains articles contributed by individuals; their views do not necessarily represent those of the website or its management.",
      "The site may contain links to external websites. We do not control or endorse the content, products or services of linked sites.",
      "Part of the website may contain advertising / material submitted by third parties. Advertisers are solely responsible for legality and correctness of their material.",
      "We make no warranty that the site or its contents are free from viruses or other harmful properties.",
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _P(
          children: [
            TextSpan(text: "www.pridecons.com", style: _bold(context)),
            const TextSpan(
              text:
                  " has taken due care and caution in compilation of data for its website. Views and tips expressed by investment research are their own and not of the website or management.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...items.map((t) => _Bullet(text: t)).toList(),
      ],
    );
  }
}

class _TechSmsRisks extends StatelessWidget {
  const _TechSmsRisks();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _P(
          children: [
            TextSpan(
              text:
                  "There are inherent risks associated with utilizing internet and SMS-based information / research dissemination services. Subscribers should understand that services may fail due to hardware, software or network issues.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        _Bullet(
          rich: [
            const TextSpan(
              text: "Delivery of messages to the customer’s handset is the ",
            ),
            TextSpan(
              text: "responsibility of the mobile network",
              style: _bold(context),
            ),
            const TextSpan(
              text:
                  ". SMS may be delayed or not delivered due to technical reasons. ",
            ),
            TextSpan(text: "www.pridecons.com", style: _bold(context)),
            const TextSpan(text: " cannot be held responsible."),
          ],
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
        _P(
          children: [
            TextSpan(text: "www.pridecons.com", style: _bold(context)),
            const TextSpan(
              text:
                  " expressly disclaims any implied warranties imputed by laws of any jurisdiction. We consider ourselves and intend to be subject only to the jurisdiction of the courts of ",
            ),
            TextSpan(text: "Indore, India", style: _bold(context)),
            const TextSpan(text: "."),
          ],
        ),
        const SizedBox(height: 8),
        _Bullet(
          rich: [
            const TextSpan(
              text:
                  "This site is specifically for users in the territory of India. Access by users outside India is not denied, but ",
            ),
            TextSpan(text: "www.pridecons.com", style: _bold(context)),
            const TextSpan(
              text:
                  " shall have no legal liabilities whatsoever under laws of any jurisdiction other than India.",
            ),
          ],
          smallDot: true,
        ),
        const _Bullet(
          text:
              "We reserve the right to change the site, disclaimers, terms and conditions at any time.",
          smallDot: true,
        ),
      ],
    );
  }
}

class _TradingRisk extends StatelessWidget {
  const _TradingRisk();

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final list = [
      "www.pridecons.com is not a qualified / registered financial advisor or broker dealer.",
      "You should consult a SEBI-registered investment advisor or qualified broker before making any investment or trading decisions.",
      "Do not make actual trades solely based on information, techniques or discussions on this site.",
      "Hypothetical / simulated performance results have inherent limitations and do not represent actual trading.",
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _P(
          children: [
            TextSpan(
              text:
                  "Stock / commodity trading is inherently risky. You agree to assume complete and full responsibility for the outcome of all trading decisions, including loss of capital.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        _P(
          children: [
            const TextSpan(
              text: "None of the calls, posts, comments or content on ",
            ),
            TextSpan(text: "www.pridecons.com", style: _bold(context)),
            const TextSpan(
              text:
                  " should be construed as an offer to buy / sell securities or as investment advice. All information is for ",
            ),
            TextSpan(
              text: "educational and informational",
              style: _bold(context),
            ),
            const TextSpan(text: " purposes only."),
          ],
        ),
        const SizedBox(height: 8),
        ...list.map((t) => _Bullet(text: t, smallDot: true)).toList(),
        const SizedBox(height: 10),

        // highlight note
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
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.35,
                      color: isDark
                          ? const Color(0xFFFCA5A5)
                          : const Color(0xFF991B1B),
                    ),
                    children: [
                      const TextSpan(
                        text:
                            "Profit / loss resulting from trading or investment is entirely borne by the client. Subscription fees once paid are ",
                      ),
                      const TextSpan(
                        text: "non-refundable",
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const TextSpan(text: "."),
                    ],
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

class _ChatRoom extends StatelessWidget {
  const _ChatRoom();

  @override
  Widget build(BuildContext context) {
    final list = [
      "We reserve the right to deny service to anyone.",
      "You, and not www.pridecons.com, assume the entire cost and risk of any trading you choose to undertake.",
      "Information and commentaries are guides only and must be evaluated along with your own research and experience.",
      "We do not represent ourselves as acting as investment advisor / manager for use of information in this service.",
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _P(
          children: [
            TextSpan(text: "www.pridecons.com", style: _bold(context)),
            const TextSpan(
              text:
                  " operates a real-time chat room / private forum for discussion of investing techniques. By accessing this, you agree that www.pridecons.com bears no liability for any postings on the website.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...list.map((t) => _Bullet(text: t, smallDot: true)).toList(),
      ],
    );
  }
}

class _AccuracyPerf extends StatelessWidget {
  const _AccuracyPerf();

  @override
  Widget build(BuildContext context) {
    final list = [
      "Information is gathered from various sources believed to be reliable, but accuracy is not guaranteed.",
      "Any prediction on market / stock direction may prove to be incorrect.",
      "Users are expected to cross-check information with other independent investment resources.",
      "Past performance is not an indicator of future returns.",
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _P(
          children: [
            TextSpan(text: "www.pridecons.com", style: _bold(context)),
            const TextSpan(
              text:
                  ", its management, associate companies and employees take no responsibility for veracity, validity or correctness of research recommendations or other information.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...list.map((t) => _Bullet(text: t, smallDot: true)).toList(),
      ],
    );
  }
}

class _ServiceAdvice extends StatelessWidget {
  const _ServiceAdvice();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _P(
          children: [
            const TextSpan(text: "Neither "),
            TextSpan(text: "www.pridecons.com", style: _bold(context)),
            const TextSpan(
              text:
                  " nor its principals, agents, associates or employees are licensed to provide investment advice. Nothing on the site should be taken as investment advice in any manner whatsoever.",
            ),
          ],
        ),
        const SizedBox(height: 8),
        _P(
          children: [
            const TextSpan(text: "Use all information only as a "),
            TextSpan(text: "starting point", style: _bold(context)),
            const TextSpan(
              text:
                  " for further independent research and for forming your own opinion regarding investments. By using this site, you agree that the service is used entirely at your own risk.",
            ),
          ],
        ),
      ],
    );
  }
}

/* ============================== HELPERS ============================== */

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
