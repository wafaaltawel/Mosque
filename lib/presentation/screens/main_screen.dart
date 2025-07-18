import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran/presentation/blocs/main/main_event.dart';
import 'package:quran/presentation/widgets/main_screen_widgets.dart/class_info_card.dart';
import 'package:quran/presentation/widgets/main_screen_widgets.dart/students_list.dart';
import '../blocs/main/main_bloc.dart';
import '../blocs/main/main_state.dart';
import 'package:quran/data/models/main_data_model.dart';
import 'package:quran/data/models/my_group_model.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MainBloc, MainState>(
      builder: (context, state) {
        if (state is MainGroupSelected) {
          final group = state.group as MyGroup;
          final students = List<MyStudent>.from(state.students);
          return Column(
            children: [
              ClassInfoCard(group: group),
              Expanded(
                child: StudentsList(students: students, groupId: group.id),
              ),
            ],
          );
        }
        if (state is MainLoaded) {
          // fallback: show a message or empty state, since we only support MyGroup now
          return const Center(
            child: Text('يرجى اختيار مجموعة من صفحة المجموعات'),
          );
        } else if (state is MainLoading) {
          return const Center(child: CircularProgressIndicator());
        } else {
          return const Center(child: Text("حدث خطأ أثناء تحميل البيانات"));
        }
      },
    );
  }
}
