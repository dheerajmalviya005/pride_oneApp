// lib/widgets/contact_card.dart
import 'package:flutter/material.dart';

import '../core/constants/colors.dart';

class ContactCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const ContactCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.isDark(context)
              ? const Color(0xFF2A2A2A)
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
      child: Row(
        children: [
          // iconCircle
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFF7A600), // same as RN
              borderRadius: BorderRadius.circular(25),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 28, color: AppColors.white),
          ),
          const SizedBox(width: 12),

          // info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.isDark(context)
                        ? AppColors.white
                        : const Color(0xFF000000),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppColors.isDark(context)
                        ? AppColors.textMuted(context)
                        : const Color(0xFF444444),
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

/*
✅ Usage example:

ContactCard(
  icon: AppIcons.featherPhone,   // using your AppIcons
  title: "Telephone",
  value: "(702) 555-0122",
);

*/
