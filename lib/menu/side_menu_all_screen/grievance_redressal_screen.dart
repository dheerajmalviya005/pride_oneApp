// lib/screens/grievance/grievance_redressal_screen.dart
import 'package:flutter/material.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../core/constants/assets.dart';

class GrievanceRedressalScreen extends StatefulWidget {
  const GrievanceRedressalScreen({super.key});

  @override
  State<GrievanceRedressalScreen> createState() =>
      _GrievanceRedressalScreenState();
}

class _GrievanceRedressalScreenState extends State<GrievanceRedressalScreen> {
  String openId = "1";

  static const List<Map<String, dynamic>> contacts = [
    {
      "id": "1",
      "designation": "Customer Care",
      "person": "Ms. ANJALI",
      "details": {
        "address": "VADODARA, GUJARAT",
        "phone": "+91 9998138139",
        "email": "compliance@pridecons.com",
        "hours": "Mon–Fri 10:00 AM – 05:00 PM",
      },
    },
    {
      "id": "2",
      "designation": "Head of Customer Care",
      "person": "--",
      "details": {
        "address": "--",
        "phone": "--",
        "email": "--",
        "hours": "--",
      },
    },
    {
      "id": "3",
      "designation": "Compliance Officer",
      "person": "Mr. AJAY KUMAR",
      "details": {
        "address": "VADODARA, GUJARAT",
        "phone": "+91 9998138139",
        "email": "compliance@pridecons.com",
        "hours": "Mon–Fri 10:00 AM – 05:00 PM",
      },
    },
    {
      "id": "4",
      "designation": "CEO",
      "person": "--",
      "details": {
        "address": "--",
        "phone": "--",
        "email": "--",
        "hours": "--",
      },
    },
    {
      "id": "5",
      "designation": "Principal Officer",
      "person": "Ms. APEKSHA BANSAL",
      "details": {
        "address": "VADODARA, GUJARAT",
        "phone": "+91 9998138139",
        "email": "compliance@pridecons.com",
        "hours": "Mon–Fri 09:00 AM – 05:00 PM",
      },
    },
  ];

  static const List<Map<String, String>> escalationSteps = [
    {
      "step": "Step-1",
      "title": "Initial Contact",
      "desc":
          "Start by reaching out to our Customer Care team. They are equipped to assist with most issues and will strive to resolve your concern at the earliest.",
      "time": "1-2 days",
    },
    {
      "step": "Step-2",
      "title": "Escalation to Head of Customer Care",
      "desc":
          "If the issue is not resolved at the first level, it may be escalated to the Head of Customer Care for further review and support.",
      "time": "",
    },
    {
      "step": "Step-3",
      "title": "Escalation to Compliance Officer",
      "desc":
          "If you still remain unsatisfied, the matter may be escalated to the Compliance Officer for formal examination and resolution.",
      "time": "",
    },
    {
      "step": "Step-4",
      "title": "Escalation to Principal Officer",
      "desc":
          "If the grievance continues, it may be escalated to the Principal Officer for a higher-level review.",
      "time": "",
    },
    {
      "step": "Step-5",
      "title": "Final Escalation to CEO",
      "desc":
          "If required, the final internal escalation may be made to the CEO for review and closure.",
      "time": "",
    },
  ];

