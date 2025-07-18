import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran/data/repositories/auth_repository.dart';
import 'package:quran/data/repositories/main_repositries.dart';
import 'package:quran/data/repositories/teacher_repository.dart';
import 'package:quran/presentation/blocs/auth/auth_bloc.dart';

import 'package:quran/presentation/blocs/teacher/teacher_bloc.dart';
import 'package:quran/presentation/blocs/main/main_bloc.dart';
import 'package:quran/presentation/screens/attendance_screen.dart';
import 'package:quran/presentation/screens/home_screen.dart';
import 'package:quran/presentation/screens/login_screen.dart';
import 'package:quran/presentation/screens/main_screen.dart';
import 'package:quran/presentation/screens/splash_screen.dart';
import 'package:quran/presentation/screens/campaigns_screen.dart';
import 'package:quran/presentation/screens/groups_screen.dart';
import 'package:quran/presentation/screens/listening_screen.dart';
import 'package:quran/data/repositories/evaluation_repository.dart';
import 'package:quran/presentation/blocs/evaluation/evaluation_bloc.dart';
import 'package:quran/data/repositories/mistake_repository.dart';
import 'package:quran/presentation/blocs/mistake/mistake_bloc.dart';
import 'package:quran/presentation/screens/mistakes_screen.dart';
import 'core/network/api_service.dart';
import 'core/network/dio_helper.dart';

void main() {
  final dio = DioHelper.createDio(); // ✅ إنشاء Dio
  final apiService = ApiService(dio); // ✅ خدمة API

  final mainRepo = MainRepository(apiService);
  final authRepo = AuthRepository(apiService); // ✅ مستودع تسجيل الدخول
  final teacherRepo = TeacherRepository(apiService);
  final evaluationRepo = EvaluationRepository(apiService);
  final mistakeRepo = MistakeRepository(apiService);

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(authRepo)),
        BlocProvider(create: (_) => TeacherBloc(teacherRepo)),
        BlocProvider(
          create: (_) => MainBloc(mainRepo),
        ), // Provide MainBloc globally
        BlocProvider(
          create: (_) => EvaluationBloc(evaluationRepo),
        ), // Provide EvaluationBloc globally
        BlocProvider(
          create: (_) => MistakeBloc(mistakeRepo),
        ), // Provide MistakeBloc globally
      ],
      child: const MyApp(),
    ),
  );

  // MultiBlocProvider(
  //   providers: [
  //     BlocProvider(create: (_) => AuthBloc(authRepo)),
  //     BlocProvider(create: (_) => MainBloc(mainRepo)),
  //   ],
  //   child: const MyApp(),
  // ),
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'منصة الحلقات',
      theme: ThemeData(fontFamily: 'Almarai'),
      routes: {
        '/': (_) => const SplashScreen(),
        '/login': (_) => const LoginScreen(),
        '/home': (_) => const HomeScreen(),
        '/main': (_) => const MainScreen(),
        '/attendance': (_) => const AttendanceScreen(),
        '/campaigns': (_) => const CampaignsScreen(),
        '/groups': (_) => const GroupsScreen(),
        '/listening': (_) => const ListeningScreen(),
        '/mistakes': (_) => const MistakesScreen(),
      },
    );
  }
}
