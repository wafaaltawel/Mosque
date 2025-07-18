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
    return Scaffold(
      appBar: AppBar(title: const Text('Groups')),
      body: FutureBuilder<List<MyGroup>>(
        future: _groupsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: \\${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No groups found.'));
          }
          final groups = snapshot.data!;
          return ListView.builder(
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final group = groups[index];
              return ListTile(
                title: Text(group.title),
                subtitle: Text('Students: \\${group.students.length}'),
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
              );
            },
          );
        },
      ),
    );
  }
}
