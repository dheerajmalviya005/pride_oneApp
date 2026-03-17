import 'dart:math';
import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_scaffold.dart';

class DisclosureScreen extends StatelessWidget {
  const DisclosureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final maxW = min(520.0, MediaQuery.of(context).size.width);

    return AppScaffold(
      title: "Disclosure",
      menuKey: "disclosure",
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
                children: const [
                  _HeroCard(),
                  SizedBox(height: 10),
                  _TopTabs(),
                  SizedBox(height: 10),
                  _InfoStrip(),
                  SizedBox(height: 12),

                  _Card(child: _SummarySnapshot()),

                  _Card(
                    header: _SectionHeader(
                      title: "Research Analyst & Firm",
                      chipIcon: AppIcons.userCheck,
                      chipText: "Profile",
                      chipBg: Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: _ResearchAnalystFirm(),
                  ),

                  _Card(
                    header: _SectionHeader(
                      title: "Disciplinary History & Associates",
                      chipIcon: AppIcons.checkCircle,
                      chipText: "Clean record",
                      chipBg: Color(0xFFDCFCE7),
                      chipFg: Color(0xFF16A34A),
                    ),
                    child: _DisciplinaryAssociates(),
                  ),

                  _Card(
                    header: _SectionHeader(
                      title: "Conflicts of Interest & Compensation",
                      chipIcon: AppIcons.alertOctagon,
                      chipText: "Disclosures",
                      chipBg: Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: _ConflictsCompensation(),
                  ),

                  _Card(
                    header: _SectionHeader(
                      title: "Ownership & Material Conflicts of Interest",
                    ),
                    child: _OwnershipMaterialConflicts(),
                  ),

                  _Card(
                    header: _SectionHeader(
                      title: "Compensation (Public Appearance)",
                    ),
                    child: _CompensationPublicAppearance(),
                  ),

                  _Card(
                    header: _SectionHeader(
                      title: "Definitions of Terms Used",
                      chipIcon: AppIcons.bookOpen,
                      chipText: "Glossary",
                      chipBg: Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: _DefinitionsTable(),
                  ),

                  _Card(
                    header: _SectionHeader(
                      title: "Access to Security Information",
                    ),
                    child: _AccessToSecurityInfo(),
                  ),

                  _Card(
                    header: _SectionHeader(
                      title: "Contact & Registered Office",
                    ),
                    child: _ContactOffice(),
                  ),

                  _WarningCard(),
                  _DisclaimerCard(),

                  SizedBox(height: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/* ============================== HERO ============================== */

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryAlt],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.45)),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            offset: const Offset(0, 6),
            color: Colors.black.withOpacity(0.16),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.18),
              borderRadius: BorderRadius.circular(21),
            ),
            alignment: Alignment.center,
            child: Icon(AppIcons.fileText, size: 22, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Research Analyst Disclosure",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.lightText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Prepared as per SEBI (Research Analyst) Regulations, 2014.",
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.35,
                    color: AppColors.lightTextMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Research Analyst: Ms. APEKSHA BANSAL\nPride Trading Consultancy Private Limited",
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.35,
                    color: AppColors.lightTextMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================== TOP TABS ============================== */

class _TopTabs extends StatelessWidget {
  const _TopTabs();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        _TabChip(text: "Summary", active: true),
        SizedBox(width: 8),
        _TabChip(text: "Details"),
        SizedBox(width: 8),
        _TabChip(text: "Definitions"),
      ],
    );
  }
}

class _TabChip extends StatelessWidget {
  final String text;
  final bool active;
  const _TabChip({required this.text, this.active = false});

