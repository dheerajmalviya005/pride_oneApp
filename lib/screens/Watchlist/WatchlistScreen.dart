import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/assets.dart';
import '../../widgets/app_scaffold.dart';

class WatchlistScreen extends StatefulWidget {
  final String title; // default "WIPRO"
  final double price; // default 910.89
  final double change; // default 17.8
  final bool logoSource;

  const WatchlistScreen({super.key, this.title = "WIPRO", this.price = 910.89, this.change = 17.8, this.logoSource = true});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  bool isSearchOpen = false;
  bool hasResult = false;
  bool isAdded = false;

  late final TextEditingController _queryCtrl;
  final FocusNode _focusNode = FocusNode();
  Timer? _focusTimer;

  @override
  void initState() {
    super.initState();
    _queryCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _focusTimer?.cancel();
    _queryCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => isSearchOpen = true);

    _focusTimer?.cancel();
    _focusTimer = Timer(const Duration(milliseconds: 50), () {
      if (mounted) FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  void _closeSearch() {
    setState(() {
      isSearchOpen = false;
      hasResult = false;
      _queryCtrl.text = "";
    });
    FocusScope.of(context).unfocus();
  }

  void _onChangeQuery(String t) {
    setState(() {
      hasResult = t.trim().isNotEmpty;
    });
  }

  void _onAdd() {
    setState(() => isAdded = true);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final border = AppColors.border(context);

    final isUp = widget.change >= 0;
    final showEmpty = !isAdded && !hasResult;

    return AppScaffold(
      title: "Watchlist",
      menuKey: "watchlist",
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark, statusBarBrightness: Brightness.light),
        child: SafeArea(
          top: false, // ✅ AppScaffold usually handles top area; keep UI consistent
          child: Column(
            children: [
              // ✅ Header area (same as your code, but inside AppScaffold)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: isSearchOpen
                    ? Row(
                        children: [
                          InkWell(
                            onTap: _closeSearch,
                            borderRadius: BorderRadius.circular(18),
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: Center(child: Icon(Icons.close, size: 35, color: text)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              height: 44,
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                color: AppColors.card(context),
                                borderRadius: BorderRadius.circular(40),
                                border: Border.all(color: const Color(0xFFFFD78A), width: 2),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
                                    child: const Icon(Icons.search, size: 18, color: Colors.white),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextField(
                                      controller: _queryCtrl,
                                      focusNode: _focusNode,
                                      onChanged: _onChangeQuery,
                                      textInputAction: TextInputAction.search,
                                      decoration: const InputDecoration(
                                        hintText: "Search stocks",
                                        hintStyle: TextStyle(color: Color(0xFF999999)),
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: text),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // ✅ AppScaffold already shows title, so left can be empty
                          const SizedBox(width: 1),
                          InkWell(
                            onTap: _openSearch,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 3, offset: const Offset(0, 2))],
                              ),
                              child: const Icon(Icons.add, color: Colors.white, size: 25),
                            ),
                          ),
                        ],
                      ),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      if (hasResult) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          color: AppColors.card(context),
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: widget.logoSource
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.asset(AppAssets.teslaLogo, width: 44, height: 44, fit: BoxFit.cover),
                                      )
                                    : Container(
                                        width: 54,
                                        height: 50,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(color: const Color(0xFFE11D48), borderRadius: BorderRadius.circular(10)),
                                        child: const Text(
                                          "T",
                                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                                        ),
                                      ),
                              ),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.title,
                                      style: TextStyle(color: text, fontSize: 15, letterSpacing: 0.5, fontWeight: FontWeight.w800),
                                    ),
                                    Text(
                                      "\$${widget.price.toStringAsFixed(2)}",
                                      style: TextStyle(color: text, fontSize: 16, fontWeight: FontWeight.w700),
                                    ),
                                    Row(
                                      children: [
                                        Container(
                                          width: 12,
                                          height: 12,
                                          margin: const EdgeInsets.only(right: 6),
                                          decoration: BoxDecoration(color: const Color(0xFF4BA338), borderRadius: BorderRadius.circular(2)),
                                          child: Icon(isUp ? Icons.arrow_upward : Icons.arrow_downward, size: 12, color: Colors.white),
                                        ),
                                        Text(
                                          "${isUp ? "+" : "-"}${widget.change.abs().toStringAsFixed(1)}",
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF4BA338)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              if (!isAdded)
                                InkWell(
                                  onTap: _onAdd,
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(8),
                                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 3, offset: const Offset(0, 2))],
                                    ),
                                    child: const Icon(Icons.add, color: Colors.white, size: 25),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Container(height: 1, color: border),
                      ],

                      if (showEmpty)
                        Expanded(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 40),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(AppAssets.sequerGroup, width: 200, height: 200, fit: BoxFit.contain),
                                  const SizedBox(height: 16),
                                  Text(
                                    "Please add stocks in your watchlist",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: text),
                                  ),
                                ],
                              ),
                            ),
                          ),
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
  }
}
