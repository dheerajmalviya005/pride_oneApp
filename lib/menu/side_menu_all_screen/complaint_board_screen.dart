import 'dart:math';
import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_scaffold.dart';
import './data/complaint_board_data.dart';

class ComplaintBoardScreen extends StatelessWidget {
  const ComplaintBoardScreen({super.key});

  static const _MONTHLY_SUMMARY_LABELS = {"receivedFrom": "Received From", "pendingEndOfMonth": "Pending at End of Month", "received": "Received in Month", "resolved": "Resolved in Month", "totalPending": "Total Pending", "pendingMoreThan3Months": "> 3 Months Pending", "avgResolutionDays": "Avg. Resolution Time (Days)"};

  static const _MONTHLY_TREND_LABELS = {"month": "Month", "carriedForward": "Carried Forward", "received": "Received", "resolved": "Resolved", "pending": "Pending"};

  static const _ANNUAL_TREND_LABELS = {"year": "Year", "carriedForward": "Carried Forward", "received": "Received", "resolved": "Resolved", "pending": "Pending"};

  static const _COMPLIANCE_AUDIT_LABELS = {"financialYear": "Financial Year", "status": "Status", "remarks": "Remarks"};

  Map<String, dynamic> _pickTotalRow(List rows) {
    final total = rows.cast<Map>().firstWhere((r) => r["isTotal"] == true, orElse: () => rows.last as Map);
    return total.cast<String, dynamic>();
  }

  @override
  Widget build(BuildContext context) {
    final monthlySummary = ComplaintBoardData.monthlySummary;
    final monthlyTrend = ComplaintBoardData.monthlyTrend;
    final annualTrend = ComplaintBoardData.annualTrend;
    final complianceAudit = ComplaintBoardData.complianceAudit;

    final annualTotalRow = _pickTotalRow(annualTrend["rows"] as List);
    final monthlyGrandTotalRow = _pickTotalRow(monthlySummary["rows"] as List);

    final totalComplaints = (annualTotalRow["received"] ?? 0) as int;
    final pendingComplaints = (annualTotalRow["pending"] ?? 0) as int;
    final avgResolution = (monthlyGrandTotalRow["avgResolutionDays"] ?? 0) as int;

    return AppScaffold(
      title: "Complaint Board",
      menuKey: "complaint_board",
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 3, 14, 14),
          child: Column(
            children: [
              _HeaderCard(pageTitle: ComplaintBoardData.pageTitle, sectionTitle: ComplaintBoardData.sectionTitle, tagline: ComplaintBoardData.tagline, monthEnd: ComplaintBoardData.monthEnd),
              const SizedBox(height: 10),

              _StatsRow(totalComplaints: totalComplaints, pendingComplaints: pendingComplaints, avgResolution: avgResolution),
              const SizedBox(height: 10),

              _SectionCard(
                title: monthlySummary["heading"] as String,
                subtitle: "Summary of complaints across sources",
                child: Column(
                  children: [
                    _DataTable(columns: (monthlySummary["columns"] as List).cast<String>(), rows: (monthlySummary["rows"] as List).cast<Map<String, dynamic>>(), labels: _MONTHLY_SUMMARY_LABELS, alignRightKeys: const ["pendingEndOfMonth", "received", "resolved", "totalPending", "pendingMoreThan3Months", "avgResolutionDays"]),
                    _InfoNote(text: monthlySummary["note"] as String),
                  ],
                ),
              ),

              _SectionCard(
                title: monthlyTrend["heading"] as String,
                subtitle: "Financial Year ${(monthlyTrend["financialYear"] as String)}",
                child: Column(
                  children: [
                    _DataTable(columns: (monthlyTrend["columns"] as List).cast<String>(), rows: (monthlyTrend["rows"] as List).cast<Map<String, dynamic>>(), labels: _MONTHLY_TREND_LABELS, alignRightKeys: const ["carriedForward", "received", "resolved", "pending"]),
                    ...((monthlyTrend["notes"] as List).cast<String>().map((n) => _InfoNote(text: n))),
                  ],
                ),
              ),

              _SectionCard(
                title: annualTrend["heading"] as String,
                subtitle: "Year-wise status of complaints",
                child: Column(
                  children: [
                    _DataTable(columns: (annualTrend["columns"] as List).cast<String>(), rows: (annualTrend["rows"] as List).cast<Map<String, dynamic>>(), labels: _ANNUAL_TREND_LABELS, alignRightKeys: const ["carriedForward", "received", "resolved", "pending"]),
                    ...((annualTrend["notes"] as List).cast<String>().map((n) => _InfoNote(text: n))),
                  ],
                ),
              ),

              _SectionCard(
                title: complianceAudit["heading"] as String,
                subtitle: "SEBI Compliance Audit Status",
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(complianceAudit["reference"] as String, style: TextStyle(fontSize: 11, color: AppColors.textMuted(context), height: 1.35)),
                    const SizedBox(height: 10),
                    _DataTable(columns: (complianceAudit["columns"] as List).cast<String>(), rows: (complianceAudit["rows"] as List).cast<Map<String, dynamic>>(), labels: _COMPLIANCE_AUDIT_LABELS, alignRightKeys: const []),
                    ...((complianceAudit["notes"] as List).cast<String>().map((n) => _InfoNote(text: n))),
                  ],
                ),
              ),

              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }
}

