import 'package:dio/dio.dart';
import 'api_client.dart';
import '../screens/home_main_component/recommendations/reports_list.dart';
import '../screens/home_main_component/recommendations/research_list.dart';

class ResearchReportService {
  Future<List<ReportItem>> fetchReports({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        'research-reports/',
        queryParameters: {'page': page, 'page_size': pageSize},
      );

      final raw = response.data;
      print("SERVICE RAW REPORT DATA: $raw");

      final map = Map<String, dynamic>.from(raw as Map);
      final items = List<Map<String, dynamic>>.from(
        (map['items'] ?? []).map((e) => Map<String, dynamic>.from(e)),
      );

      print("SERVICE REPORT ITEMS LENGTH: ${items.length}");

      final reports = items.map((e) => ReportItem.fromJson(e)).toList();

      print("SERVICE REPORTS LENGTH: ${reports.length}");
      return reports;
    } on DioException catch (e) {
      print("SERVICE REPORT DIO ERROR: ${e.response?.data}");
      throw Exception(
        e.response?.data?['message']?.toString() ??
            e.message ??
            'Failed to load reports',
      );
    } catch (e) {
      print("SERVICE REPORT PARSE ERROR: $e");
      throw Exception('Failed to load reports');
    }
  }

  Future<List<ResearchItem>> fetchResearch({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        'narration/',
        queryParameters: {'page': page, 'page_size': pageSize},
      );

      final raw = response.data;
      print("SERVICE RAW RESEARCH DATA: $raw");

      final map = Map<String, dynamic>.from(raw as Map);
      final items = List<Map<String, dynamic>>.from(
        (map['items'] ?? []).map((e) => Map<String, dynamic>.from(e)),
      );

      print("SERVICE RESEARCH ITEMS LENGTH: ${items.length}");

      final research = items.map((e) => ResearchItem.fromJson(e)).toList();

      print("SERVICE RESEARCH LENGTH: ${research.length}");
      return research;
    } on DioException catch (e) {
      print("SERVICE RESEARCH DIO ERROR: ${e.response?.data}");
      throw Exception(
        e.response?.data?['message']?.toString() ??
            e.message ??
            'Failed to load research',
      );
    } catch (e) {
      print("SERVICE RESEARCH PARSE ERROR: $e");
      throw Exception('Failed to load research');
    }
  }
}
