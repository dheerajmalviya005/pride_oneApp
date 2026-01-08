// lib/screens/grievance/grievance_redressal_screen.dart
import 'package:flutter/material.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/colors.dart';
import '../../widgets/app_scaffold.dart';

class GrievanceRedressalScreen extends StatefulWidget {
  const GrievanceRedressalScreen({super.key});

  @override
  State<GrievanceRedressalScreen> createState() =>
      _GrievanceRedressalScreenState();
}

class _GrievanceRedressalScreenState extends State<GrievanceRedressalScreen> {
  String openId = "3";

  static const List<Map<String, dynamic>> contacts = [
    {
      "id": "1",
      "designation": "Customer Care",
      "person": "Ms. ANJALI",
      "phone": "+91 9999999999",
    },
    {
      "id": "2",
      "designation": "Compliance Officer",
      "person": "Mr. AJAY KUMAR",
      "phone": "+91 9999999999",
    },
    {
      "id": "3",
      "designation": "Compliance Officer",
      "person": "Mr. AJAY KUMAR",
      "phone": "+91 9999999999",
      "details": {
        "address": "VADODARA GUJARAT",
        "email": "compliance@pridecons.com",
        "hours": "Mon–Fri 10AM – 05PM",
        "site": "https://www.Lorem ipsum.com",
      },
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
              // hero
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
                child: Image.asset(
                  "assets/images/frame_3.png", // <-- change to your actual file path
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
              const SizedBox(height: 12),

              Text(
                "Contact Information",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text(context),
                ),
              ),
              const SizedBox(height: 8),

              // header row
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 12,
                      child: Text(
                        "Designation",
                        style: TextStyle(
                          fontSize: 12.88,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 10,
                      child: Text(
                        "Contact Person",
                        style: TextStyle(
                          fontSize: 12.88,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 10,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          "Contact Number",
                          style: TextStyle(
                            fontSize: 12.88,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // cards
              ...contacts.map((c) {
                final id = c["id"].toString();
                final isOpen = openId == id;
                final designation = (c["designation"] ?? "").toString();
                final person = (c["person"] ?? "").toString();
                final phone = (c["phone"] ?? "").toString();
                final details = c["details"] as Map<String, dynamic>?;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.border(context),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () => toggle(id),
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Chevron right -> rotate when open
                              AnimatedRotation(
                                turns: isOpen ? 0.25 : 0.0, // 90deg
                                duration: const Duration(milliseconds: 180),
                                child: Icon(
                                  AppIcons.materialChevronRightRounded,
                                  size: 30,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 8),

                              Expanded(
                                flex: 12,
                                child: Text(
                                  designation,
                                  style: TextStyle(
                                    fontSize: 10,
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
                                    fontSize: 10,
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
                                    style: TextStyle(
                                      fontSize: 10,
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
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Column(
                            children: [
                              _RowLabel(
                                label: "Address",
                                value: (details["address"] ?? "").toString(),
                              ),
                              _RowLabel(
                                label: "Email ID",
                                value: (details["email"] ?? "").toString(),
                                isLink: true,
                                onTap: () {
                                  // NOTE: url_launcher needed for real open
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

              // note
              Text(
                "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do Lorem ipsum\n"
                "dolor sit amet, consectetur adipiscing elit, sed do",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textMuted(context),
                ),
              ),
              const SizedBox(height: 6),

              Center(
                child: InkWell(
                  onTap: () =>
                      _showOpenSnack(context, "https://www.loremipsum.com"),
                  child: Text(
                    "www.Lorem ipsum.com",
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFDAF17),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// RowLabel like RN (label : value)
// ------------------------------------------------------------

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
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 92,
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

// ------------------------------------------------------------
// Helpers
// ------------------------------------------------------------

void _showOpenSnack(BuildContext context, String url) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text("Open: $url")));
}
