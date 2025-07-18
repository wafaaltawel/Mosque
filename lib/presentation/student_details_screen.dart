import 'package:flutter/material.dart';
import 'package:quran/data/models/my_group_model.dart';
import 'package:quran/data/repositories/main_repositries.dart';
import 'package:quran/core/network/api_service.dart';
import 'package:quran/core/network/dio_helper.dart';
import 'package:quran/data/models/attendancemodel.dart';
import 'package:quran/data/repositories/attendancer_repository.dart';
import 'package:quran/data/repositories/listening_repository.dart';
import 'package:quran/presentation/widgets/listening_widgets/listeningsessioncard.dart';
import 'package:quran/data/models/listening_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StudentDetailsScreen extends StatefulWidget {
  final MyStudent student;
  final int groupId;
  const StudentDetailsScreen({
    Key? key,
    required this.student,
    required this.groupId,
  }) : super(key: key);

  @override
  State<StudentDetailsScreen> createState() => _StudentDetailsScreenState();
}

class _StudentDetailsScreenState extends State<StudentDetailsScreen> {
  late Future<MyStudent> _studentFuture;
  late Future<List<AttendanceModel>> _attendanceFuture;
  late Future<List<ListeningModel>> _savingSessionsFuture;

  @override
  void initState() {
    super.initState();
    final repo = MainRepository(ApiService(DioHelper.createDio()));
    _studentFuture = repo.fetchStudentById(widget.student.id);
    _attendanceFuture = AttendanceRepository(ApiService(DioHelper.createDio()))
        .fetchStudentAttendance(
          groupId: widget.groupId,
          studentId: widget.student.id,
        );
    _loadSavingSessions();
  }

  void _loadSavingSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final campaignId = prefs.getInt('campaign_id') ?? 0;
    final teacherId = prefs.getInt('teacher_id') ?? 0;
    setState(() {
      _savingSessionsFuture =
          ListeningRepository(
            ApiService(DioHelper.createDio()),
          ).fetchSavingSessions(
            campaignId: campaignId,
            teacherId: teacherId,
            studentId: widget.student.id,
          );
    });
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
                      _buildSavingSessionsTab(),
                      _buildAttendanceTab(),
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

  Widget _buildSavingSessionsTab() {
    return FutureBuilder<List<ListeningModel>>(
      future: _savingSessionsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('خطأ في تحميل جلسات التسميع'));
        }
        final sessions = snapshot.data ?? [];
        if (sessions.isEmpty) {
          return const Center(child: Text('لا يوجد جلسات تسميع'));
        }
        return ListView.builder(
          itemCount: sessions.length,
          itemBuilder: (context, index) {
            return ListeningSessionCard(data: sessions[index]);
          },
        );
      },
    );
  }

  Widget _buildAttendanceTab() {
    return FutureBuilder<List<AttendanceModel>>(
      future: _attendanceFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('خطأ في تحميل سجل الحضور'));
        }
        final records = snapshot.data ?? [];
        if (records.isEmpty) {
          return const Center(child: Text('لا يوجد سجلات حضور'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: records.length,
          itemBuilder: (context, index) {
            final record = records[index];
            String statusLabel;
            Color statusColor;
            const appGreen = Color(0xFF2b836b);
            switch (record.status) {
              case 'ATTEND':
                statusLabel = 'حاضر';
                statusColor = appGreen;
                break;
              case 'MISS':
                statusLabel = 'غائب';
                statusColor = Colors.red;
                break;
              case 'DELAY':
                statusLabel = 'متأخر';
                statusColor = Colors.orange;
                break;
              default:
                statusLabel = record.status;
                statusColor = Colors.grey;
            }
            String formatDate(String iso) {
              try {
                final date = DateTime.parse(iso);
                return '${date.day}/${date.month}/${date.year}';
              } catch (_) {
                return iso;
              }
            }

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    statusLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  formatDate(record.date),
                  textAlign: TextAlign.right,
                ),
                subtitle: record.delay > 0
                    ? Text(
                        'مدة التأخير: ${record.delay} دقيقة',
                        textAlign: TextAlign.right,
                      )
                    : null,
              ),
            );
          },
        );
      },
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
