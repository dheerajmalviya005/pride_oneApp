import 'dart:convert';

StockDetailModel stockDetailModelFromJson(String str) =>
    StockDetailModel.fromJson(json.decode(str) as Map<String, dynamic>);

class StockDetailModel {
  final String source;
  final String symbol;
  final String fetchDate;
  final StockData? data;
  final String? error;

  StockDetailModel({
    required this.source,
    required this.symbol,
    required this.fetchDate,
    required this.data,
    required this.error,
  });

  factory StockDetailModel.fromJson(Map<String, dynamic> json) {
    final rawData = (json['data'] ?? <String, dynamic>{}) as Map<String, dynamic>;
    final apiError = rawData['error']?.toString();

    return StockDetailModel(
      source: (json['source'] ?? '').toString(),
      symbol: (json['symbol'] ?? '').toString(),
      fetchDate: (json['fetch_date'] ?? '').toString(),
      data: apiError == null ? StockData.fromJson(rawData) : null,
      error: apiError,
    );
  }

  bool get hasError => (error ?? '').trim().isNotEmpty;
}
class RecentNewsItem {
  final String thumbnailImage;
  final String listimage;
  final String bigImage;
  final String headline;
  final String source;
  final String summary;
  final String lastPublishedDate;
  final String date;
  final int timeToRead;
  final String? videoBody;

  RecentNewsItem({
    required this.thumbnailImage,
    required this.listimage,
    required this.bigImage,
    required this.headline,
    required this.source,
    required this.summary,
    required this.lastPublishedDate,
    required this.date,
    required this.timeToRead,
    required this.videoBody,
  });

  factory RecentNewsItem.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;

    return RecentNewsItem(
      thumbnailImage: (json['thumbnailImage'] ?? '').toString(),
      listimage: (json['listimage'] ?? '').toString(),
      bigImage: (json['bigImage'] ?? '').toString(),
      headline: (json['headline'] ?? json['title'] ?? '').toString(),
      source: (json['source'] ?? '').toString(),
      summary: (json['summary'] ?? json['description'] ?? '').toString(),
      lastPublishedDate: (json['lastPublishedDate'] ?? '').toString(),
      date: (json['date'] ?? '').toString(),
      timeToRead: parseInt(json['timeToRead']),
      videoBody: json['videoBody']?.toString(),
    );
  }
}
class StockData {
  final String companyName;
  final String industry;
  final CompanyProfile companyProfile;
  final CurrentPrice currentPrice;
  final List<StockTechnicalPoint> stockTechnicalData;
  final String percentChange;
  final String yearHigh;
  final String yearLow;
  final List<FinancialYearData> financials;
final List<RecentNewsItem> recentNews;

  StockData({
    required this.companyName,
    required this.industry,
    required this.companyProfile,
    required this.currentPrice,
    required this.stockTechnicalData,
    required this.percentChange,
    required this.yearHigh,
    required this.yearLow,
    required this.financials,
    required this.recentNews,
  });

  factory StockData.fromJson(Map<String, dynamic> json) {
    return StockData(
      companyName: (json['companyName'] ?? '').toString(),
      industry: (json['industry'] ?? '').toString(),
      companyProfile: CompanyProfile.fromJson(
        (json['companyProfile'] ?? {}) as Map<String, dynamic>,
      ),
      currentPrice: CurrentPrice.fromJson(
        (json['currentPrice'] ?? {}) as Map<String, dynamic>,
      ),
      stockTechnicalData: ((json['stockTechnicalData'] ?? []) as List)
          .map((e) => StockTechnicalPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      percentChange: (json['percentChange'] ?? '0').toString(),
      yearHigh: (json['yearHigh'] ?? '0').toString(),
      yearLow: (json['yearLow'] ?? '0').toString(),
      financials: ((json['financials'] ?? []) as List)
          .map((e) => FinancialYearData.fromJson(e as Map<String, dynamic>))
          .toList(),
          recentNews: ((json['recentNews'] ?? []) as List)
    .map((e) => RecentNewsItem.fromJson(e as Map<String, dynamic>))
    .toList(),
    );
  }
}

class CompanyProfile {
  final String companyDescription;
  final String mgIndustry;
  final String isInId;
  final String exchangeCodeBse;
  final String exchangeCodeNse;
  final List<Officer> officers;
  final List<PeerCompany> peerCompanyList;

  CompanyProfile({
    required this.companyDescription,
    required this.mgIndustry,
    required this.isInId,
    required this.exchangeCodeBse,
    required this.exchangeCodeNse,
    required this.officers,
    required this.peerCompanyList,
  });

