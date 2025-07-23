import 'package:flutter/material.dart';
import 'package:quran/core/network/api_service.dart';
import 'package:quran/core/network/dio_helper.dart';
import 'package:quran/data/models/my_group_model.dart';
import 'package:quran/data/repositories/main_repositries.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran/presentation/blocs/main/main_bloc.dart';
import 'package:quran/presentation/blocs/main/main_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran/presentation/blocs/evaluation/evaluation_bloc.dart';
import 'package:quran/presentation/blocs/evaluation/evaluation_event.dart';
import 'package:quran/presentation/blocs/mistake/mistake_bloc.dart';
import 'package:quran/presentation/blocs/mistake/mistake_event.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({Key? key}) : super(key: key);

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  late Future<List<MyGroup>> _groupsFuture;
  final MainRepository _mainRepo = MainRepository(
    ApiService(DioHelper.createDio()),
  );

  Future<int?> _getCampaignId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('campaign_id');
  }

  @override
  void initState() {
    super.initState();
    _groupsFuture = _getCampaignId().then((campaignId) {
      if (campaignId == null) throw Exception('No campaign selected');
      return _mainRepo.fetchMyGroupsV2(campaignId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF2b836b),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('group_id');
              Navigator.pushReplacementNamed(context, '/campaigns');
            },
          ),
          title: const Text(
            'الحلقات',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 24,
              fontFamily: 'Almarai',
            ),
          ),
          centerTitle: false,
        ),
        body: FutureBuilder<List<MyGroup>>(
          future: _groupsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('حدث خطأ: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('لا توجد حلقات.'));
            }
            final groups = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: groups.length,
              itemBuilder: (context, index) {
                final group = groups[index];
                return Card(
                  color: const Color(0xFF2b836b),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: index % 2 == 0
                          ? const Color(0xFF249e7c)
                          : const Color(0xFF2b836b),
                      width: 2,
                    ),
                  ),
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 4,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    splashColor: const Color(0xFF249e7c).withOpacity(0.2),
                    onTap: () async {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setInt('group_id', group.id);
                      // Save group and students in Bloc state
                      context.read<MainBloc>().add(
                        SetSelectedGroup(group, group.students),
                      );
                      // Load evaluations for the selected campaign
                      final campaignId = prefs.getInt('campaign_id');
                      if (campaignId != null) {
                        context.read<EvaluationBloc>().add(
                          LoadEvaluations(campaignId),
                        );
                        context.read<MistakeBloc>().add(LoadMistakes());
                      }
                      Navigator.pushReplacementNamed(context, '/home');
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              fontFamily: 'Almarai',
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'عدد الطلاب: ${group.students.length}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                              fontFamily: 'Almarai',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
