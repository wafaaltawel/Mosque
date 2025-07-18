import 'package:flutter/material.dart';
import 'package:quran/data/models/my_group_model.dart';
import 'package:quran/data/repositories/main_repositries.dart';
import 'package:quran/core/network/api_service.dart';
import 'package:quran/core/network/dio_helper.dart';

class StudentDetailsScreen extends StatefulWidget {
  final MyStudent student;
  const StudentDetailsScreen({Key? key, required this.student})
    : super(key: key);

  @override
  State<StudentDetailsScreen> createState() => _StudentDetailsScreenState();
}

class _StudentDetailsScreenState extends State<StudentDetailsScreen> {
  late Future<MyStudent> _studentFuture;

  @override
  void initState() {
    super.initState();
    final repo = MainRepository(ApiService(DioHelper.createDio()));
    _studentFuture = repo.fetchStudentById(widget.student.id);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: 2, // Start with معلومات عامة
      child: Scaffold(
        appBar: AppBar(),
        body: FutureBuilder<MyStudent>(
          future: _studentFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('خطأ في تحميل بيانات الطالب'));
            }
            final student = snapshot.data!;
            return Column(
              children: [
                const SizedBox(height: 32),
                Center(
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: Colors.grey[300],
                    child: const Icon(
                      Icons.person,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    '${student.firstName} ${student.lastName}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const TabBar(
                  tabs: [
                    Tab(text: 'تسميع'),
                    Tab(text: 'حضور'),
                    Tab(text: 'معلومات عامة'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      Center(child: Text('تسميع')),
                      Center(child: Text('حضور')),
                      _buildInfoTab(student),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoTab(MyStudent student) {
    String formatEducationalClass(int value) {
      if (value == 12) return 'بكالوريا';
      if (value > 12) return 'جامعة';
      const classes = [
        '',
        'الصف الأول',
        'الصف الثاني',
        'الصف الثالث',
        'الصف الرابع',
        'الصف الخامس',
        'الصف السادس',
        'الصف السابع',
        'الصف الثامن',
        'الصف التاسع',
        'الصف العاشر',
        'الصف الحادي عشر',
        'الصف الثاني عشر',
      ];
      if (value >= 1 && value <= 12) return classes[value];
      return value.toString();
    }

    String formatParentStatus(String status) {
      switch (status) {
        case 'ALIVE':
          return 'موجود';
        case 'MISSED':
          return 'مفقود';
        case 'DEAD':
          return 'متوفى';
        default:
          return status;
      }
    }

    String formatMarriageStatus(String status) {
      switch (status) {
        case 'DEVORCED':
          return 'مطلقان';
        case 'MARRIED':
          return 'متزوجان';
        default:
          return status;
      }
    }

    String formatBirthDate(String? iso) {
      if (iso == null || iso.isEmpty) return '-';
      try {
        final date = DateTime.parse(iso);
        return '${date.day}/${date.month}/${date.year}';
      } catch (_) {
        return iso;
      }
    }

    final info = [
      {'label': 'الاسم الأول', 'value': student.firstName},
      {'label': 'اسم العائلة', 'value': student.lastName},
      {'label': 'اسم المسجد الحالي', 'value': student.currentMosqueName},
      {
        'label': 'الصف الدراسي',
        'value': formatEducationalClass(student.educationalClass),
      },
      {'label': 'تاريخ الميلاد', 'value': formatBirthDate(student.birthDate)},
      {'label': 'رقم جوال الطالب', 'value': student.studentMobile},
      {'label': 'المدرسة', 'value': student.school},
      {'label': 'الحالة الصحية', 'value': student.studentHealthStatus},
      {'label': 'موهبة خاصة', 'value': student.specialTalent},
      {'label': 'اسم الأب', 'value': student.fatherName},
      {'label': 'حالة الأب', 'value': formatParentStatus(student.fatherStatus)},
      {'label': 'وظيفة الأب', 'value': student.fatherJob},
      {'label': 'مستوى دخل الأب', 'value': student.fatherIncomeLevel},
      {'label': 'مستوى تعليم الأب', 'value': student.fatherEducationLevel},
      {'label': 'الحالة الصحية للأب', 'value': student.fatherHealthStatus},
      {'label': 'رقم جوال الأب', 'value': student.fatherPhoneNumber},
      {'label': 'اسم الأم', 'value': student.motherName},
      {'label': 'حالة الأم', 'value': formatParentStatus(student.motherStatus)},
      {'label': 'وظيفة الأم', 'value': student.motherJob},
      {'label': 'مستوى دخل الأم', 'value': student.motherIncomeLevel ?? '-'},
      {'label': 'مستوى تعليم الأم', 'value': student.motherEducationLevel},
      {'label': 'الحالة الصحية للأم', 'value': student.motherHealthStatus},
      {'label': 'رقم جوال الأم', 'value': student.motherPhoneNumber},
      {
        'label': 'الحالة الاجتماعية للأبوين',
        'value': formatMarriageStatus(student.parentMaritalStatus),
      },
      {'label': 'عدد الأجزاء المحفوظة', 'value': student.preservedParts},
      {
        'label': 'الأجزاء المختبرة من الأوقاف',
        'value': student.partsTestedByTheEndowments,
      },
    ];
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: info.length,
      separatorBuilder: (_, __) => const Divider(height: 24),
      itemBuilder: (context, index) {
        final item = info[index];
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Text(
                item['value'] ?? '-',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.left,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: Text(
                item['label']!,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        );
      },
    );
  }
}