/* ============================== UI PARTS ============================== */

class _HeaderCard extends StatelessWidget {
  final String pageTitle;
  final String sectionTitle;
  final String tagline;
  final String monthEnd;

  const _HeaderCard({required this.pageTitle, required this.sectionTitle, required this.tagline, required this.monthEnd});

  @override
  Widget build(BuildContext context) {
    final cardBg = AppColors.card(context).withOpacity(AppColors.isDark(context) ? 0.85 : 0.93);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border(context).withOpacity(0.6)),
        boxShadow: [BoxShadow(blurRadius: 12, offset: const Offset(0, 4), color: Colors.black.withOpacity(AppColors.isDark(context) ? 0.35 : 0.08))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pageTitle,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.text(context)),
          ),
          const SizedBox(height: 4),
          Text(
            sectionTitle,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text(context).withOpacity(0.90)),
          ),
          const SizedBox(height: 8),
          Text(tagline.toUpperCase(), style: TextStyle(fontSize: 11, letterSpacing: 0.7, color: AppColors.textMuted(context))),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(999)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Month End:", style: TextStyle(fontSize: 11, color: AppColors.textMuted(context))),
                const SizedBox(width: 6),
                Text(
                  monthEnd,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.text(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final int totalComplaints;
  final int pendingComplaints;
  final int avgResolution;

  const _StatsRow({required this.totalComplaints, required this.pendingComplaints, required this.avgResolution});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatChip(label: "Total Complaints (FY)", value: "$totalComplaints"),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatChip(label: "Pending Complaints", value: "$pendingComplaints"),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatChip(label: "Avg. Resolution (Days)", value: "$avgResolution"),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final cardBg = AppColors.card(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border(context).withOpacity(0.6)),
        boxShadow: [BoxShadow(blurRadius: 6, offset: const Offset(0, 2), color: Colors.black.withOpacity(AppColors.isDark(context) ? 0.25 : 0.05))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(999)),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: AppColors.textMuted(context)),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.text(context)),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const _SectionCard({required this.title, this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    final cardBg = AppColors.card(context).withOpacity(AppColors.isDark(context) ? 0.92 : 0.96);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border(context).withOpacity(0.6)),
        boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0, 3), color: Colors.black.withOpacity(AppColors.isDark(context) ? 0.28 : 0.05))],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.text(context).withOpacity(0.9)),
                    ),
                    if (subtitle != null) ...[const SizedBox(height: 4), Text(subtitle!, style: TextStyle(fontSize: 11, color: AppColors.textMuted(context)))],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(999)),
                child: const Text(
                  "Updated",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white, // ✅ no AppColors.buttonText
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _InfoNote extends StatelessWidget {
  final String text;
  const _InfoNote({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text("• $text", style: TextStyle(fontSize: 10.5, color: AppColors.textMuted(context), height: 1.35)),
    );
  }
}

class _DataTable extends StatelessWidget {
  final List<String> columns;
  final List<Map<String, dynamic>> rows;
  final Map<String, String> labels;
  final List<String> alignRightKeys;

  const _DataTable({required this.columns, required this.rows, required this.labels, required this.alignRightKeys});

  bool _isWideKey(String k) => k == "receivedFrom" || k == "month" || k == "year" || k == "financialYear";

  @override
  Widget build(BuildContext context) {
    final border = AppColors.border(context).withOpacity(0.6);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // header row
          Container(
            color: AppColors.primary.withOpacity(0.10),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: columns.map((k) {
                final flex = _isWideKey(k) ? 3 : 2;
                return Expanded(
                  flex: flex,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      labels[k] ?? k,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.text(context).withOpacity(0.9)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // body
          ...List.generate(rows.length, (idx) {
            final row = rows[idx];
            final isTotal = row["isTotal"] == true;
            final striped = idx % 2 == 0;

            Color bg = AppColors.card(context);
            if (!AppColors.isDark(context) && striped) bg = const Color(0xFFFAFAFA);
            if (AppColors.isDark(context) && striped) bg = AppColors.darkSurface.withOpacity(0.65);
            if (isTotal) bg = AppColors.primary.withOpacity(0.12);

            return Container(
              color: bg,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: columns.map((k) {
                  final flex = _isWideKey(k) ? 3 : 2;
                  final isRight = alignRightKeys.contains(k);
                  final v = row[k];

                  return Expanded(
                    flex: flex,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        v?.toString() ?? "",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: isRight ? TextAlign.right : TextAlign.left,
                        style: TextStyle(fontSize: 10.5, fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600, color: isTotal ? AppColors.text(context) : AppColors.text(context).withOpacity(0.9)),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }
}
