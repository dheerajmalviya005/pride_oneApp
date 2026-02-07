import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/assets.dart';
import '../search_com[ponent/search_stocks_screen1.dart';

class SearchStocksScreen extends StatefulWidget {
  const SearchStocksScreen({super.key});

  @override
  State<SearchStocksScreen> createState() => _SearchStocksScreenState();
}

class _SearchStocksScreenState extends State<SearchStocksScreen> {
  final TextEditingController _queryCtrl = TextEditingController();

  final List<String> tags = List.generate(12, (_) => "STOCKNAME");

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  void _goToSearch2() {
    final q = _queryCtrl.text.trim();

    Navigator.push(context, MaterialPageRoute(builder: (_) => SearchScreen2(prefill: q)));
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final subText = AppColors.textMuted(context);
    final border = AppColors.border(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark, statusBarBrightness: Brightness.light),
      child: Scaffold(
        backgroundColor: AppColors.card(context),
        extendBody: true,
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(14, 18, 14, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(18),
                      child: SizedBox(
                        width: 36,
                        height: 36,
                        child: Center(child: Icon(Icons.close, size: 25, color: text)),
                      ),
                    ),
                    const SizedBox(width: 8),

                    Expanded(
                      child: InkWell(
                        onTap: _goToSearch2,
                        borderRadius: BorderRadius.circular(40),
                        child: Container(
                          height: 49,
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: AppColors.card(context),
                            borderRadius: BorderRadius.circular(40),
                            border: Border.all(color: const Color(0xFFFFD78A), width: 2),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                child: const Icon(Icons.search, color: Colors.white, size: 25),
                              ),
                              const SizedBox(width: 8),

                              Expanded(
                                child: IgnorePointer(
                                  ignoring: true,
                                  child: TextField(
                                    controller: _queryCtrl,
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
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // ======================
                // Recently searched
                // ======================
                Text(
                  "Recently Searched",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: text),
                ),
                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: border.withOpacity(0.35)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            SizedBox(
                              width: 53,
                              height: 49,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(AppAssets.teslaLogo, fit: BoxFit.contain),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "TSLA",
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: text),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Tesla Motors",
                                    style: const TextStyle(fontSize: 15, color: Color(0xFFAAAAAA), fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "\$910.89",
                            style: TextStyle(fontSize: 16.7, fontWeight: FontWeight.w800, color: text),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: const [
                              Icon(Icons.trending_up, size: 12, color: Color(0xFF21BF73)),
                              SizedBox(width: 4),
                              Text(
                                "+17.8",
                                style: TextStyle(fontSize: 12, color: Color(0xFF5EAE8A), fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),
                Container(height: 1, color: border.withOpacity(0.35)),
                const SizedBox(height: 14),

                // ======================
                // Recommendations
                // ======================
                Text(
                  "Recommendations",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: text),
                ),
                const SizedBox(height: 8),

                _TagsGrid(tags: tags.take(8).toList()),

                const SizedBox(height: 14),

                // ======================
                // Trending
                // ======================
                Text(
                  "TRENDING",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: text),
                ),
                const SizedBox(height: 8),

                _TagsGrid(tags: tags.skip(8).toList()),

                const SizedBox(height: 18),

                // ======================
                // Illustration
                // ======================
                Container(
                  height: 160,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFD),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border.withOpacity(0.25)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(AppAssets.searchIllustration, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* =========================
   TAG GRID (4 columns)
========================= */
class _TagsGrid extends StatelessWidget {
  final List<String> tags;
  const _TagsGrid({required this.tags});

  @override
  Widget build(BuildContext context) {
    final border = AppColors.border(context);
    final text = AppColors.text(context);

    return GridView.builder(
      itemCount: tags.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 3.0),
      itemBuilder: (_, i) {
        return Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFFE9BF),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: border.withOpacity(0.2)),
          ),
          child: Text(
            tags[i],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: text),
          ),
        );
      },
    );
  }
}