  void toggle(String id) {
    setState(() => openId = (openId == id) ? "" : id);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: "Grievance Redressal",
      menuKey: "grievance_redressal",
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "We aim to resolve all grievances within 21 working days from date of receipt",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text(context),
                ),
              ),
              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                height: 140,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    AppAssets.grievance,
                    width: double.infinity,
                    height: 140,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: BoxDecoration(
                        color: AppColors.card(context),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border(context)),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        "Image not found",
                        style: TextStyle(
                          color: AppColors.textMuted(context),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Text(
                "Contact Information",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text(context),
                ),
              ),
              const SizedBox(height: 6),

              Text(
                "If you have a grievance, you can reach out to our Support Team for assistance.",
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: AppColors.textMuted(context),
                ),
              ),
              const SizedBox(height: 10),

              ...contacts.map((c) {
                final id = c["id"].toString();
                final isOpen = openId == id;
                final designation = (c["designation"] ?? "").toString();
                final person = (c["person"] ?? "").toString();
                final details = c["details"] as Map<String, dynamic>?;

                final phone = (details?["phone"] ?? "").toString();

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.border(context),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () => toggle(id),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              AnimatedRotation(
                                turns: isOpen ? 0.25 : 0.0,
                                duration: const Duration(milliseconds: 180),
                                child: Icon(
                                  AppIcons.materialChevronRightRounded,
                                  size: 28,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 12,
                                child: Text(
                                  designation,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text(context),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 10,
                                child: Text(
                                  person,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text(context),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 10,
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    phone,
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.text(context),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (isOpen && details != null) ...[
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Column(
                            children: [
                              _RowLabel(
                                label: "Address",
                                value: (details["address"] ?? "").toString(),
                              ),
                              _RowLabel(
                                label: "Contact No.",
                                value: (details["phone"] ?? "").toString(),
                              ),
                              _RowLabel(
                                label: "Email ID",
                                value: (details["email"] ?? "").toString(),
                                isLink:
                                    (details["email"] ?? "").toString() != "--",
                                onTap:
                                    (details["email"] ?? "").toString() == "--"
                                        ? null
                                        : () {
                                          _showOpenSnack(
                                            context,
                                            "mailto:${(details["email"] ?? "").toString()}",
                                          );
                                        },
                              ),
                              _RowLabel(
                                label: "Working Hours",
                                value: (details["hours"] ?? "").toString(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),

              const SizedBox(height: 8),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.card(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border(context)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ContactMiniRow(
                      label: "Phone",
                      value: "+91 9998138139",
                    ),
                    const SizedBox(height: 8),
                    _ContactMiniRow(
                      label: "Email",
                      value: "compliance@pridecons.com",
                    ),
                    const SizedBox(height: 8),
                    _ContactMiniRow(
                      label: "Address",
                      value: "Vadodara, Gujarat",
                    ),
                    const SizedBox(height: 8),
                    _ContactMiniRow(
                      label: "Hours",
                      value: "Mon–Fri (Business Hours)",
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              Text(
                "The abovementioned details would facilitate the complainants to approach the concerned RA before filing a complaint to SEBI.",
                style: TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: AppColors.textMuted(context),
                ),
              ),

              const SizedBox(height: 18),

              Text(
                "Escalation Process",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text(context),
                ),
              ),
              const SizedBox(height: 6),

              Text(
                "This process ensures that your concerns are escalated to the appropriate personnel at every stage, guaranteeing a fair and prompt resolution.",
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: AppColors.textMuted(context),
                ),
              ),
              const SizedBox(height: 12),

              ...escalationSteps.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                return _EscalationCard(
                  number: "${index + 1}",
                  step: item["step"] ?? "",
                  title: item["title"] ?? "",
                  desc: item["desc"] ?? "",
                  time: item["time"] ?? "",
                );
              }),

              const SizedBox(height: 18),

              Text(
                "Grievance Redressal Process",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text(context),
                ),
              ),
              const SizedBox(height: 12),

              _ProcessSection(
                title: "Core Principles",
                bullets: const [
                  "We believe that investor service is a vital element for sustained business growth and we want to ensure that our investors receive exemplary service across different touch points.",
                  "Prompt and efficient service is essential for retaining existing relationships and therefore investor satisfaction becomes critical to us, especially since we follow the Direct-to-Investor model.",
                  "Investors will be treated fairly at all times.",
                  "Complaints raised by investors will be dealt with courtesy and in a timely manner.",
                  "Queries and complaints will be treated efficiently and fairly.",
                  "The investment advisor and employees work in good faith and without prejudice towards the interests of the investors.",
                ],
              ),

              const SizedBox(height: 12),

              _ProcessSection(
                title: "Grievance Redressal Mechanism",
                bullets: const [
                  "Client queries or complaints may arise due to lack of understanding or a deficiency of service experienced by clients.",
                  "Deficiency of service may include lack of explanation, clarifications, or understanding which escalates into shortfalls in expected delivery standards.",
                  "Clients can seek clarification to their query and may make a complaint in writing, orally or telephonically.",
                  "A letter may also be written with their query / complaint and posted at our Vadodara office.",
                  "Clients can write to the Research Analyst if they do not receive a response within 10 business days.",
                  "If still unsatisfied, they can lodge a grievance with SEBI at http://scores.gov.in",
                  "ODR Portal can be accessed at https://smartodr.in/ as per SEBI circular on Online Resolution of Disputes.",
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowLabel extends StatelessWidget {
  final String label;
  final String value;
  final bool isLink;
  final VoidCallback? onTap;

  const _RowLabel({
    required this.label,
    required this.value,
    this.isLink = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.primary;
    final sub = AppColors.textMuted(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 98,
              child: Text(
                "$label :",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: isLink ? accent : sub,
                  decoration: isLink ? TextDecoration.underline : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactMiniRow extends StatelessWidget {
  final String label;
  final String value;

  const _ContactMiniRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 62,
          child: Text(
            "$label :",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.text(context),
            ),
          ),
        ),
      ],
    );
  }
}

class _EscalationCard extends StatelessWidget {
  final String number;
  final String step;
  final String title;
  final String desc;
  final String time;

  const _EscalationCard({
    required this.number,
    required this.step,
    required this.title,
    required this.desc,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              number,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text(context),
                  ),
                ),
                if (desc.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    desc,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      color: AppColors.textMuted(context),
                    ),
                  ),
                ],
                if (time.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      "$time • Typical resolution time",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text(context),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProcessSection extends StatelessWidget {
  final String title;
  final List<String> bullets;

  const _ProcessSection({required this.title, required this.bullets});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.text(context),
            ),
          ),
          const SizedBox(height: 10),
          ...bullets.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                "• $b",
                style: TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: AppColors.textMuted(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _showOpenSnack(BuildContext context, String url) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text("Open: $url")));
}