  @override
  Widget build(BuildContext context) {
    final bg = active
        ? AppColors.primary
        : (AppColors.isDark(context)
              ? AppColors.darkSurface
              : const Color(0xFFFFFBEB));
    final bd = active ? AppColors.primary : AppColors.border(context);
    final fg = active ? AppColors.white : AppColors.textMuted(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: bd.withOpacity(active ? 1 : 0.7)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

/* ============================== INFO STRIP ============================== */

class _InfoStrip extends StatelessWidget {
  const _InfoStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.isDark(context)
            ? const Color(0xFF1E293B)
            : const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.isDark(context)
              ? const Color(0xFF334155)
              : const Color(0xFFFED7AA),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(AppIcons.info, size: 14, color: AppColors.primary),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              "This document helps prospective clients make an informed decision before availing Research & Recommendation Services.",
              style: TextStyle(
                fontSize: 11,
                height: 1.35,
                color: AppColors.text(context),
              ),
            ),
          ),
        ],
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
      margin: const EdgeInsets.only(bottom: 12),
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
                ? Colors.black.withOpacity(0.20)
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
    final resolvedChipBg =
        chipBg ??
        (AppColors.isDark(context)
            ? AppColors.darkSurface
            : const Color(0xFFFEF3C7));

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

/* ============================== CONTENT SECTIONS ============================== */

class _SummarySnapshot extends StatelessWidget {
  const _SummarySnapshot();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Summary Snapshot",
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.text(context),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "Key regulatory and disclosure information at a glance.",
          style: TextStyle(fontSize: 11, color: AppColors.textMuted(context)),
        ),
        const SizedBox(height: 10),

        // table
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border(context)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: const [
              _TableRow2(isHeader: true, left: "Item", right: "Details"),
              _TableRow2(
                left: "SEBI Registration",
                right:
                    "INH000010362\nRegistered as Research Analyst on 21 Oct 2022.",
              ),
              _TableRow2(left: "Associates", right: "No associates."),
              _TableRow2(
                left: "Disciplinary History",
                right:
                    "No penalties / directions issued by SEBI. No material litigations or regulatory actions.",
              ),
              _TableRow2(
                isLast: true,
                left: "Conflicts & Compensation",
                right:
                    "No material conflicts of interest or compensation from subject companies as per disclosures below.",
                strongRight: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TableRow2 extends StatelessWidget {
  final bool isHeader;
  final bool isLast;
  final bool strongRight;
  final String left;
  final String right;

  const _TableRow2({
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
              ? const Color(0xFF2A2412)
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

class _ResearchAnalystFirm extends StatelessWidget {
  const _ResearchAnalystFirm();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _P(
          text:
              "The particulars given in this Disclosure Document have been prepared in accordance with SEBI (Research Analyst) Regulations, 2014.",
        ),
        const SizedBox(height: 8),
        const _P(
          text:
              "The purpose of this document is to provide essential information about the Research and Recommendation Services in a manner to assist and enable the prospective client / client in making an informed decision for engaging in such services before investing.",
        ),
        const SizedBox(height: 10),

        // block title row
        Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.isDark(context)
                    ? AppColors.darkSurface
                    : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(
                AppIcons.briefcase,
                size: 11,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              "History, Present Business & Background",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.text(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const _P(
          text:
              "Research Analyst is registered with SEBI as Research Analyst with Registration No. INH000010362. The firm obtained its registration on 21 October 2022 and is engaged in Research and Recommendation Services.",
        ),
        const SizedBox(height: 8),
        const _P(
          text:
              "The focus of the Research Analyst is to provide research and recommendations services to the clients. The Analyst aligns its interests with those of the client and seeks to provide the best suited services.",
        ),
        const SizedBox(height: 8),
        const _P(
          text:
              "Terms and conditions of Research and Recommendation Services are detailed in the Terms and Conditions document. Clients are requested to refer to the same for complete details.",
        ),
      ],
    );
  }
}

class _DisciplinaryAssociates extends StatelessWidget {
  const _DisciplinaryAssociates();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        _P(
          text:
              "No penalties / directions have been issued by SEBI under the SEBI Act or Regulations made thereunder against the Research Analyst relating to Research Analyst services.",
        ),
        SizedBox(height: 8),
        _P(
          text:
              "There are no pending material litigations or legal proceedings, findings of inspections or investigations for which action has been taken or initiated by any regulatory authority against the Research Analyst or its employees.",
        ),
        _Bullet(text: "Details of associates: No associates."),
      ],
    );
  }
}

class _ConflictsCompensation extends StatelessWidget {
  const _ConflictsCompensation();

  @override
  Widget build(BuildContext context) {
    const subjectCompanies = [
      "Research Analyst or its employee or its associates have not received any compensation from the subject company in past 12 months.",
      "They have not managed or co-managed the public offering of the subject company in past 12 months.",
      "They have not received compensation for investment banking, merchant banking or brokerage services from the subject company in past 12 months.",
      "They have not received any compensation for products or services other than those mentioned above from the subject company in past 12 months.",
      "They have not received any compensation or other benefits from the subject company or any third party in connection with the research report / recommendation.",
      "The subject company was not a client of the Research Analyst or its employee or associates during twelve months preceding the date of distribution of the research report.",
      "The Research Analyst or its employee or its associates has not served as an officer, director or employee of the subject company.",
      "The Research Analyst has not been engaged in market making activity of the subject company.",
    ];

    const analystLevel = [
      "The analyst may have holding or position in the securities recommended herein.",
      "The analyst has no connection or association of any sort with any issuer of products/ securities recommended herein.",
      "The analyst has no actual or potential conflicts of interest arising from any connection to or association with any issuer of products/ securities that might compromise its objectivity.",
      "The analyst has not received any kind of remuneration or consideration from the products/ securities recommended herein.",
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _P(
          text:
              "The Research Analyst may have financial interest or actual / beneficial ownership in the securities recommended in its personal portfolio. Details of the same, if any, are disclosed at the time of specific advice.",
        ),
        const SizedBox(height: 8),
        const _P(
          text:
              "There are no actual or potential conflicts of interest arising from any connection to or association with any issuer of products/ securities, including any material information or facts that might compromise its objectivity or independence. Any such conflict, if it arises, shall be disclosed to the client as and when it arises.",
        ),
        const SizedBox(height: 10),
        Text(
          "With respect to subject companies:",
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppColors.text(context),
          ),
        ),
        const SizedBox(height: 6),
        ...subjectCompanies
            .map((t) => const _Bullet.smallDot(text: ""))
            .toList(),
        ...subjectCompanies
            .map((t) => _Bullet(text: t, smallDot: true))
            .toList(),
        const SizedBox(height: 10),
        Text(
          "General analyst-level disclosures:",
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppColors.text(context),
          ),
        ),
        const SizedBox(height: 6),
        ...analystLevel.map((t) => _Bullet(text: t, smallDot: true)).toList(),
      ],
    );
  }
}

