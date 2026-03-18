// lib/screens/investor_charter/investor_charter_screen.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/colors.dart';
import '../../widgets/app_scaffold.dart';

class InvestorCharterScreen extends StatelessWidget {
  const InvestorCharterScreen({super.key});

  static const List<Map<String, dynamic>> investorCharterData = [
    {
      "id": "A",
      "title": "Investor Charter – Research Analyst",
      "introTitle": "Invest with Knowledge & Safety",
      "intro":
          "This Investor Charter lays down the rights, responsibilities and grievance redressal mechanism for investors dealing with Pride Trading Consultancy Pvt. Ltd. (Research Analyst).",
      "sections": [
        {
          "subtitle": "Vision",
          "content":
              "Invest with knowledge & safety. To empower investors to make informed, risk-aware investment decisions.",
        },
        {
          "subtitle": "Mission",
          "content":
              "Every investor should be able to invest in the right products based on their needs, monitor progress towards goals and enjoy financial wellness.",
        },
      ],
    },
    {
      "id": "B",
      "title": "Business Transacted by the Research Analyst",
      "introTitle": "How we work for investors",
      "bullets": [
        "To publish research reports based on the research activities of the Research Analyst.",
        "To provide an independent, unbiased view on securities.",
        "To offer unbiased recommendations while disclosing any financial interest in recommended securities.",
        "To provide research recommendations based on analysis of publicly available information and known observations.",
        "To conduct audit of processes and compliances annually.",
        "To ensure all advertisements adhere to the Advertisement Code for Research Analysts.",
        "To maintain records of interactions with all clients and prospective clients where research services were discussed.",
      ],
    },
    {
      "id": "C",
      "title": "Services Provided to Investors",
      "introTitle": "Onboarding, disclosures and conduct",
      "sections": [
        {
          "subtitle": "Onboarding of Clients",
          "bullets": [
            "Sharing of terms and conditions of research services.",
            "Completing KYC of fee-paying clients.",
          ],
        },
        {
          "subtitle": "Disclosure to Clients",
          "bullets": [
            "Disclose all material information required for an informed decision – business activity, disciplinary history, terms of research services, associates, risks and conflicts of interest.",
            "Disclose the extent of use of Artificial Intelligence tools in providing research services.",
            "When distributing third-party research reports, disclose material conflict of interest of such third-party provider or provide web address to the relevant disclosures.",
            "Disclose any conflict of interest between research services and other activities of the Research Analyst.",
            "Distribute research reports and recommendations without discrimination.",
            "Maintain confidentiality until research report is made available in the public domain.",
            "Respect data privacy rights of clients and protect against unauthorised use of confidential information.",
            "Disclose timelines for services and ensure adherence.",
            "Provide clear guidance and adequate caution notices for complex and high-risk products/services.",
            "Treat all clients with honesty and integrity.",
            "Ensure confidentiality of client information except when required by law or with client consent.",
          ],
        },
      ],
    },
    {
      "id": "D",
      "title": "Grievance Redressal Mechanism",
      "introTitle": "How investors can raise and resolve complaints",
      "content":
          "Investors can lodge complaints/grievances against the Research Analyst using the following modes:",
      "bullets": [
        "Directly with the Research Analyst – grievances shall be addressed immediately, but not later than 21 days from receipt.",
        "On SCORES 2.0 – SEBI’s web-based centralized grievance redressal system.",
        "First review by the designated body (RAASB) followed by second review by SEBI, wherever applicable.",
        "Email to the designated email ID of RAASB for grievances.",
        "If not satisfied with the resolution, complaint can be filed on SMARTODR platform for online conciliation or arbitration.",
      ],
      "links": [
        "https://scores.sebi.gov.in",
      ],
      "addressTitle": "Physical complaints may be sent to:",
      "addressLines": [
        "Office of Investor Assistance and Education,",
        "Securities and Exchange Board of India,",
        "SEBI Bhavan, Plot No. C4-A, ‘G’ Block,",
        "Bandra-Kurla Complex, Bandra (E),",
        "Mumbai - 400 051",
      ],
    },
    {
      "id": "E",
      "title": "Rights of Investors",
      "introTitle": "What every investor is entitled to",
      "content":
          "As an investor dealing with a SEBI-registered Research Analyst, you have the following rights:",
      "bullets": [
        "Right to Privacy and Confidentiality",
        "Right to Transparent Practices",
        "Right to Fair and Equitable Treatment",
        "Right to Adequate Information",
        "Right to Initial and Continuing Disclosure",
        "Right to receive information about all statutory and regulatory disclosures",
        "Right to Fair & True Advertisement",
        "Right to Awareness about Service Parameters and Turnaround Times",
        "Right to be informed of the timelines for each service",
        "Right to be Heard and Satisfactory Grievance Redressal",
        "Right to have timely redressal",
        "Right to Exit from financial product or service in accordance with agreed terms",
        "Right to receive clear guidance and caution notice when dealing in complex and high-risk financial products and services",
        "Right to access services suitably even if differently abled (vulnerable consumers)",
        "Right to provide feedback on financial products and services used",
        "Right against coercive, unfair, and one-sided clauses in financial agreements",
      ],
    },
    {
      "id": "F",
      "title": "Expectations from Investors",
      "introTitle": "Responsible investing – Do’s and Don’ts",
      "sections": [
        {
          "subtitle": "Do’s – Good Practices",
          "bullets": [
            "Always deal with SEBI registered Research Analyst.",
            "Ensure that the Research Analyst has a valid registration certificate.",
            "Check for SEBI registration number and verify in SEBI Registered Research Analysts List.",
            "Always pay attention towards disclosures made in the research reports before investing.",
            "Pay your Research Analyst through banking channels only and maintain duly signed receipts with payment details.",
            "You may pay fees through Centralized Fee Collection Mechanism (CeFCoM) of RAASB, if opted by the Research Analyst. (For fee-paying clients).",
            "Before buying/selling securities or applying in public offer, check the research recommendation by your Research Analyst.",
            "Ask all relevant questions and clear your doubts with your Research Analyst before acting on recommendations.",
            "Seek clarifications and guidance, especially for complex and high-risk financial products and services.",
            "Be aware that you have the right to stop availing the service of a Research Analyst as per agreed terms.",
            "Be aware that you have the right to provide feedback to your Research Analyst.",
            "Be aware that you will not be bound by any clause that contravenes any regulatory provisions.",
            "Inform SEBI about any Research Analyst offering assured or guaranteed returns.",
          ],
        },
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: "Investor Charter",
      menuKey: "investor_charter",
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 70),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: investorCharterData.map((section) {
              final String id = (section["id"] ?? "").toString();
              final String title = (section["title"] ?? "").toString();
              final String? introTitle = section["introTitle"]?.toString();
              final String? intro = section["intro"]?.toString();
              final String? content = section["content"]?.toString();
              final List<dynamic>? sections = section["sections"] as List<dynamic>?;
              final List<dynamic>? bullets = section["bullets"] as List<dynamic>?;
              final List<dynamic>? links = section["links"] as List<dynamic>?;
              final String? addressTitle = section["addressTitle"]?.toString();
              final List<dynamic>? addressLines =
                  section["addressLines"] as List<dynamic>?;

              return Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "$id. ",
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          TextSpan(
                            text: title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.text(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    if (introTitle != null && introTitle.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          introTitle,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text(context),
                          ),
                        ),
                      ),

                    if (intro != null && intro.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          intro,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textMuted(context),
                          ),
                        ),
                      ),

                    if (content != null && content.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          content,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textMuted(context),
                          ),
                        ),
                      ),

