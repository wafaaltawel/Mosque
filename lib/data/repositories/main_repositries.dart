import '../../core/network/api_service.dart';
import '../models/main_data_model.dart';
import 'package:quran/data/models/campaign_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:quran/core/constants/baseUrl.dart';
import 'package:quran/data/models/my_group_model.dart';

class MainRepository {
  final ApiService api;

  MainRepository(this.api);

  Future<MainDataModel> getMainData() {
    return api.fetchMainData();
  }

  Future<List<CampaignModel>> fetchMyCampaigns() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) throw Exception('No access token');

    final response = await api.dio.get(
      '${AppConstants.baseUrl}/campaigns/my-campaigns',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    final data = response.data;
    if (data is List) {
      return data.map((e) => CampaignModel.fromJson(e)).toList();
    } else {
      throw Exception('Unexpected response format');
    }
  }

  Future<List<MyGroup>> fetchMyGroupsV2(int campaignId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) throw Exception('No access token');

    final response = await api.dio.get(
      '${AppConstants.baseUrl}/groups/my-groups',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'campaign-id': campaignId.toString(),
        },
      ),
    );
    final data = response.data;
    if (data is List) {
      return data.map((e) => MyGroup.fromJson(e)).toList();
    } else {
      throw Exception('Unexpected response format');
    }
  }

  Future<MyStudent> fetchStudentById(int id) {
    return api.fetchStudentById(id);
  }
}

// //  لل تجريب
// import 'package:quran/data/models/main_data_model.dart';

// import '../models/studentinfo_model.dart';

// class MainRepository {
//   Future<MainDataModel> getMainData() async {
//     // تأخير وهمي لمحاكاة تحميل البيانات
//     await Future.delayed(Duration(seconds: 1));

//     return MainDataModel(
//       mosqueName: "مسجد الفرقان",
//       className: "حلقة النور",
//       teacherName: "الشيخ أحمد",
//       students: [
//         StudentInfoModel(
//           name: "علي محمد",
//           image: "https://via.placeholder.com/150",
//           grade: "الصف الرابع",
//         ),
//         StudentInfoModel(
//           name: "سعيد عبد الله",
//           image: "https://via.placeholder.com/150",
//           grade: "الصف الخامس",
//         ),
//         StudentInfoModel(
//           name: "فهد صالح",
//           image: "https://via.placeholder.com/150",
//           grade: "الصف السادس",
//         ),
//         StudentInfoModel(
//           name: "علي محمد",
//           image: "https://via.placeholder.com/150",
//           grade: "الصف الرابع",
//         ),
//         StudentInfoModel(
//           name: "علي محمد",
//           image: "https://via.placeholder.com/150",
//           grade: "الصف الرابع",
//         ),
//         StudentInfoModel(
//           name: "علي محمد",
//           image: "https://via.placeholder.com/150",
//           grade: "الصف الرابع",
//         ),
//         StudentInfoModel(
//           name: "علي محمد",
//           image: "https://via.placeholder.com/150",
//           grade: "الصف الرابع",
//         ),
//         StudentInfoModel(
//           name: "علي محمد",
//           image: "https://via.placeholder.com/150",
//           grade: "الصف الرابع",
//         ),
//       ],
//     );
//   }
// }
