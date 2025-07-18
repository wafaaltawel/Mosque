import 'package:dio/dio.dart';
import 'package:quran/core/constants/baseUrl.dart';
import 'package:quran/data/models/listening_model.dart';
import 'package:quran/presentation/screens/login_screen.dart';
import '../../data/models/main_data_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran/data/models/my_group_model.dart';

class ApiService {
  final Dio dio;

  ApiService(this.dio);

  Future<dynamic> post(String path, {dynamic data, Options? options}) async {
    final response = await dio.post(path, data: data, options: options);
    return response.data;
  }

  Future<MainDataModel> fetchMainData() async {
    final teacherId = await SessionManager.getTeacherId(); // 🔥 نحصل على ID
    print("انا محفوظ بال كاش${teacherId}");
    if (teacherId == null) {
      throw Exception("Teacher ID is null. Please login again.");
    }

    final response = await dio.get(
      '${AppConstants.baseUrl}/teachers/mobile/$teacherId',
    );
    return MainDataModel.fromJson(response.data);
  }

  Future<List<ListeningModel>> fetchListeningData() async {
    final teacherId = await SessionManager.getTeacherId();
    if (teacherId == null) {
      throw Exception("Teacher ID is null. Please login again.");
    }
    final prefs = await SharedPreferences.getInstance();
    final campaignId = prefs.getInt('campaign_id');
    if (campaignId == null) {
      throw Exception("Campaign ID is null. Please select a campaign.");
    }
    final response = await dio.get(
      '${AppConstants.baseUrl}/saving-sessions/filter?dateTo=2025-12-31&dateFrom=2024-01-01&teacherId=$teacherId&campaignId=$campaignId',
    );
    final data = response.data;
    print('check your response: ');
    print(data);
    if (data is List) {
      return data.map((item) => ListeningModel.fromJson(item)).toList();
    } else {
      throw Exception("Unexpected response format: expected a list");
    }
  }

  Future<void> startListeningSession({
    required int studentId,
    required int startPage,
    required int endPage,
  }) async {
    final data = {
      'student_id': studentId,
      'start_page': startPage,
      'end_page': endPage,
    };

    await dio.post(
      '${AppConstants.baseUrl}/start-listening-session',
      data: data,
    ); // غيّر الرابط إذا لزم
  }

  Future<dynamic> get(String url, {Options? options}) async {
    final response = await dio.get(url, options: options);
    return response.data;
  }

  Future<MyStudent> fetchStudentById(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) throw Exception('No access token');
    final response = await dio.get(
      '${AppConstants.baseUrl}/students/$id',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    return MyStudent.fromJson(response.data);
  }
}
