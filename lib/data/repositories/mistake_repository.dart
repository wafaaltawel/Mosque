import 'package:quran/core/network/api_service.dart';
import 'package:quran/data/models/mistake_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:quran/core/constants/baseUrl.dart';

class MistakeRepository {
  final ApiService api;

  MistakeRepository(this.api);

  Future<List<Mistake>> fetchMistakes() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final campaignId = prefs.getInt('campaign_id');
    if (token == null) throw Exception('No access token');
    if (campaignId == null) throw Exception('No campaign selected');

    final response = await api.get(
      '${AppConstants.baseUrl}/mistakes',
      options: Options(
        headers: {'Authorization': 'Bearer $token', 'campaign_id': campaignId},
      ),
    );
    if (response is List) {
      return response.map((e) => Mistake.fromJson(e)).toList();
    } else {
      throw Exception('Unexpected response format');
    }
  }
}
