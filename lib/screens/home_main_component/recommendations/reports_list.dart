import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/assets.dart';
import '../../../widgets/loader.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'dart:io';
import 'package:lottie/lottie.dart';
import '../../../screens/bottom_all_navigation/main_nav.dart';


const String _fileBaseUrl = "https://crm.pridecons.com/api/v1/static/";
const String _logoBaseUrl = "https://pridecons.com/api/v1/static/logo/";

String buildLogoUrl(String symbol) {
  final s = symbol.trim();
  final safe = Uri.encodeComponent(s.isEmpty ? "NA" : s);
  return "$_logoBaseUrl$safe.png";
}

String buildFileUrl(String? file) {
  if (file == null || file.trim().isEmpty) return "";
  final value = file.trim();

  if (value.startsWith("http://") || value.startsWith("https://")) {
    return value;
  }

  final cleanedBase = _fileBaseUrl.endsWith("/")
      ? _fileBaseUrl
      : "$_fileBaseUrl/";
  final cleanedPath = value.startsWith("/") ? value.substring(1) : value;

  return "$cleanedBase$cleanedPath";
}

class ReportCall {
  final String type; // INDEX / STOCK
  final String symbol;
  final String view;
  final double? entryAt;
  final double? buyAbove;
  final double? sellBelow;
  final double? target1;
  final double? target2;
  final double? stopLoss;
  final String narration;

  const ReportCall({
    required this.type,
    required this.symbol,
    required this.view,
    this.entryAt,
    this.buyAbove,
    this.sellBelow,
    this.target1,
    this.target2,
    this.stopLoss,
    required this.narration,
  });

  factory ReportCall.fromJson(Map<String, dynamic> json, String type) {
    double? parseNum(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    return ReportCall(
      type: type,
      symbol: (json['symbol'] ?? '').toString(),
      view: (json['view'] ?? '').toString(),
      entryAt: parseNum(json['entry_at']),
      buyAbove: parseNum(json['buy_above']),
      sellBelow: parseNum(json['sell_below']),
      target1: parseNum(json['t1']),
      target2: parseNum(json['t2']),
      stopLoss: parseNum(json['sl']),
      narration: (json['naration'] ?? json['narration'] ?? '').toString(),
    );
  }
}

class ReportItem {
  final String id;
  final String name;
  final String cmp;
  final String description;
  final String? fileUrl;
  final String? createdAt;
  final List<String> serviceMobile;
  final List<ReportCall> calls;

  const ReportItem({
    required this.id,
    required this.name,
    required this.cmp,
    required this.description,
    this.fileUrl,
    this.createdAt,
    this.serviceMobile = const [],
    this.calls = const [],
  });

