import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran/core/constants/fonts.dart';
import 'package:quran/data/repositories/listening_session_repository.dart';
import 'package:quran/presentation/blocs/listeningsession/listeningsession_bloc.dart';
import 'package:quran/presentation/blocs/listeningsession/listeningsession_event.dart';
import 'package:quran/presentation/blocs/main/main_bloc.dart';
import 'package:quran/presentation/blocs/main/main_state.dart';
import 'package:quran/presentation/widgets/listening_widgets/start_session_sheet.dart';
import 'package:quran/data/models/main_data_model.dart';
import 'package:quran/data/models/my_group_model.dart';

class StartSessionButtonAndTitle extends StatelessWidget {
  const StartSessionButtonAndTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              print("بدأ جلسة تسميع");
              // 👇 اجلب الطلاب من MainBloc
              final mainState = context.read<MainBloc>().state;
              print(mainState);
              List<StudentModel> students = [];
              if (mainState is MainLoaded) {
                if (mainState.data.groups.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('لا توجد مجموعات لعرض الطلاب'),
                    ),
                  );
                  return; // تمنع الاستمرار بدون بيانات
                }
                students = List<StudentModel>.from(
                  mainState.data.groups[0].students,
                );
              } else if (mainState is MainGroupSelected) {
                if (mainState.students.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('لا توجد طلاب في المجموعة المختارة'),
                    ),
                  );
                  return;
                }
                // Convert MyStudent to StudentModel if needed
                if (mainState.students.first is MyStudent) {
                  students = mainState.students
                      .map<StudentModel>(
                        (s) => StudentModel(
                          id: s.id,
                          currentMosqueName: s.currentMosqueName,
                          educationalClass: s.educationalClass,
                          firstName: s.firstName,
                          lastName: s.lastName,
                          birthDate: s.birthDate,
                          studentMobile: s.studentMobile,
                          school: s.school,
                          inAnotherMosque: s.inAnotherMosque,
                          otherMosqueNames: s.otherMosqueNames,
                          studentHealthStatus: s.studentHealthStatus,
                          specialTalent: s.specialTalent,
                          fatherName: s.fatherName,
                          fatherStatus: s.fatherStatus,
                          fatherJob: s.fatherJob,
                          fatherIncomeLevel: s.fatherIncomeLevel,
                          fatherEducationLevel: s.fatherEducationLevel,
                          fatherHealthStatus: s.fatherHealthStatus,
                          fatherPhoneNumber: s.fatherPhoneNumber,
                          fatherWorkNumber: s.fatherWorkNumber,
                          motherName: s.motherName,
                          motherStatus: s.motherStatus,
                          motherJob: s.motherJob,
                          motherIncomeLevel: s.motherIncomeLevel,
                          motherEducationLevel: s.motherEducationLevel,
                          motherHealthStatus: s.motherHealthStatus,
                          motherPhoneNumber: s.motherPhoneNumber,
                          motherHomeNumber: s.motherHomeNumber,
                          parentMaritalStatus: s.parentMaritalStatus,
                          studentMobileNumber: s.studentMobileNumber,
                          studentHomeNumber: s.studentHomeNumber,
                          originalResidenceAddressArea:
                              s.originalResidenceAddressArea,
                          originalResidenceAddressStreet:
                              s.originalResidenceAddressStreet,
                          originalResidenceAddressBuilding:
                              s.originalResidenceAddressBuilding,
                          originalResidenceAddressFloor:
                              s.originalResidenceAddressFloor,
                          currentResidenceAddressArea:
                              s.currentResidenceAddressArea,
                          currentResidenceAddressStreet:
                              s.currentResidenceAddressStreet,
                          currentResidenceAddressBuilding:
                              s.currentResidenceAddressBuilding,
                          currentResidenceAddressFloor:
                              s.currentResidenceAddressFloor,
                          preservedParts: s.preservedParts,
                          partsTestedByTheEndowments:
                              s.partsTestedByTheEndowments,
                          imageUrl: s.imageUrl,
                          password: s.password,
                          createdAt: s.createdAt,
                          updatedAt: s.updatedAt,
                        ),
                      )
                      .toList();
                } else {
                  students = List<StudentModel>.from(mainState.students);
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('الرجاء الانتظار حتى تحميل البيانات'),
                  ),
                );
                return;
              }

              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => BlocProvider(
                  create: (_) =>
                      ListeningSessionBloc(ListeningSessionRepository())
                        ..add(LoadStudentsSessionEvent()),
                  child: StartSessionSheet(students: students),
                ),
              );
            },

            child: Text(
              "بدء جلسة تسميع",
              style: FontStyles.bodyText.copyWith(
                fontSize: 12,
                color: Colors.white,
              ),
            ),
          ),
          const Spacer(),
          Text(
            "جلسات التسميع",
            style: FontStyles.bodyText.copyWith(fontSize: 20),
          ),
        ],
      ),
    );
  }
}
