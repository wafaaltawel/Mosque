import 'package:dio/dio.dart';
import 'package:quran/core/constants/baseUrl.dart';
import 'package:quran/core/network/api_service.dart';
import 'package:quran/data/models/evaluation_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EvaluationRepository {
  final ApiService api;

  EvaluationRepository(this.api);

  Future<List<Evaluation>> fetchEvaluations() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final campaignId = prefs.getInt('campaign_id');
    if (token == null) throw Exception('No access token');

    final response = await api.get(
      '${AppConstants.baseUrl}/evaluations',
      options: Options(
        headers: {'Authorization': 'Bearer $token', 'campaign_id': campaignId},
      ),
    );
    final data = response;
    if (data is List) {
      return data.map((e) => Evaluation.fromJson(e)).toList();
    } else {
      throw Exception('Unexpected response format');
    }
  }
}