  factory ReportItem.fromJson(Map<String, dynamic> json) {
    final rawStockData = json['stock_data'];
    final parsedCalls = _parseCalls(rawStockData);

    return ReportItem(
      id: (json['id'] ?? json['report_id'] ?? '').toString(),
      name: (json['title'] ?? 'N/A').toString(),
      cmp: '-',
      description: parsedCalls.isNotEmpty
          ? 'Tap to view detailed calls'
          : 'No stock data available',
      fileUrl: json['file']?.toString(),
      createdAt: json['created_at']?.toString(),
      serviceMobile:
          (json['service_mobile'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      calls: parsedCalls,
    );
  }

  static List<ReportCall> _parseCalls(dynamic rawStockData) {
    try {
      Map<String, dynamic> data;

      if (rawStockData == null) return [];

      if (rawStockData is Map<String, dynamic>) {
        data = rawStockData;
      } else if (rawStockData is Map) {
        data = Map<String, dynamic>.from(rawStockData);
      } else if (rawStockData is String && rawStockData.trim().isNotEmpty) {
        data = jsonDecode(rawStockData) as Map<String, dynamic>;
      } else {
        return [];
      }

      final List<ReportCall> result = [];

      final callsIndex = data['calls_index'];
      if (callsIndex is List) {
        for (final e in callsIndex) {
          if (e is Map<String, dynamic>) {
            result.add(ReportCall.fromJson(e, 'INDEX'));
          } else if (e is Map) {
            result.add(
              ReportCall.fromJson(Map<String, dynamic>.from(e), 'INDEX'),
            );
          }
        }
      }

      final callsStock = data['calls_stock'];
      if (callsStock is List) {
        for (final e in callsStock) {
          if (e is Map<String, dynamic>) {
            result.add(ReportCall.fromJson(e, 'STOCK'));
          } else if (e is Map) {
            result.add(
              ReportCall.fromJson(Map<String, dynamic>.from(e), 'STOCK'),
            );
          }
        }
      }

      return result;
    } catch (e) {
      debugPrint("Report parse error: $e");
      return [];
    }
  }
}

class ReportsList extends StatefulWidget {
  final List<ReportItem> data;
  final bool isLoading;
  final bool isRefreshing;
  final String? error;
  final Future<void> Function()? onRefresh;

  const ReportsList({
    super.key,
    required this.data,
    this.isLoading = false,
    this.isRefreshing = false,
    this.error,
    this.onRefresh,
  });

  @override
  State<ReportsList> createState() => _ReportsListState();
}

class _ReportsListState extends State<ReportsList> {
  final Set<String> expandedIds = {};

  @override
  void didUpdateWidget(covariant ReportsList oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.data.isNotEmpty && expandedIds.isEmpty) {
      final first = widget.data.first;
      if (first.calls.isNotEmpty) {
        expandedIds.add("${first.id}_${first.calls.first.symbol}_0");
      }
    }
  }

  void toggleExpand(String id) {
    setState(() {
      if (expandedIds.contains(id)) {
        expandedIds.remove(id);
      } else {
        expandedIds.add(id);
      }
    });
  }

  String _formatDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '';
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];

      final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final minute = dt.minute.toString().padLeft(2, '0');
      final amPm = dt.hour >= 12 ? 'PM' : 'AM';

