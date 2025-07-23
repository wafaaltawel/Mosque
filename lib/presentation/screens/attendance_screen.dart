import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran/core/constants/fonts.dart';
import 'package:quran/data/models/my_group_model.dart';
import 'package:quran/presentation/blocs/attendance/attendance_bloc.dart';
import 'package:quran/presentation/blocs/main/main_bloc.dart';
import 'package:quran/presentation/blocs/main/main_state.dart';
import 'package:quran/presentation/widgets/attendance_widgets/AttendanceListItem.dart';
import 'package:quran/presentation/widgets/attendance_widgets/StatusSubmitButton.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendanceScreen> {
  Map<int, int> delays = {}; // studentId -> delay in minutes

  int? selectedDelay(int studentId) => delays[studentId];

  void setDelay(int studentId, int delay) {
    setState(() => delays[studentId] = delay);
  }

  Future<Map<String, int>> _loadIds() async {
    final prefs = await SharedPreferences.getInstance();
    final campaignId = prefs.getInt('campaign_id') ?? 0;
    final groupId = prefs.getInt('group_id') ?? 0;
    return {'campaignId': campaignId, 'groupId': groupId};
  }

  @override
  Widget build(BuildContext context) {
    final mainState = context.watch<MainBloc>().state;
    List<MyStudent> students = [];
    if (mainState is MainGroupSelected) {
      students = List<MyStudent>.from(mainState.students);
      print('AttendanceScreen students:  [38;5;2m${students.length} [0m');
    } else {
      print(
        'AttendanceScreen: MainBloc state is not MainGroupSelected, state: ${mainState.runtimeType}',
      );
    }
    // fallback: show empty if not available
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text('التفقد والحضور', style: FontStyles.bodyText),
          const SizedBox(height: 10),
          Expanded(
            child: students.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(height: 80),
                            Icon(
                              Icons.info_outline,
                              size: 48,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'لا يوجد طلاب في هذه المجموعة',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!(mainState is MainGroupSelected))
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'يرجى اختيار مجموعة من صفحة المجموعات أولاً',
                            style: TextStyle(color: Colors.red, fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  )
                : ListView.builder(
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final s = students[index];
                      print(
                        'Building AttendanceListItem for student: ${s.firstName} ${s.lastName}',
                      );
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == students.length - 1 ? 0 : 12,
                        ),
                        child: AttendanceListItem(
                          student: s,
                          selectedDelay: selectedDelay(s.id),
                          onSetDelay: (delay) => setDelay(s.id, delay),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 10),
          FutureBuilder<Map<String, int>>(
            future: _loadIds(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const CircularProgressIndicator();
              }
              final ids = snapshot.data!;
              return StatusSubmitButton(
                delays: delays,
                campaignId: ids['campaignId'] ?? 0,
                groupId: ids['groupId'] ?? 0,
              );
            },
          ),
        ],
      ),
    );
  }
}