  factory CompanyProfile.fromJson(Map<String, dynamic> json) {
    final officersJson = ((json['officers'] ?? {}) as Map<String, dynamic>);
    final officerList = ((officersJson['officer'] ?? []) as List)
        .map((e) => Officer.fromJson(e as Map<String, dynamic>))
        .toList();

    return CompanyProfile(
      companyDescription: (json['companyDescription'] ?? '').toString(),
      mgIndustry: (json['mgIndustry'] ?? '').toString(),
      isInId: (json['isInId'] ?? '').toString(),
      exchangeCodeBse: (json['exchangeCodeBse'] ?? '').toString(),
      exchangeCodeNse: (json['exchangeCodeNse'] ?? '').toString(),
      officers: officerList,
      peerCompanyList: ((json['peerCompanyList'] ?? []) as List)
          .map((e) => PeerCompany.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Officer {
  final int rank;
  final String firstName;
  final String? middleName;
  final String lastName;
  final String? age;
  final String title;

  Officer({
    required this.rank,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.age,
    required this.title,
  });

  factory Officer.fromJson(Map<String, dynamic> json) {
    final titleJson = (json['title'] ?? {}) as Map<String, dynamic>;
    return Officer(
      rank: int.tryParse((json['rank'] ?? 0).toString()) ?? 0,
      firstName: (json['firstName'] ?? '').toString(),
      middleName: json['mI']?.toString(),
      lastName: (json['lastName'] ?? '').toString(),
      age: json['age']?.toString(),
      title: (titleJson['Value'] ?? '').toString(),
    );
  }

  String get fullName {
    final parts = [
      firstName,
      if ((middleName ?? '').trim().isNotEmpty) middleName!,
      lastName,
    ];
    return parts.join(' ').trim();
  }
}

class PeerCompany {
  final String tickerId;
  final String companyName;
  final double priceToBookValueRatio;
  final double priceToEarningsValueRatio;
  final double marketCap;
  final double price;
  final double percentChange;
  final double netChange;
  final double dividendYield;
  final String overallRating;
  final double ylow;
  final double yhigh;
  final String imageUrl;

  PeerCompany({
    required this.tickerId,
    required this.companyName,
    required this.priceToBookValueRatio,
    required this.priceToEarningsValueRatio,
    required this.marketCap,
    required this.price,
    required this.percentChange,
    required this.netChange,
    required this.dividendYield,
    required this.overallRating,
    required this.ylow,
    required this.yhigh,
    required this.imageUrl,
  });

  factory PeerCompany.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic v) => double.tryParse(v.toString()) ?? 0;

    return PeerCompany(
      tickerId: (json['tickerId'] ?? '').toString(),
      companyName: (json['companyName'] ?? '').toString(),
      priceToBookValueRatio: toDouble(json['priceToBookValueRatio']),
      priceToEarningsValueRatio: toDouble(json['priceToEarningsValueRatio']),
      marketCap: toDouble(json['marketCap']),
      price: toDouble(json['price']),
      percentChange: toDouble(json['percentChange']),
      netChange: toDouble(json['netChange']),
      dividendYield: toDouble(json['dividendYieldIndicatedAnnualDividend']),
      overallRating: (json['overallRating'] ?? '').toString(),
      ylow: toDouble(json['ylow']),
      yhigh: toDouble(json['yhigh']),
      imageUrl: (json['imageUrl'] ?? '').toString(),
    );
  }
}

class CurrentPrice {
  final String bse;
  final String nse;

  CurrentPrice({
    required this.bse,
    required this.nse,
  });

  factory CurrentPrice.fromJson(Map<String, dynamic> json) {
    return CurrentPrice(
      bse: (json['BSE'] ?? '0').toString(),
      nse: (json['NSE'] ?? '0').toString(),
    );
  }
}

class StockTechnicalPoint {
  final int days;
  final double bsePrice;
  final double nsePrice;

  StockTechnicalPoint({
    required this.days,
    required this.bsePrice,
    required this.nsePrice,
  });

  factory StockTechnicalPoint.fromJson(Map<String, dynamic> json) {
    return StockTechnicalPoint(
      days: int.tryParse((json['days'] ?? 0).toString()) ?? 0,
      bsePrice: double.tryParse((json['bsePrice'] ?? '0').toString()) ?? 0,
      nsePrice: double.tryParse((json['nsePrice'] ?? '0').toString()) ?? 0,
    );
  }
}

class FinancialYearData {
  final String fiscalYear;
  final String endDate;
  final String type;
  final Map<String, List<FinancialItem>> stockFinancialMap;

  FinancialYearData({
    required this.fiscalYear,
    required this.endDate,
    required this.type,
    required this.stockFinancialMap,
  });

  factory FinancialYearData.fromJson(Map<String, dynamic> json) {
    final rawMap = (json['stockFinancialMap'] ?? <String, dynamic>{})
        as Map<String, dynamic>;

    final parsed = <String, List<FinancialItem>>{};
    for (final entry in rawMap.entries) {
      parsed[entry.key] = ((entry.value ?? []) as List)
          .map((e) => FinancialItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return FinancialYearData(
      fiscalYear: (json['FiscalYear'] ?? '').toString(),
      endDate: (json['EndDate'] ?? '').toString(),
      type: (json['Type'] ?? '').toString(),
      stockFinancialMap: parsed,
    );
  }
}

class FinancialItem {
  final String displayName;
  final String key;
  final String value;

  FinancialItem({
    required this.displayName,
    required this.key,
    required this.value,
  });

  factory FinancialItem.fromJson(Map<String, dynamic> json) {
    return FinancialItem(
      displayName: (json['displayName'] ?? '').toString().trim(),
      key: (json['key'] ?? '').toString(),
      value: (json['value'] ?? '').toString(),
    );
  }
}

class StockNewsItem {
  final String title;
  final String source;
  final String time;
  final String summary;

  StockNewsItem({
    required this.title,
    required this.source,
    required this.time,
    required this.summary,
  });
}