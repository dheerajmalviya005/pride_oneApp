import 'package:flutter/widgets.dart';
import '../core/constants/app_icons.dart';
import 'package:flutter/material.dart';

class MenuItemModel {
  final String key;
  final String label;
  final IconData icon;
  final bool danger;

  const MenuItemModel({
    required this.key,
    required this.label,
    required this.icon,
    this.danger = false,
  });
}

const MORE_CHILD_KEYS = <String>["disclosure", "complaint_board"];

const MENU_ITEMS = <MenuItemModel>[
  MenuItemModel(key: "home", label: "Home", icon: AppIcons.home),
  MenuItemModel(key: "kyc", label: "KYC", icon: AppIcons.featherShield),
  MenuItemModel(
    key: "investor_charter",
    label: "Investor Charter",
    icon: AppIcons.featherShield,
  ),
  MenuItemModel(
    key: "complaint_board",
    label: "Complaint Board",
    icon: AppIcons.featherClipboard,
  ),
  MenuItemModel(
    key: "disclaimer",
    label: "Disclaimer",
    icon: AppIcons.featherAlertTriangle,
  ),
  MenuItemModel(
    key: "disclosure",
    label: "Disclosure",
    icon: AppIcons.featherFileText,
  ),
  MenuItemModel(
    key: "grievance",
    label: "Grievance Redressal",
    icon: AppIcons.featherAlertCircle,
  ),
  MenuItemModel(
    key: "calculator",
    label: "Calculator",
    icon: AppIcons.featherCalculator,
  ),
  MenuItemModel(
    key: "terms",
    label: "Terms & Conditions",
    icon: AppIcons.featherFileText,
  ),
  MenuItemModel(
    key: "privacy",
    label: "Privacy Policy",
    icon: AppIcons.featherLock,
  ),
  MenuItemModel(key: "about", label: "About Us", icon: AppIcons.featherInfo),
  MenuItemModel(
    key: "contact",
    label: "Contact Us",
    icon: AppIcons.featherPhone,
  ),
  MenuItemModel(
    key: "more",
    label: "More",
    icon: AppIcons.featherMoreHorizontal,
  ),
  MenuItemModel(
    key: "logout",
    label: "logout ",
    icon: Icons.logout_rounded,
    danger: true,
  ),
];