class _OwnershipMaterialConflicts extends StatelessWidget {
  const _OwnershipMaterialConflicts();

  @override
  Widget build(BuildContext context) {
    const list = [
      "The Research Analyst or his relatives or associates do not have financial interest in the subject company.",
      "The Research Analyst or his relatives or associates do not have actual/beneficial ownership of one per cent or more securities of the subject company, at the end of the month immediately preceding the date of publication of the research report.",
      "The Research Analyst or his relatives or associates do not have any other material conflict of interest at the time of publication of the research report.",
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: list.map((t) => _Bullet(text: t)).toList(),
    );
  }
}

class _CompensationPublicAppearance extends StatelessWidget {
  const _CompensationPublicAppearance();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        _Bullet.rich(
          children: [
            TextSpan(
              text:
                  "Whether it or its associates have received any compensation from the subject company in the past twelve months – ",
            ),
            TextSpan(
              text: "No",
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            TextSpan(text: "."),
          ],
        ),
        _Bullet.rich(
          children: [
            TextSpan(
              text:
                  "Whether the subject company is or was a client during twelve months preceding the date of distribution of the research report – ",
            ),
            TextSpan(
              text: "No",
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            TextSpan(text: "."),
          ],
        ),
      ],
    );
  }
}

class _DefinitionsTable extends StatelessWidget {
  const _DefinitionsTable();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: const [
          _DefRow(isHeader: true, term: "Term", meaning: "Meaning"),
          _DefRow(
            term: "Buy",
            meaning:
                "Stock recommended to be bought at market price or within price band mentioned. Orders to be executed at CMP or within specified band.",
          ),
          _DefRow(
            term: "Sell / Target",
            meaning:
                "Price at which the stock must be sold. Stocks reaching / trading above target should be exited around target or within price band mentioned.",
          ),
          _DefRow(
            term: "Hold",
            meaning:
                "No exit required. Stock may be held if target not achieved or stop loss not hit, or where further upside is expected.",
          ),
          _DefRow(
            isLast: true,
            strong: true,
            term: "Stop Loss",
            meaning:
                "Price at which the stock must be exited due to adverse move. If stock trades at / below stop loss level near close, it must be exited. Intra-day spikes may be evaluated at close before exit.",
          ),
        ],
      ),
    );
  }
}

