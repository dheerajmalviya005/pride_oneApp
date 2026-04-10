import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../core/constants/colors.dart';
import '../../services/user_service.dart';
import '../../widgets/app_scaffold.dart';

class NewsDetailScreen extends StatefulWidget {
  const NewsDetailScreen({super.key});

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  final UserService _service = UserService();

  bool _loading = true;
  String _error = "";
  List<NewsArticle> _items = [];

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  Future<void> _loadNews() async {
    try {
      setState(() {
        _loading = true;
        _error = "";
      });

      final res = await _service.getNewsHome();

      final payload = res is Map<String, dynamic>
          ? res
          : res is List
          ? res
          : (res as dynamic).data ?? res;

      final list = NewsArticle.listFromApiResponse(payload);

      debugPrint("NEWS RAW TYPE: ${payload.runtimeType}");
      debugPrint("NEWS COUNT: ${list.length}");

      if (!mounted) return;
      setState(() {
        _items = list;
      });
    } catch (e, st) {
      debugPrint("NEWS LOAD ERROR: $e");
      debugPrint("$st");

      if (!mounted) return;
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
    }
  }

  void _openArticle(NewsArticle article) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NewsArticleDetailPage(article: article),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return AppScaffold(
      title: "News",
      menuKey: "news",
      child: RefreshIndicator(
        onRefresh: _loadNews,
        child: _loading
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
                children: const [
                  _NewsSkeletonCard(),
                  SizedBox(height: 14),
                  _NewsSkeletonCard(),
                  SizedBox(height: 14),
                  _NewsSkeletonCard(),
                ],
              )
            : _error.isNotEmpty
            ? _ErrorView(error: _error, onRetry: _loadNews)
            : _items.isEmpty
            ? _EmptyView(onRetry: _loadNews)
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
                children: [
                  _SectionTitle(titleA: "Top ", titleB: "News"),
                  const SizedBox(height: 12),
                  // Container(
                  //   width: double.infinity,
                  //   padding: const EdgeInsets.all(14),
                  //   decoration: BoxDecoration(
                  //     color: AppColors.card(context),
                  //     borderRadius: BorderRadius.circular(16),
                  //     border: Border.all(color: AppColors.border(context)),
                  //     boxShadow: [
                  //       BoxShadow(
                  //         color: Colors.black.withOpacity(isDark ? 0.16 : 0.06),
                  //         blurRadius: 10,
                  //         offset: const Offset(0, 3),
                  //       ),
                  //     ],
                  //   ),
                    // child: Row(
                    //   children: [
                    //     Container(
                    //       width: 42,
                    //       height: 42,
                    //       decoration: BoxDecoration(
                    //         color: AppColors.primary.withOpacity(0.14),
                    //         borderRadius: BorderRadius.circular(14),
                    //       ),
                    //       child: Icon(
                    //         Icons.newspaper_rounded,
                    //         color: AppColors.primaryAlt,
                    //       ),
                    //     ),
                    //     const SizedBox(width: 12),
                    //     Expanded(
                    //       child: Text(
                    //         "${_items.length} stories available",
                    //         style: TextStyle(
                    //           color: AppColors.text(context),
                    //           fontSize: 14,
                    //           fontWeight: FontWeight.w700,
                    //         ),
                    //       ),
                    //     ),
                    //   ],
                    // ),
                  // ),
                  const SizedBox(height: 14),
                  ..._items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _NewsCard(
                        article: item,
                        onTap: () => _openArticle(item),
                        onSeeMore: () => _openArticle(item),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class NewsArticleDetailPage extends StatelessWidget {
  final NewsArticle article;

  const NewsArticleDetailPage({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.pageGradient(context)),
        child: SafeArea(
          child: Column(
            children: [
              _DetailTopBar(onBack: () => Navigator.pop(context)),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailHeroMedia(article: article),
                      const SizedBox(height: 16),
                      _MetaRow(article: article),
                      const SizedBox(height: 12),
                      Text(
                        article.title,
                        style: TextStyle(
                          color: AppColors.text(context),
                          fontSize: 24,
                          height: 1.3,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (article.summary.isNotEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurface
                                : AppColors.lightSurfaceWarm,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.border(context),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.16),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.auto_awesome_rounded,
                                  color: AppColors.primaryAlt,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  article.summary,
                                  style: TextStyle(
                                    color: AppColors.text(context),
                                    fontSize: 14,
                                    height: 1.6,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 20),
                      _InlineSectionTitle(title: "Full Story"),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.card(context),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border(context)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(article.paragraphs.length, (
                            index,
                          ) {
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: index == article.paragraphs.length - 1
                                    ? 0
                                    : 16,
                              ),
                              child: Text(
                                article.paragraphs[index],
                                style: TextStyle(
                                  color: AppColors.text(context),
                                  fontSize: 15,
                                  height: 1.8,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.card(context),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border(context)),
                        ),
                        child: Text(
                          "Source: ${article.sourceLabel}",
                          style: TextStyle(
                            color: AppColors.textMuted(context),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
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

class _SectionTitle extends StatelessWidget {
  final String titleA;
  final String titleB;

  const _SectionTitle({required this.titleA, required this.titleB});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.text(context),
            ),
            children: [
              TextSpan(text: titleA),
              TextSpan(
                text: titleB,
                style: const TextStyle(color: Color(0xFFF7A600)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Container(
          height: 4,
          width: 120,
          decoration: BoxDecoration(
            color: const Color(0xFFF7A600),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}

class _NewsCard extends StatelessWidget {
  final NewsArticle article;
  final VoidCallback onTap;
  final VoidCallback onSeeMore;

  const _NewsCard({
    required this.article,
    required this.onTap,
    required this.onSeeMore,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.card(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border(context)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.16 : 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardMedia(article: article),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MetaRow(article: article),
                    const SizedBox(height: 10),
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.text(context),
                        fontSize: 17,
                        height: 1.35,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      article.summary,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textMuted(context),
                        fontSize: 14,
                        height: 1.55,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (article.isVideo)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.play_circle_fill_rounded,
                                  size: 16,
                                  color: AppColors.primaryAlt,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "Video",
                                  style: TextStyle(
                                    color: AppColors.text(context),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const Spacer(),
                        TextButton(
                          onPressed: onSeeMore,
                          child: Text(
                            "See More",
                            style: TextStyle(
                              color: AppColors.primaryAlt,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardMedia extends StatelessWidget {
  final NewsArticle article;

  const _CardMedia({required this.article});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (article.mediaUrl.isEmpty)
              _MediaFallback()
            else if (article.isVideo)
              _VideoPreview(url: article.mediaUrl)
            else
              Image.network(
                article.mediaUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _MediaFallback(),
              ),
            Positioned(
              left: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  article.isVideo ? "VIDEO" : "NEWS",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailHeroMedia extends StatelessWidget {
  final NewsArticle article;

  const _DetailHeroMedia({required this.article});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.18 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AspectRatio(
          aspectRatio: 16 / 10,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (article.mediaUrl.isEmpty)
                _MediaFallback()
              else if (article.isVideo)
                _VideoPreview(url: article.mediaUrl)
              else
                Image.network(
                  article.mediaUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _MediaFallback(),
                ),
              Positioned(
                left: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    article.isVideo ? "VIDEO" : "NEWS",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.45),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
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

class _MetaRow extends StatelessWidget {
  final NewsArticle article;

  const _MetaRow({required this.article});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.newspaper_rounded,
                size: 15,
                color: AppColors.primaryAlt,
              ),
              const SizedBox(width: 6),
              Text(
                article.sourceLabel,
                style: TextStyle(
                  color: AppColors.text(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.schedule_rounded,
              size: 15,
              color: AppColors.textMuted(context),
            ),
            const SizedBox(width: 4),
            Text(
              article.timeAgo,
              style: TextStyle(
                color: AppColors.textMuted(context),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DetailTopBar extends StatelessWidget {
  final VoidCallback onBack;

  const _DetailTopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
      child: Row(
        children: [
          _RoundIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: onBack,
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _InlineSectionTitle extends StatelessWidget {
  final String title;

  const _InlineSectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 22,
          decoration: BoxDecoration(
            color: AppColors.primaryAlt,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: AppColors.text(context),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border(context)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: AppColors.primaryAlt),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: AppColors.text(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card(context),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border(context)),
          ),
          child: Icon(icon, size: 18, color: AppColors.text(context)),
        ),
      ),
    );
  }
}

class _MediaFallback extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface(context),
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        size: 42,
        color: AppColors.textMuted(context),
      ),
    );
  }
}

class _VideoPreview extends StatefulWidget {
  final String url;

  const _VideoPreview({required this.url});

  @override
  State<_VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<_VideoPreview> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.url),
      );
      await controller.initialize();
      controller.setLooping(true);
      controller.play();
      if (!mounted) return;
      setState(() {
        _controller = controller;
        _ready = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed || _controller == null || !_ready) {
      return Stack(
        fit: StackFit.expand,
        children: [
          _MediaFallback(),
          const Center(
            child: Icon(
              Icons.play_circle_fill_rounded,
              size: 58,
              color: Colors.white,
            ),
          ),
        ],
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _controller!.value.size.width,
            height: _controller!.value.size.height,
            child: VideoPlayer(_controller!),
          ),
        ),
        Container(color: Colors.black.withOpacity(0.12)),
        const Center(
          child: Icon(
            Icons.play_circle_fill_rounded,
            size: 58,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _NewsSkeletonCard extends StatelessWidget {
  const _NewsSkeletonCard();

  @override
  Widget build(BuildContext context) {
    final color = AppColors.border(context).withOpacity(0.35);

    Widget box({required double h, double? w, BorderRadius? radius}) {
      return Container(
        height: h,
        width: w,
        decoration: BoxDecoration(
          color: color,
          borderRadius: radius ?? BorderRadius.circular(10),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            box(h: 180, radius: BorderRadius.circular(16)),
            const SizedBox(height: 12),
            box(h: 14, w: 110),
            const SizedBox(height: 10),
            box(h: 16),
            const SizedBox(height: 8),
            box(h: 16, w: double.infinity),
            const SizedBox(height: 8),
            box(h: 14, w: double.infinity),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 80),
        Icon(Icons.error_outline, color: AppColors.danger(context), size: 42),
        const SizedBox(height: 12),
        Text(
          "Failed to load news",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.text(context),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          error,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted(context), fontSize: 13),
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton(onPressed: onRetry, child: const Text("Retry")),
        ),
      ],
    );
  }
}

class _EmptyView extends StatelessWidget {
  final VoidCallback onRetry;

  const _EmptyView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 80),
        Icon(
          Icons.newspaper_outlined,
          color: AppColors.textMuted(context),
          size: 42,
        ),
        const SizedBox(height: 12),
        Text(
          "No news found",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.text(context),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton(
            onPressed: onRetry,
            child: const Text("Refresh"),
          ),
        ),
      ],
    );
  }
}

class NewsArticle {
  final String title;
  final String summary;
  final List<String> paragraphs;
  final String mediaUrl;
  final bool isVideo;
  final String sourceLabel;
  final String sourceUri;
  final DateTime? dateTime;
  final String timeAgo;

  const NewsArticle({
    required this.title,
    required this.summary,
    required this.paragraphs,
    required this.mediaUrl,
    required this.isVideo,
    required this.sourceLabel,
    required this.sourceUri,
    required this.dateTime,
    required this.timeAgo,
  });

  static List<NewsArticle> listFromApiResponse(dynamic json) {
    List rawList = [];

    if (json is List) {
      rawList = json;
    } else if (json is Map<String, dynamic>) {
      final data = json["data"];
      if (data is List) {
        rawList = data;
      } else if (data is Map<String, dynamic>) {
        if (data["items"] is List) {
          rawList = data["items"] as List;
        } else if (data["news"] is List) {
          rawList = data["news"] as List;
        } else {
          rawList = [data];
        }
      } else {
        rawList = [json];
      }
    }

    return rawList
        .map(
          (e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{},
        )
        .where((e) => e.isNotEmpty)
        .map((e) => NewsArticle.fromMap(e))
        .toList();
  }

  factory NewsArticle.fromMap(Map<String, dynamic> map) {
    final source = map["source"];
    final sourceTitle = source is Map
        ? (source["title"] ?? "News").toString()
        : "News";
    final sourceUri = source is Map ? (source["uri"] ?? "").toString() : "";

    final mediaUrl = _pickMediaUrl(map);
    final isVideo = _isVideoUrl(mediaUrl);

    final dateTimeRaw =
        (map["dateTime"] ?? map["publishedAt"] ?? map["published_at"] ?? "")
            .toString();
    final dt = DateTime.tryParse(dateTimeRaw)?.toLocal();

    final title =
        (map["title"] ??
                map["headline"] ??
                map["name"] ??
                map["newsTitle"] ??
                map["news_title"] ??
                "")
            .toString()
            .trim();

    final body =
        (map["body"] ??
                map["content"] ??
                map["description"] ??
                map["summary"] ??
                "")
            .toString()
            .trim();

    final paragraphs = _splitParagraphs(body);

    return NewsArticle(
      title: title.isNotEmpty ? title : _extractTitle(body),
      summary: body.isNotEmpty
          ? (paragraphs.isNotEmpty ? paragraphs.first : body)
          : "Content not available.",
      paragraphs: paragraphs.isNotEmpty
          ? paragraphs
          : ["Content not available."],
      mediaUrl: mediaUrl,
      isVideo: isVideo,
      sourceLabel: sourceTitle,
      sourceUri: sourceUri,
      dateTime: dt,
      timeAgo: _timeAgo(dt),
    );
  }

  static String _pickMediaUrl(Map<String, dynamic> map) {
    final keys = [
      "video",
      "videoUrl",
      "video_url",
      "media",
      "mediaUrl",
      "media_url",
      "image",
      "imageUrl",
      "image_url",
      "thumbnail",
      "thumb",
    ];

    for (final key in keys) {
      final value = map[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return "";
  }

  static bool _isVideoUrl(String url) {
    final u = url.toLowerCase();
    return u.endsWith(".mp4") ||
        u.endsWith(".m3u8") ||
        u.contains(".mp4?") ||
        u.contains(".m3u8?");
  }

  static List<String> _splitParagraphs(String body) {
    if (body.trim().isEmpty) return [];

    final cleaned = body.replaceAll('\r', '\n').trim();

    final splitByDoubleNewline = cleaned
        .split(RegExp(r'\n\s*\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (splitByDoubleNewline.length > 1) {
      return splitByDoubleNewline;
    }

    final splitByLine = cleaned
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (splitByLine.length > 1) {
      return splitByLine;
    }

    final sentenceParts = cleaned
        .split(RegExp(r'(?<=[.!?।])\s+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (sentenceParts.isEmpty) return [cleaned];

    final paragraphs = <String>[];
    final buffer = StringBuffer();

    for (final sentence in sentenceParts) {
      if (buffer.length + sentence.length > 260 && buffer.isNotEmpty) {
        paragraphs.add(buffer.toString().trim());
        buffer.clear();
      }
      if (buffer.isNotEmpty) buffer.write(' ');
      buffer.write(sentence);
    }

    if (buffer.isNotEmpty) {
      paragraphs.add(buffer.toString().trim());
    }

    return paragraphs;
  }

  static String _extractTitle(String body) {
    if (body.trim().isEmpty) return "News Detail";

    final firstLine = body.split('\n').first.trim();
    final firstSentence = firstLine
        .split(RegExp(r'(?<=[.!?।])\s+'))
        .first
        .trim();

    String title = firstSentence;
    if (title.length > 95) {
      title = "${title.substring(0, 92).trim()}...";
    }

    return title.isEmpty ? "News Detail" : title;
  }

  static String _timeAgo(DateTime? dt) {
    if (dt == null) return "Latest";

    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inSeconds < 60) return "Just now";
    if (diff.inMinutes < 60) return "${diff.inMinutes} min ago";
    if (diff.inHours < 24) return "${diff.inHours} hours ago";
    if (diff.inDays < 7) return "${diff.inDays} days ago";

    final months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];

    return "${dt.day} ${months[dt.month - 1]} ${dt.year}";
  }
}
