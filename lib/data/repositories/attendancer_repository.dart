import 'package:quran/core/constants/baseUrl.dart';
import 'package:quran/core/network/api_service.dart';
import 'package:quran/data/models/attendancemodel.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

class AttendanceRepository {
  final ApiService api;

  AttendanceRepository(this.api);

  Future<void> sendAttendance(
    int groupId,
    int campaignId,
    List<AttendanceModel> list,
  ) async {
    final url = '${AppConstants.baseUrl}/attendance/batch-update';

    final payload = list.map((e) => e.toJson()).toList();

    await api.post(url, data: payload);
  }

  Future<List<AttendanceModel>> fetchStudentAttendance({
    required int groupId,
    required int studentId,
  }) async {
    final url =
        '${AppConstants.baseUrl}/attendance/group/$groupId/student/$studentId';
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final campaignId = prefs.getInt('campaign_id');
    if (token == null) throw Exception('No access token');
    if (campaignId == null) throw Exception('No campaign selected');
    final response = await api.dio.get(
      url,
      options: Options(
        headers: {'Authorization': 'Bearer $token', 'campaign_id': campaignId},
      ),
    );
    final data = response.data;
    if (data is List) {
      return data.map((e) => AttendanceModel.fromJson(e)).toList();
    } else {
      throw Exception('Unexpected response format');
    }
  }
}
