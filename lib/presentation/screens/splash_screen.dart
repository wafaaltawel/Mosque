import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran/data/repositories/main_repositries.dart';
import 'package:quran/data/models/my_group_model.dart';
import 'package:quran/presentation/blocs/main/main_bloc.dart';
import 'package:quran/presentation/blocs/main/main_event.dart';
import 'package:quran/core/network/dio_helper.dart';
import 'package:quran/core/network/api_service.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    _checkLoginStatus(context);
    return const Scaffold(
      backgroundColor: Color(0xFF2b836b),
      body: Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> _checkLoginStatus(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final teacherId = prefs.getInt('teacher_id');
    final campaignId = prefs.getInt('campaign_id');
    final groupId = prefs.getInt('group_id');

    await Future.delayed(const Duration(seconds: 1));

    if (token != null && teacherId != null && !_isTokenExpired(token)) {
      if (campaignId != null && groupId != null) {
        // Try to restore group and go to /home
        try {
          final mainRepo = MainRepository(
            // Use the same ApiService/DioHelper as in main.dart
            // This is safe because DioHelper.createDio() is a static method
            // and MainRepository is lightweight
            // If you want to optimize, you can use a singleton pattern
            // but for now, this is fine for splash logic
            // (alternatively, you could pass it via InheritedWidget)
            // But for now, just create a new one:
            // (import needed above)
            ApiService(DioHelper.createDio()),
          );
          final groups = await mainRepo.fetchMyGroupsV2(campaignId);
          final group = groups.firstWhere(
            (g) => g.id == groupId,
            orElse: () => groups.isNotEmpty
                ? groups[0]
                : throw Exception('No groups found'),
          );
          if (group != null) {
            // Set group in MainBloc
            // ignore: use_build_context_synchronously
            context.read<MainBloc>().add(
              SetSelectedGroup(group, group.students),
            );
            // ignore: use_build_context_synchronously
            Navigator.pushReplacementNamed(context, '/home');
            return;
          } else {
            // If group not found, fallback to groups selection
            // ignore: use_build_context_synchronously
            Navigator.pushReplacementNamed(context, '/groups');
            return;
          }
        } catch (e) {
          // If any error, fallback to groups selection
          // ignore: use_build_context_synchronously
          Navigator.pushReplacementNamed(context, '/groups');
          return;
        }
      } else if (campaignId != null) {
        Navigator.pushReplacementNamed(context, '/groups');
        return;
      } else {
        Navigator.pushReplacementNamed(context, '/campaigns');
        return;
      }
    } else {
      // حذف البيانات المنتهية
      await prefs.remove('token');
      await prefs.remove('teacher_id');
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  bool _isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;

      final payload = json.decode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      final exp = payload['exp'];

      if (exp == null) return true;

      final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      return DateTime.now().isAfter(expiryDate);
    } catch (e) {
      return true; // إذا فشل التحليل نعتبر التوكن غير صالح
    }
  }
}
