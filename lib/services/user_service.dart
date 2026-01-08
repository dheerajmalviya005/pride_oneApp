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

  Future<Map<String, dynamic>> getLatestResultCalendar() async {
    final res = await ApiClient.dio.get("result-calendar/latest");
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