      return '${dt.day} ${months[dt.month - 1]} ${dt.year} - $hour:$minute $amPm';
    } catch (_) {
      return '';
    }
  }

  String _formatPrice(double? value) {
    if (value == null) return '-';
    if (value == value.roundToDouble()) {
      return "₹${value.toInt()}";
    }
    return "₹${value.toStringAsFixed(2)}";
  }

  Color _viewColor(String view) {
    final v = view.trim().toUpperCase();
    if (v == "BULLISH" || v == "BUY") return const Color(0xFF16A34A);
    if (v == "BEARISH" || v == "SELL") return const Color(0xFFDC2626);
    return const Color(0xFFB45309);
  }

  Future<void> _downloadFile(String? fileUrl) async {
    try {
      final url = buildFileUrl(fileUrl);
      if (url.isEmpty) return;

      final dir = await getApplicationDocumentsDirectory();

      final fileName = url.split('/').last;
      final filePath = "${dir.path}/$fileName";

      final dio = Dio();

      // show loader (optional)
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      await dio.download(
        url,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            debugPrint(
              "Downloading: ${(received / total * 100).toStringAsFixed(0)}%",
            );
          }
        },
      );

      Navigator.pop(context); // remove loader

      // open file inside app
      await OpenFilex.open(filePath);
    } catch (e) {
      Navigator.pop(context);
      debugPrint("Download error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => _reportSkeletonCard(),
      );
    }

    return Stack(
      children: [
        RefreshIndicator(
          color: AppColors.primary,
          onRefresh: widget.onRefresh ?? () async {},
          child: widget.error != null
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 20),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary, width: 1),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 40,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 10),
                          Text(widget.error!, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: widget.onRefresh,
                            child: const Text("Retry"),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : widget.data.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    // SizedBox(
                    //   height:
                    //       MediaQuery.of(context).size.height *
                    //       0.7, // full screen feel
                    //   child: Center(
                    //     child: Container(
                    //       margin: const EdgeInsets.only(top: 10),
                    //       padding: const EdgeInsets.all(16),
                    //       decoration: BoxDecoration(
                    //         color: AppColors.card(context),
                    //         borderRadius: BorderRadius.circular(16),
                    //       ),
                    //       child: Column(
                    //         mainAxisSize: MainAxisSize.min,
                    //         children: [
                    //           SizedBox(
                    //             height: 240,
                    //             width: 240,
                    //             child: Lottie.network(
                    //               'https://lottie.host/86fe2703-bc11-4c23-a7ff-e9856908dcec/ZuJbgvnP4s.json',
                    //               repeat: true,
                    //               animate: true,
                    //             ),
                    //           ),

                    //            SizedBox(
                    //               width: double.infinity,
                    //               child: ElevatedButton(
                    //                 onPressed: () {
                    //                   Navigator.pushReplacement(
                    //                     context,
                    //                     MaterialPageRoute(
                    //                       builder: (_) => MainNav(
                    //                         initialIndex: 3,
                    //                       ), // 👈 PlanGridScreen
                    //                     ),
                    //                   );
                    //                 },

                    //                 style: ElevatedButton.styleFrom(
                    //                   padding: const EdgeInsets.symmetric(
                    //                     vertical: 12,
                    //                   ),
                    //                   backgroundColor: AppColors.primary,
                    //                   shape: RoundedRectangleBorder(
                    //                     borderRadius: BorderRadius.circular(10),
                    //                   ),
                    //                   elevation: 0,
                    //                 ),

                    //                 child: const Text(
                    //                   "Activate Research Report.",
                    //                   style: TextStyle(
                    //                     color: Colors.white,
                    //                     fontSize: 14,
                    //                     fontWeight: FontWeight.w600,
                    //                   ),
                    //                 ),
                    //               ),
                    //             ),
                    //           // const SizedBox(height: 10),
                    //           // Text(
                    //           //   "Reports will appear here once available",
                    //           //   style: TextStyle(
                    //           //     color: AppColors.text(context),
                    //           //     fontSize: 15,
                    //           //     fontWeight: FontWeight.w700,
                    //           //   ),
                    //           // ),
                    //         ],
                    //       ),
                    //     ),
                    //   ),
                    // ),
                     SizedBox(
                      height: MediaQuery.of(context).size.height,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(
                            top: 20,
                          ), // 👈 top 10px
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.card(context),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  height: 240,
                                  width: 240,
                                  child: Lottie.network(
                                    'https://lottie.host/86fe2703-bc11-4c23-a7ff-e9856908dcec/ZuJbgvnP4s.json',
                                    repeat: true,
                                    animate: true,
                                    frameRate: FrameRate.max,
                                  ),
                                ),
                                
                                /// 🔥 CTA Button
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => MainNav(
                                            initialIndex: 3,
                                          ), // 👈 PlanGridScreen
                                        ),
                                      );
                                    },

                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      backgroundColor: AppColors.primary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      elevation: 0,
                                    ),

                                    child: const Text(
                                      "Activate Research Services",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 4),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.90,
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary, width: 1),
                    ),
                    child: Column(
                      children: [
                        _headerCard(context),
                        const SizedBox(height: 10),
                        ...widget.data.map((report) {
                          return Column(
                            children: [
                              ...List.generate(report.calls.length, (index) {
                                final call = report.calls[index];
                                final expandKey =
                                    "${report.id}_${call.symbol}_$index";
                                final isOpen = expandedIds.contains(expandKey);

                                return InkWell(
                                  onTap: () => toggleExpand(expandKey),
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF7F3E6),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: const Color(0xFFE4C46B),
                                        width: 1.2,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            _symbolLogo(call.symbol),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Expanded(
                                                        child: Wrap(
                                                          spacing: 8,
                                                          runSpacing: 6,
                                                          crossAxisAlignment:
                                                              WrapCrossAlignment
                                                                  .center,
                                                          children: [
                                                            Text(
                                                              report.name,
                                                              style: const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                fontSize: 13.5,
                                                                color: Color(
                                                                  0xFF222222,
                                                                ),
                                                              ),
                                                            ),
                                                            Container(
                                                              padding:
                                                                  const EdgeInsets.symmetric(
                                                                    horizontal:
                                                                        10,
                                                                    vertical: 4,
                                                                  ),
                                                              decoration: BoxDecoration(
                                                                color: AppColors
                                                                    .primary,
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      8,
                                                                    ),
                                                              ),
                                                              child: Text(
                                                                call.type,
                                                                style: const TextStyle(
                                                                  fontSize: 9,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w800,
                                                                  color: Colors
                                                                      .white,
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    "${report.name}  ${call.symbol}",
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      color: Color(0xFF666666),
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 10,
                                                          vertical: 5,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: _viewColor(
                                                        call.view,
                                                      ).withOpacity(0.10),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      call.view.toUpperCase(),
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color: _viewColor(
                                                          call.view,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 6,
                                              ),
                                              child: Icon(
                                                isOpen
                                                    ? AppIcons.featherChevronUp
                                                    : AppIcons
                                                          .featherChevronDown,
                                                size: 20,
                                                color: const Color(0xFF111111),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (isOpen) ...[
                                          const SizedBox(height: 12),
                                          _detailsBox(context, call),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
                          );
                        }),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
        ),
        if (widget.isRefreshing)
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.92),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _headerCard(BuildContext context) {
    final firstItem = widget.data.isNotEmpty ? widget.data.first : null;
    final firstCall = (firstItem != null && firstItem.calls.isNotEmpty)
        ? firstItem.calls.first
        : null;

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.asset(AppAssets.prideLogo, fit: BoxFit.contain),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                firstItem?.name ?? "Report",
                style: const TextStyle(
                  fontSize: 16.7,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF000000),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                firstCall == null
                    ? (firstItem?.name ?? "")
                    : "${firstItem?.name ?? ""}  ${firstCall.symbol}",
                style: const TextStyle(
                  fontSize: 10.50,
                  color: Color(0xFF555555),
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _formatDate(firstItem?.createdAt).isEmpty
                    ? "Pride Trading Consultancy Pvt. Ltd."
                    : _formatDate(firstItem?.createdAt),
                style: const TextStyle(
                  fontSize: 10.50,
                  color: Color(0xFF555555),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: () => _downloadFile(firstItem?.fileUrl),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEFAF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              AppIcons.featherDownload,
              size: 22,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _symbolLogo(String symbol) {
    final logoUrl = buildLogoUrl(symbol);

    return Container(
      width: 54,
      height: 58,
      decoration: BoxDecoration(
        color: const Color(0xFFE9E7E1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD9D5CB)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Image.network(
            logoUrl,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) {
              return Center(
                child: Text(
                  symbol.isEmpty
                      ? "NA"
                      : symbol.length <= 3
                      ? symbol.toUpperCase()
                      : symbol.substring(0, 3).toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: Color(0xFF2A2A2A),
                  ),
                ),
              );
            },
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _detailsBox(BuildContext context, ReportCall call) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withOpacity(0.18)),
      ),
      child: Column(
        children: [
          if (call.entryAt != null)
            _detailRow("Entry At", _formatPrice(call.entryAt)),
          if (call.buyAbove != null)
            _detailRow("Buy Above", _formatPrice(call.buyAbove)),
          if (call.sellBelow != null)
            _detailRow("Sell Below", _formatPrice(call.sellBelow)),
          if (call.target1 != null)
            _detailRow("Target 1", _formatPrice(call.target1)),
          if (call.target2 != null)
            _detailRow("Target 2", _formatPrice(call.target2)),
          if (call.stopLoss != null)
            _detailRow("Stop Loss", _formatPrice(call.stopLoss)),
          _detailRow(
            "Trend",
            call.view.toUpperCase(),
            valueColor: _viewColor(call.view),
          ),
          if (call.narration.trim().isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withOpacity(0.18)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Reason",
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    call.narration,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF555555),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _detailRow(String key, String value, {Color? valueColor}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.22),
          width: 1,
        ),
        color: Colors.white,
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(
                  key,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 11.8,
                    color: Color(0xFF333333),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  AppIcons.antArrowRight,
                  size: 18,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
          Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 11.6,
              fontWeight: FontWeight.w700,
              color: valueColor ?? const Color(0xFF58BD7D),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reportSkeletonCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F3E6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE4C46B), width: 1.2),
      ),
      child: Column(
        children: const [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(height: 58, width: 54, radius: 14),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(width: 170, height: 14),
                    SizedBox(height: 8),
                    SkeletonLine(width: 130, height: 10),
                    SizedBox(height: 8),
                    SkeletonLine(width: 70, height: 24),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          SkeletonBox(height: 42, radius: 14),
          SizedBox(height: 8),
          SkeletonBox(height: 42, radius: 14),
          SizedBox(height: 8),
          SkeletonBox(height: 42, radius: 14),
        ],
      ),
    );
  }
}
