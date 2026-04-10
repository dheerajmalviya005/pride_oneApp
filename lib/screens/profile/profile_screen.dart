import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/routes.dart';
import '../../widgets/app_scaffold.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/assets.dart';
import '../../core/constants/app_icons.dart';
import '../../services/profile_service.dart';
import '../../widgets/loader.dart';
import '../../screens/profile/sub_profile_screens/profile_manager.dart';
import '../../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();
  final ProfileManager _profileManager = ProfileManager.instance;
  final AuthService _authService = AuthService();
  bool _logoutLoading = false;
  UserProfileModel? get _profile => _profileManager.profile;
  bool get _loading => _profileManager.isLoading;
  String? get _error => _profileManager.error;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
    _profileManager.addListener(_onProfileChanged);
  }

  void _onProfileChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _profileManager.removeListener(_onProfileChanged);
    super.dispose();
  }

  Future<void> _fetchProfile() async {
    await _profileManager.loadProfile();
  }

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

  void _goToEditProfile() async {
    if (_profile == null) return;

    final result = await Navigator.pushNamed(
      context,
      AppRoutes.editProfile,
      arguments: {"profile": _profile},
    );

    if (result is UserProfileModel) {
      _profileManager.setProfile(result);
    }
  }

  void _handleKycTap() {
    if (_profile == null) return;
    if (_profile!.isKycDone) return;

    Navigator.pushNamed(context, AppRoutes.panCardKYC1);
  }

  Future<void> _confirmLogout() async {
    await showDialog<bool>(
      context: context,
      barrierDismissible: !_logoutLoading,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: AppColors.card(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        AppIcons.featherTrash2,
                        color: AppColors.primary,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      "Delete Account?",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "This action cannot be undone.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted(context),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _logoutLoading
                                ? null
                                : () => Navigator.pop(dialogContext),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: AppColors.border(context),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              "Cancel",
                              style: TextStyle(
                                color: AppColors.text(context),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _logoutLoading
                                ? null
                                : () async {
                                    try {
                                      setDialogState(() {
                                        _logoutLoading = true;
                                      });

                                      await _authService.deleteAccount();

                                      if (!mounted) return;

                                      _profileManager.clearProfile();

                                      Navigator.pop(dialogContext);

                                      Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        AppRoutes.login,
                                        (route) => false,
                                      );
                                    } catch (e) {
                                      if (!mounted) return;

                                      setDialogState(() {
                                        _logoutLoading = false;
                                      });

                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            e.toString().replaceFirst(
                                              "Exception: ",
                                              "",
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _logoutLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    "Delete",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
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
        child: _loading
            ? _buildLoading()
            : _error != null
            ? _buildError()
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                          // _ProfileAvatar(
                          //   file: _profileImage,
                          //   onEdit: _openPhotoSheet,
                          // ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (_profile?.name ?? "").isNotEmpty
                                      ? _profile!.name
                                      : "N/A",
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
                                  (_profile?.email ?? "").isNotEmpty
                                      ? _profile!.email
                                      : "N/A",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: subText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  (_profile?.mobile ?? "").isNotEmpty
                                      ? _profile!.mobile
                                      : "N/A",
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
                                      label: (_profile?.isKycDone ?? false)
                                          ? "KYC DONE"
                                          : "KYC PENDING",
                                      bg: AppColors.lightSurfaceWarm,
                                      fg: AppColors.primary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Row(
                    //   children: [
                    //     Expanded(
                    //       child: _InfoTile(
                    //         title: "Plan",
                    //         value: "Ultra",
                    //         icon: Icons.rocket_launch_outlined,
                    //       ),
                    //     ),
                    //     const SizedBox(width: 12),
                    //     Expanded(
                    //       child: _InfoTile(
                    //         title: "Calls Left",
                    //         value: "42",
                    //         icon: AppIcons.featherTrendingUp,
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    const SizedBox(height: 16),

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
                          onTap: _goToEditProfile,
                        ),
                        _DividerLine(),

                        _MenuItem(
                          icon: AppIcons.featherShield,
                          title: "KYC Status",
                          subtitle: (_profile?.isKycDone ?? false)
                              ? "KYC completed"
                              : "KYC pending, tap to continue",
                          onTap: _handleKycTap,

                          trailing: (_profile?.isKycDone ?? false)
                              ? Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    color: Colors.green,
                                    size: 16,
                                  ),
                                )
                              : Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withOpacity(0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.schedule,
                                    color: Colors.orange,
                                    size: 16,
                                  ),
                                ),
                        ),

                        _DividerLine(),

                        _MenuItem(
                          icon: AppIcons.featherPhone,
                          title: "Contact Support",
                          subtitle: "Chat / call with support team",
                          onTap: () {
                            Navigator.pushNamed(context, AppRoutes.contact);
                          },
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
                          onTap: () {
                            Navigator.pushNamed(context, AppRoutes.terms);
                          },
                        ),
                        // _DividerLine(),
                        // _MenuItem(
                        //   icon: AppIcons.ionGiftOutline,
                        //   title: "Refer & Earn",
                        //   subtitle: "Invite friends and get rewards",
                        //   onTap: () {},
                        // ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    _LogoutButton(onTap: _confirmLogout),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildLoading() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.border(context).withOpacity(0.65),
              ),
            ),
            child: Row(
              children: const [
                SkeletonCircle(size: 88),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLine(width: 160, height: 18),
                      SizedBox(height: 8),
                      SkeletonLine(width: 190, height: 14),
                      SizedBox(height: 8),
                      SkeletonLine(width: 130, height: 14),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          SkeletonBox(width: 72, height: 28, radius: 999),
                          SizedBox(width: 8),
                          SkeletonBox(width: 96, height: 28, radius: 999),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Row(
            children: const [
              Expanded(child: SkeletonBox(height: 78, radius: 18)),
              SizedBox(width: 12),
              Expanded(child: SkeletonBox(height: 78, radius: 18)),
            ],
          ),

          const SizedBox(height: 16),
          const SkeletonBox(height: 170, radius: 18),
          const SizedBox(height: 16),
          const SkeletonBox(height: 120, radius: 18),
          const SizedBox(height: 16),
          const SkeletonBox(height: 52, radius: 18),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 42, color: Colors.red),
            const SizedBox(height: 10),
            Text(_error ?? "Something went wrong", textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _fetchProfile,
              child: const Text("Retry"),
            ),
          ],
        ),
      ),
    );
  }
}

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
  final Widget? trailing; // new

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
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

            trailing ??
                Icon(
                  AppIcons.materialChevronRightRounded,
                  color: sub,
                  size: 22,
                ),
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
            Icon(AppIcons.featherTrash2, size: 18, color: text),
            const SizedBox(width: 8),
            Text(
              "Delete Account",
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