                    if (sections != null)
                      ...sections.map((sec) {
                        final Map<String, dynamic> s =
                            Map<String, dynamic>.from(sec);
                        final String? subtitle = s["subtitle"]?.toString();
                        final String? secContent = s["content"]?.toString();
                        final List<dynamic>? secBullets =
                            s["bullets"] as List<dynamic>?;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (subtitle != null && subtitle.isNotEmpty)
                                Text(
                                  subtitle,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text(context),
                                  ),
                                ),
                              if (secContent != null && secContent.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    secContent,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textMuted(context),
                                    ),
                                  ),
                                ),
                              if (secBullets != null)
                                ...secBullets
                                    .map((b) => _BulletText(text: b.toString())),
                            ],
                          ),
                        );
                      }),

                    if (bullets != null)
                      ...bullets.map((b) => _BulletText(text: b.toString())),

                    if (links != null)
                      ...links.map(
                        (l) => _LinkBullet(
                          link: l.toString(),
                          icon: Icons.open_in_new_rounded,
                        ),
                      ),

                    if (addressTitle != null && addressTitle.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 4),
                        child: Text(
                          addressTitle,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text(context),
                          ),
                        ),
                      ),

                    if (addressLines != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 15, top: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: addressLines
                              .map(
                                (line) => Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Text(
                                    line.toString(),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textMuted(context),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _BulletText extends StatelessWidget {
  final String text;
  const _BulletText({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 15, bottom: 4, top: 2),
      child: Text(
        "• $text",
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textMuted(context),
        ),
      ),
    );
  }
}

class _LinkBullet extends StatelessWidget {
  final String link;
  final IconData icon;

  const _LinkBullet({required this.link, required this.icon});

  Future<void> _open(BuildContext context) async {
    final uri = Uri.tryParse(link);
    if (uri == null) return;

    final ok = await canLaunchUrl(uri);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cannot open link")),
      );
      return;
    }

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final linkColor = AppColors.primary;

    return Padding(
      padding: const EdgeInsets.only(left: 15, bottom: 4, top: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _open(context),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "• ",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: linkColor,
                  ),
                ),
                Icon(icon, size: 16, color: linkColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    link,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: linkColor,
                      decoration: TextDecoration.underline,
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