// calendar_models.dart
class ResultCalendarItem {
  final String? id;
  final String? stockName;
  final String? stockShortName;
  final String? scId;
  final String? mcSymbol;
  final String? tradingSymbol;
  final String? symbol;
  final String? resultType;
  final double? price;
  final double? change;
  final double? priceChangePercent;
  final String? date;
  final String? eventType;
  final String? description;
  final String? exchange;
  final String? announced;
  final String? exDate;

  ResultCalendarItem({
    this.id,
    this.stockName,
    this.stockShortName,
    this.scId,
    this.mcSymbol,
    this.tradingSymbol,
    this.symbol,
    this.resultType,
    this.price,
    this.change,
    this.priceChangePercent,
    this.date,
    this.eventType,
    this.description,
    this.exchange,
    this.announced,
    this.exDate,
  });

  factory ResultCalendarItem.fromJson(Map<String, dynamic> json) {
    return ResultCalendarItem(
      id: json['scId']?.toString(),
      stockName: json['stockName']?.toString(),
      stockShortName: json['stockShortName']?.toString(),
      scId: json['scId']?.toString(),
      mcSymbol: json['mcSymbol']?.toString(),
      tradingSymbol: json['symbol']?.toString(),
      symbol: json['symbol']?.toString(),
      resultType: json['resultType']?.toString(),
      price: json['ltp'] != null
          ? double.tryParse(json['ltp'].toString())
          : null,
      change: json['change'] != null
          ? double.tryParse(json['change'].toString())
          : null,
      priceChangePercent: json['changePct'] != null
          ? double.tryParse(json['changePct'].toString())
          : null,
      date: json['date']?.toString(),
      eventType: json['eventType']?.toString(),
      description: json['description']?.toString(),
      exchange: json['exchange']?.toString(),
      announced: json['announced']?.toString(),
      exDate: json['exDate']?.toString(),
    );
  }
}
