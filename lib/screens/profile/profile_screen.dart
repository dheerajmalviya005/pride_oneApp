import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../widgets/app_scaffold.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/assets.dart';
import '../../core/constants/app_icons.dart'; // AppIcons

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickFromGallery() async {
    Navigator.pop(context);
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;
    setState(() => _profileImage = File(file.path));
  }

  Future<void> _pickFromCamera() async {
    Navigator.pop(context);
    final XFile? file = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );
    if (file == null) return;
    setState(() => _profileImage = File(file.path));
  }

  void _openPhotoSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.45),
      isScrollControlled: true,
      useSafeArea: false,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: _PhotoPickerSheet(
          onCamera: _pickFromCamera,
          onGallery: _pickFromGallery,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final subText = AppColors.textMuted(context);
    final card = AppColors.card(context);
    final border = AppColors.border(context);

    return AppScaffold(
      title: "Profile",
      menuKey: "profile",
      showHamburger: false,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =========================
              // TOP PROFILE CARD
              // =========================
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: border.withOpacity(0.65)),
                  boxShadow: [
                    if (!AppColors.isDark(context))
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 16,
                        offset: const Offset(0, 10),
                      ),
                  ],
                ),
                child: Row(
                  children: [
                    _ProfileAvatar(
                      file: _profileImage,
                      onEdit: _openPhotoSheet,
                    ),
                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Dheeraj Malviya",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: text,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "dheeraj@pridecons.com",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: subText,
                            ),
                          ),
                          const SizedBox(height: 10),

                          Row(
                            children: [
                              _MiniPill(
                                label: "ACTIVE",
                                bg: AppColors.lightSuccessSoft,
                                fg: AppColors.success(context),
                              ),
                              const SizedBox(width: 8),
                              _MiniPill(
                                label: "PREMIUM",
                                bg: AppColors.lightSurfaceWarm,
                                fg: AppColors.primary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Container(
                    //   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    //   decoration: BoxDecoration(
                    //     color: AppColors.isDark(context) ? const Color(0xFF1A1A1A) : const Color(0xFFF7F7F7),
                    //     borderRadius: BorderRadius.circular(14),
                    //     border: Border.all(color: border.withOpacity(0.7)),
                    //   ),
                    //   child: Icon(AppIcons.featherChevronDown, size: 18, color: subText),
                    // ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // =========================
              // QUICK INFO ROW
              // =========================
              Row(
                children: [
                  Expanded(
                    child: _InfoTile(
                      title: "Plan",
                      value: "Ultra",
                      icon: Icons.rocket_launch_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoTile(
                      title: "Calls Left",
                      value: "42",
                      icon: AppIcons.featherTrendingUp,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // =========================
              // MENU SECTION
              // =========================
              Text(
                "Account",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: text,
                ),
              ),
              const SizedBox(height: 10),

              _MenuCard(
                children: [
                  _MenuItem(
                    icon: AppIcons.featherUser,
                    title: "Edit Profile",
                    subtitle: "Update name, email and details",
                    onTap: () {},
                  ),
                  _DividerLine(),
                  _MenuItem(
                    icon: AppIcons.featherPhone,
                    title: "Contact Support",
                    subtitle: "Chat / call with support team",
                    onTap: () {},
                  ),
                  _DividerLine(),
                  _MenuItem(
                    icon: AppIcons.featherShield,
                    title: "Security",
                    subtitle: "Password, PIN & devices",
                    onTap: () {},
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Text(
                "More",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: text,
                ),
              ),
              const SizedBox(height: 10),

              _MenuCard(
                children: [
                  _MenuItem(
                    icon: AppIcons.ionNewspaperOutline,
                    title: "Terms & Policies",
                    subtitle: "Read legal documents",
                    onTap: () {},
                  ),
                  _DividerLine(),
                  _MenuItem(
                    icon: AppIcons.ionGiftOutline,
                    title: "Refer & Earn",
                    subtitle: "Invite friends and get rewards",
                    onTap: () {},
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // =========================
              // LOGOUT
              // =========================
              _LogoutButton(onTap: () {}),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

/* ==========================================================
   Avatar with Edit + Camera overlay
========================================================== */
class _ProfileAvatar extends StatelessWidget {
  final File? file;
  final VoidCallback onEdit;

  const _ProfileAvatar({required this.file, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final border = AppColors.border(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: border.withOpacity(0.8), width: 2),
            image: DecorationImage(
              image: file != null
                  ? FileImage(file!)
                  : AssetImage(AppAssets.teslaLogo) as ImageProvider,
              fit: BoxFit.cover,
            ),
          ),
        ),

        // ✅ camera icon (right-bottom)
        Positioned(
          right: -4,
          bottom: -6,
          child: InkWell(
            onTap: onEdit,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.7)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(Icons.edit, size: 18, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

/* ==========================================================
   Bottom Sheet for photo pick
========================================================== */
class _PhotoPickerSheet extends StatelessWidget {
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  const _PhotoPickerSheet({required this.onCamera, required this.onGallery});

  @override
  Widget build(BuildContext context) {
    final card = AppColors.card(context);
    final text = AppColors.text(context);
    final sub = AppColors.textMuted(context);
    final border = AppColors.border(context);

    return SafeArea(
      top: false,
      bottom: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
        decoration: BoxDecoration(
          color: card,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(22),
            topRight: Radius.circular(22),
          ),
          border: Border.all(color: border.withOpacity(0.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 5,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: border.withOpacity(0.6),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Update Profile Photo",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: text,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close, color: sub, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 14),

            _SheetBtn(
              icon: Icons.camera_alt,
              title: "Open Camera",
              subtitle: "Take a new photo",
              onTap: onCamera,
            ),
            const SizedBox(height: 10),
            _SheetBtn(
              icon: Icons.photo_library_outlined,
              title: "Choose from Gallery",
              subtitle: "Upload from device",
              onTap: onGallery,
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class _SheetBtn extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SheetBtn({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = AppColors.card(context);
    final text = AppColors.text(context);
    final sub = AppColors.textMuted(context);
    final border = AppColors.border(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.isDark(context)
              ? const Color(0xFF171717)
              : const Color(0xFFF7F7F7),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border.withOpacity(0.55)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      color: text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: sub,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: sub),
          ],
        ),
      ),
    );
  }
}

/* ==========================================================
   UI helpers
========================================================== */
class _MiniPill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _MiniPill({required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withOpacity(0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w900,
          color: fg,
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _InfoTile({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final card = AppColors.card(context);
    final text = AppColors.text(context);
    final sub = AppColors.textMuted(context);
    final border = AppColors.border(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border.withOpacity(0.65)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: sub,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: text,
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

class _MenuCard extends StatelessWidget {
  final List<Widget> children;
  const _MenuCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final card = AppColors.card(context);
    final border = AppColors.border(context);

    return Container(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border.withOpacity(0.65)),
      ),
      child: Column(children: children),
    );
  }
}

class _DividerLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final border = AppColors.border(context);
    return Container(height: 1, color: border.withOpacity(0.45));
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final sub = AppColors.textMuted(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      color: text,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: sub,
                    ),
                  ),
                ],
              ),
            ),
            Icon(AppIcons.materialChevronRightRounded, color: sub, size: 22),
          ],
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;
  const _LogoutButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final border = AppColors.border(context);
    final text = AppColors.text(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.isDark(context)
              ? const Color(0xFF171717)
              : const Color(0xFFF7F7F7),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border.withOpacity(0.65)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, size: 18, color: text),
            const SizedBox(width: 8),
            Text(
              "Logout",
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w900,
                color: text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
