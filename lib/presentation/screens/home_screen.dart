import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran/core/constants/appBar.dart';
import 'package:quran/core/constants/bottomNavigation.dart';
import 'package:quran/core/constants/fonts.dart';
import 'package:quran/core/network/api_service.dart';
import 'package:quran/core/network/dio_helper.dart';
import 'package:quran/data/repositories/attendancer_repository.dart';
import 'package:quran/data/repositories/main_repositries.dart';
import 'package:quran/presentation/blocs/attendance/attendance_bloc.dart';
import 'package:quran/presentation/blocs/main/main_bloc.dart';
import 'package:quran/presentation/blocs/main/main_event.dart';
import 'package:quran/presentation/blocs/main/main_state.dart';
import 'package:quran/presentation/blocs/teacher/teacher_bloc.dart';
import 'package:quran/presentation/blocs/teacher/teacher_event.dart';
import 'package:quran/presentation/screens/main_screen.dart';
import 'package:quran/presentation/screens/attendance_screen.dart';
import 'package:quran/presentation/widgets/home_widgets/buildEmptyState.dart';
import 'package:quran/data/models/my_group_model.dart';
import 'package:quran/presentation/screens/listening_screen.dart';
import 'package:quran/data/repositories/listening_repository.dart';
import 'package:quran/presentation/blocs/listening/listening_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 1;

  late final MainRepository mainRepo;
  late final AttendanceRepository attendanceRepo;

  @override
  void initState() {
    super.initState();
    final dio = DioHelper.createDio();
    final apiService = ApiService(dio);

    mainRepo = MainRepository(apiService);
    attendanceRepo = AttendanceRepository(apiService);

    // تحميل بيانات الأستاذ
    context.read<TeacherBloc>().add(LoadTeacherProfile());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MainBloc, MainState>(
      builder: (context, state) {
        if (state is MainGroupSelected) {
          final group = state.group;
          final students = state.students;
          final campaignId = 0; // TODO: get campaignId if available
          final groupId = group.id;
          final listeningRepository = ListeningRepository(
            ApiService(DioHelper.createDio()),
          );
          return BlocProvider(
            create: (_) => AttendanceBloc(
              attendanceRepo,
              List<MyStudent>.from(students),
              campaignId,
              groupId,
            ),
            child: Scaffold(
              backgroundColor: const Color(0xfff3f6fb),
              appBar: CustomAppBar(),
              body: IndexedStack(
                index: currentIndex,
                children: [
                  const MainScreen(),
                  BlocProvider(
                    create: (_) => ListeningBloc(listeningRepository),
                    child: const ListeningScreen(),
                  ),
                  const AttendanceScreen(),
                ],
              ),
              bottomNavigationBar: BottomNavigationBar(
                currentIndex: currentIndex,
                selectedItemColor: const Color(0xFF2b836b),
                unselectedItemColor: Colors.grey,
                selectedLabelStyle: FontStyles.bodyText.copyWith(fontSize: 16),
                unselectedLabelStyle: FontStyles.bodyText.copyWith(
                  fontSize: 16,
                ),
                onTap: (index) {
                  setState(() => currentIndex = index);
                },
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home),
                    label: 'الرئيسية',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.book),
                    label: 'التسميع',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.check),
                    label: 'الحضور',
                  ),
                ],
              ),
            ),
          );
        }
        // fallback to old logic if no group selected
        if (state is MainLoaded) {
          final mainData = state.data;

          if (mainData.groups.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.info_outline,
              title: "عذراً، لا يوجد أي بيانات لعرضها حالياً.",
              subtitle: "يرجى المحاولة مرة أخرى لاحقاً.",
              onRetry: () => context.read<MainBloc>().add(LoadMainData()),
            );
          }

          final group = mainData.groups[0];

          if (group.students.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.group_off,
              title: "لا يوجد طلاب في هذه المجموعة.",
              subtitle: "يرجى إضافة طلاب أو اختيار مجموعة أخرى.",
              onRetry: () => context.read<MainBloc>().add(LoadMainData()),
            );
          }

          return BlocProvider(
            create: (_) => AttendanceBloc(
              attendanceRepo,
              List<MyStudent>.from(group.students),
              1,
              group.id,
            ),
            child: buildScaffold(),
          );
        }

        if (state is MainLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (state is MainError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  state.message,
                  style: const TextStyle(fontSize: 16, color: Colors.red),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<MainBloc>().add(LoadMainData());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2b836b),
                  ),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget buildScaffold() {
    final listeningRepository = ListeningRepository(
      ApiService(DioHelper.createDio()),
    );
    return Scaffold(
      backgroundColor: const Color(0xfff3f6fb),
      appBar: CustomAppBar(),
      body: IndexedStack(
        index: currentIndex,
        children: [
          const MainScreen(),
          BlocProvider(
            create: (_) => ListeningBloc(listeningRepository),
            child: const ListeningScreen(),
          ),
          Builder(
            builder: (context) {
              final mainState = context.watch<MainBloc>().state;
              if (mainState is MainGroupSelected) {
                final group = mainState.group;
                final students = List<MyStudent>.from(mainState.students);
                final campaignId = 0; // TODO: get campaignId if available
                final groupId = group.id;
                return BlocProvider(
                  create: (_) => AttendanceBloc(
                    attendanceRepo,
                    List<MyStudent>.from(group.students),
                    campaignId,
                    groupId,
                  ),
                  child: Builder(
                    builder: (context) => const AttendanceScreen(),
                  ),
                );
              }
              return const AttendanceScreen();
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: const Color(0xFF2b836b),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: FontStyles.bodyText.copyWith(fontSize: 16),
        unselectedLabelStyle: FontStyles.bodyText.copyWith(fontSize: 16),
        onTap: (index) {
          setState(() => currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'التسميع'),
          BottomNavigationBarItem(icon: Icon(Icons.check), label: 'الحضور'),
        ],
      ),
    );
  }
}
