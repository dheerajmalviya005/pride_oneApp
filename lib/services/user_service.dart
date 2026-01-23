import 'api_client.dart';

class UserService {
  Future<Map<String, dynamic>> getLatestIpos({
    String section = "current",
  }) async {
    final res = await ApiClient.dio.get(
      "ipo/latest",
      queryParameters: {"section": section},
    );
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> getLatestResultCalendar({
    int skip = 0,
    int limit = 20,
  }) async {
    final res = await ApiClient.dio.get(
      "result-calendar/latest",
      queryParameters: {"skip": skip, "limit": limit},
    );
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> getPreopenMovers({
    String index = "NIFTY50",
    int limit = 50,
  }) async {
    final res = await ApiClient.dio.get(
      "preopen-movers/",
      queryParameters: {"index": index, "limit": limit},
    );
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> getLatestCorporateActions() async {
    final res = await ApiClient.dio.get("corporate-action/latest");
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> getMarketAndSectors({List<int>? indices}) async {
    final qp = <String, dynamic>{};
    if (indices != null && indices.isNotEmpty) {
      qp["indices"] = indices.join(","); // "17,59"
    }

    final res = await ApiClient.dio.get(
      "market-and-sectors/",
      queryParameters: qp.isEmpty ? null : qp,
    );

    return Map<String, dynamic>.from(res.data);
  }
}
