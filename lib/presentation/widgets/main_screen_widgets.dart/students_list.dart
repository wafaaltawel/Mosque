import 'package:flutter/material.dart';
import 'package:quran/core/constants/EducationalClassText.dart';
import 'package:quran/core/constants/fonts.dart';
import 'package:quran/data/models/my_group_model.dart';
import '../../student_details_screen.dart';

class StudentsList extends StatelessWidget {
  final List<MyStudent> students;
  final int groupId;

  const StudentsList({
    super.key,
    required this.students,
    required this.groupId,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: students.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final student = students[index];
        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    StudentDetailsScreen(student: student, groupId: groupId),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xffd8f4f0),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: EducationalClassText(
                    classNumber: student.educationalClass,
                  ),
                ),
                Expanded(
                  child: Text(
                    "${student.firstName} ${student.lastName}",
                    textAlign: TextAlign.right,
                    style: FontStyles.bodyText.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                CircleAvatar(
                  backgroundImage: NetworkImage(
                    student.imageUrl ?? 'https://via.placeholder.com/150',
                  ),
                  radius: 22,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
