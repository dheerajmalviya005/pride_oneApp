import 'package:flutter/material.dart';
import '../core/constants/colors.dart';
import '../core/constants/app_icons.dart';
import 'menu_config.dart';
import 'menu_controller.dart';
import '../services/auth_service.dart';
import '../screens/profile/sub_profile_screens/profile_manager.dart';

class SideMenu extends StatefulWidget {
  final SideMenuController controller;
  final List<MenuItemModel> items;

  const SideMenu({
    super.key,
    required this.controller,
    this.items = MENU_ITEMS,
  });

  @override
  State<SideMenu> createState() => _SideMenuState();
}

class _SideMenuState extends State<SideMenu>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ac;
  late final Animation<double> _slide;

  bool _showMore = false;
  bool _deleting = false;

  final AuthService _authService = AuthService();
  final ProfileManager _profileManager = ProfileManager.instance;

  double get _menuW {
    final w = MediaQuery.of(context).size.width;
    final raw = w * 0.78;
    final capped = raw.clamp(0.0, 300.0);
    return capped.toDouble();
  }

  @override
  void initState() {
    super.initState();

    _ac = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );

    _slide = CurvedAnimation(parent: _ac, curve: Curves.easeOutCubic);

    widget.controller.addListener(_syncWithController);
    _profileManager.addListener(_onProfileChanged);

    if (!_profileManager.hasProfile && !_profileManager.isLoading) {
      _profileManager.loadProfile();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncWithController);
    _profileManager.removeListener(_onProfileChanged);
    _ac.dispose();
    super.dispose();
  }

  void _syncWithController() {
    if (widget.controller.isOpen) {
      _ac.forward();
    } else {
      _showMore = false;
      _ac.reverse();
    }
  }

  void _onProfileChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  String get _userName {
    final p = _profileManager.profile;
    if (p == null) return "Menu";

    final name = (p.name ?? "").trim();

    if (name.isNotEmpty) return name;
    return "Menu";
  }

  String get _userMobile {
    final p = _profileManager.profile;
    if (p == null) return "";

    final mobile = (p.mobile ?? "").trim();

    if (mobile.isNotEmpty) return mobile;
    return "";
  }

  String get _userInitial {
    final name = _userName.trim();
    if (name.isEmpty) return "M";
    return name[0].toUpperCase();
  }

  Future<void> _confirmDelete() async {
    final res = await showDialog<bool>(
      context: context,
      barrierDismissible: !_deleting,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: AppColors.card(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      AppIcons.featherTrash2,
                      size: 28,
                      color: AppColors.danger(context),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Delete Account?",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "This action cannot be undone.",
                      style: TextStyle(color: AppColors.textMuted(context)),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _deleting
                                ? null
                                : () => Navigator.pop(context, false),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: AppColors.border(context),
                              ),
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              "Cancel",
                              style: TextStyle(color: AppColors.text(context)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _deleting
                                ? null
                                : () async {
                                    try {
                                      setDialogState(() => _deleting = true);

                                      await _authService.deleteAccount();

                                      if (!mounted) return;

                                      Navigator.pop(context, true);
                                      widget.controller.close();

                                      Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        '/login',
                                        (route) => false,
                                      );
                                    } catch (e) {
                                      if (!mounted) return;

                                      setDialogState(() => _deleting = false);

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
                              backgroundColor: AppColors.danger(context),
                              shape: const StadiumBorder(),
                              elevation: 0,
                            ),
                            child: _deleting
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text("Delete"),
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

    if (res == true) {
      widget.controller.onDelete?.call();
    }
  }

  void _onItemTap(MenuItemModel it) {
    if (it.key == "more") {
      setState(() => _showMore = !_showMore);
      return;
    }

    widget.controller.setActive(it.key);
    widget.controller.close();

    if (it.danger || it.key == "delete") {
      Future.delayed(const Duration(milliseconds: 120), _confirmDelete);
      return;
    }

    widget.controller.onSelect?.call(it);
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final lastItem = items.isNotEmpty ? items.last : null;

    final mainItems = items.where((e) => e.key != "delete").toList();
    final childItems = items
        .where((e) => MORE_CHILD_KEYS.contains(e.key))
        .toList();

    final scrim = AnimatedBuilder(
      animation: _slide,
      builder: (_, __) {
        final v = _slide.value;
        if (v == 0) return const SizedBox.shrink();

        return GestureDetector(
          onTap: widget.controller.close,
          child: Container(
            color: Color.lerp(Colors.transparent, const Color(0x59000000), v),
          ),
        );
      },
    );

    final sheet = AnimatedBuilder(
      animation: _slide,
      builder: (_, __) {
        final t = _slide.value;
        final x = (-_menuW) + (_menuW * t);

        return Transform.translate(
          offset: Offset(x, 0),
          child: GestureDetector(
            onHorizontalDragUpdate: (d) {
              final dx = d.delta.dx;
              final next = (_ac.value + (dx / _menuW)).clamp(0.0, 1.0);
              _ac.value = next;
            },
            onHorizontalDragEnd: (d) {
              if (_ac.value < 0.65) {
                widget.controller.close();
              } else {
                widget.controller.open();
              }
            },
            child: Container(
              width: _menuW,
              height: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface(context),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(10),
                ),
                border: Border(
                  right: BorderSide(
                    color: AppColors.border(context),
                    width: 0.5,
                  ),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(10),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(19),
                          ),
                          child: Text(
                            _userInitial,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _userName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.white,
                                ),
                              ),
                              if (_userMobile.isNotEmpty)
                                Text(
                                  _userMobile,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.white.withOpacity(0.9),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: widget.controller.close,
                          borderRadius: BorderRadius.circular(18),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(
                              AppIcons.entypoChevronRight,
                              size: 52,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          ...mainItems.map((it) {
                            if (MORE_CHILD_KEYS.contains(it.key)) {
                              return const SizedBox.shrink();
                            }

                            final active =
                                widget.controller.activeKey == it.key;
                            final isMore = it.key == "more";

                            return Column(
                              children: [
                                _MenuRow(
                                  label: it.label,
                                  icon: it.icon,
                                  active: active || (isMore && _showMore),
                                  danger: it.danger,
                                  trailing: isMore
                                      ? Icon(
                                          _showMore
                                              ? AppIcons.featherChevronUp
                                              : AppIcons.featherChevronDown,
                                          size: 18,
                                          color: AppColors.textMuted(context),
                                        )
                                      : null,
                                  onTap: () => _onItemTap(it),
                                ),
                                if (isMore && _showMore)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 18,
                                      top: 2,
                                    ),
                                    child: Column(
                                      children: childItems.map((c) {
                                        final a =
                                            widget.controller.activeKey ==
                                            c.key;
                                        return _MenuRow(
                                          label: c.label,
                                          icon: c.icon,
                                          active: a,
                                          compact: true,
                                          onTap: () => _onItemTap(c),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                              ],
                            );
                          }),
                          if (lastItem != null && lastItem.key == "delete")
                            _MenuRow(
                              label: lastItem.label,
                              icon: lastItem.icon,
                              active: false,
                              danger: true,
                              onTap: () => _onItemTap(lastItem),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    return AnimatedBuilder(
      animation: _ac,
      builder: (_, __) {
        final open = _ac.value > 0.01;

        return IgnorePointer(
          ignoring: !open,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: scrim),
              Align(alignment: Alignment.centerLeft, child: sheet),
            ],
          ),
        );
      },
    );
  }
}

class _MenuRow extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final bool danger;
  final bool compact;
  final VoidCallback onTap;
  final Widget? trailing;

  const _MenuRow({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.danger = false,
    this.compact = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final bg = active ? const Color(0xFFFFC84D) : Colors.transparent;
    final color = danger ? AppColors.danger(context) : AppColors.text(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: compact ? 6 : 8),
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: compact ? 20 : 24,
              height: compact ? 20 : 24,
              alignment: Alignment.center,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: active ? AppColors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                icon,
                size: compact ? 18 : 20,
                color: danger
                    ? AppColors.danger(context)
                    : (AppColors.isDark(context)
                          ? AppColors.darkTextMuted2
                          : AppColors.lightTextMuted2),
              ),
            ),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 14 : 15,
                  fontWeight: danger ? FontWeight.w800 : FontWeight.w500,
                  color: danger ? AppColors.danger(context) : color,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
