import 'package:quran/data/models/listening_model.dart';

import '../../core/network/api_service.dart';

class ListeningRepository {
  final ApiService api;

  ListeningRepository(this.api);

  Future<List<ListeningModel>> getListeningData() {
    return api.fetchListeningData();
  }

  Future<List<ListeningModel>> fetchSavingSessions({
    required int campaignId,
    required int teacherId,
    required int studentId,
  }) async {
    final response = await api.dio.get(
      '/saving-sessions/filter',
      queryParameters: {
        'campaignId': campaignId,
        'teacherId': teacherId,
        'studentId': studentId,
      },
    );
    final data = response.data;
    if (data is List) {
      return data.map((e) => ListeningModel.fromJson(e)).toList();
    } else {
      throw Exception('Unexpected response format');
    }
  }
}