class _DefRow extends StatelessWidget {
  final bool isHeader;
  final bool isLast;
  final bool strong;
  final String term;
  final String meaning;

  const _DefRow({
    this.isHeader = false,
    this.isLast = false,
    this.strong = false,
    required this.term,
    required this.meaning,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isHeader
        ? (AppColors.isDark(context)
              ? const Color(0xFF1E293B)
              : const Color(0xFFF3F4F6))
        : isLast
        ? (AppColors.isDark(context)
              ? const Color(0xFF2A2412)
              : const Color(0xFFFFF7ED))
        : AppColors.card(context);

    return Container(
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          bottom: BorderSide(
            color: isLast ? Colors.transparent : AppColors.border(context),
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 8,
            child: Text(
              term,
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
            flex: 20,
            child: Text(
              meaning,
              style: TextStyle(
                fontSize: 11,
                height: 1.35,
                fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
                color: strong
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

class _AccessToSecurityInfo extends StatelessWidget {
  const _AccessToSecurityInfo();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _P(
          text:
              "To access key features of the securities, particularly performance track record, please refer to the following official exchange websites:",
        ),
        const SizedBox(height: 8),
        _LinkBullet(text: "www.bseindia.com"),
        _LinkBullet(text: "www.nseindia.com"),
      ],
    );
  }
}

class _LinkBullet extends StatelessWidget {
  final String text;
  const _LinkBullet({required this.text});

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
            margin: const EdgeInsets.only(top: 6, right: 8),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                height: 1.35,
                color: Color(0xFF1D4ED8),
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactOffice extends StatelessWidget {
  const _ContactOffice();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _P(
          text:
              "PRIDE TRADING CONSULTANCY PRIVATE LIMITED\n410-411 Serene Centrum, Gotri Road\nVadodara, Gujarat – 390021",
        ),
        const SizedBox(height: 10),
        const _Bullet.rich(
          smallDot: true,
          children: [
            TextSpan(text: "Compliance Officer: "),
            TextSpan(
              text: "Mr. Ajay Aarya",
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const _Bullet.rich(
          smallDot: true,
          children: [
            TextSpan(text: "Contact: "),
            TextSpan(
              text: "+91-9981919424",
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const _Bullet.rich(
          smallDot: true,
          children: [
            TextSpan(text: "Email: "),
            TextSpan(
              text: "compliance@pridecons.com",
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ],
    );
  }
}

class _WarningCard extends StatelessWidget {
  const _WarningCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.isDark(context)
            ? const Color(0xFF2A1616)
            : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.isDark(context)
              ? const Color(0xFF6B2C2C)
              : const Color(0xFFFCA5A5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              AppIcons.alertTriangle,
              size: 18,
              color: const Color(0xFFB91C1C),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "“Investments in securities market are subject to market risks. Read all the related documents carefully before investing”.",
              style: TextStyle(
                fontSize: 11,
                height: 1.45,
                color: AppColors.isDark(context)
                    ? const Color(0xFFFCA5A5)
                    : const Color(0xFF991B1B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DisclaimerCard extends StatelessWidget {
  const _DisclaimerCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.isDark(context)
            ? const Color(0xFF0F1A2B)
            : const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.isDark(context)
              ? const Color(0xFF274060)
              : const Color(0xFFBFDBFE),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(AppIcons.shield, size: 16, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "“Registration granted by SEBI, membership of a SEBI recognized supervisory body (if any) and certification from NISM in no way guarantee performance of the intermediary or provide any assurance of returns to investors.”",
              style: TextStyle(
                fontSize: 11,
                height: 1.45,
                color: AppColors.isDark(context)
                    ? const Color(0xFF93C5FD)
                    : const Color(0xFF1E3A8A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================== HELPERS ============================== */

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
  final String? text;
  final List<InlineSpan>? children;
  final bool smallDot;

  const _Bullet({this.text, this.children, this.smallDot = false});

  const _Bullet.smallDot({required String text})
    : text = text,
      children = null,
      smallDot = true;

  const _Bullet.rich({
    required List<InlineSpan> children,
    this.smallDot = false,
  }) : children = children,
       text = null;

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
            child: children != null
                ? RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: AppColors.text(context),
                      ),
                      children: children!,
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
