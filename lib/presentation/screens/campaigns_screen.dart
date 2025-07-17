import 'package:flutter/material.dart';
import 'package:quran/data/models/campaign_model.dart';
import 'package:quran/data/repositories/main_repositries.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran/core/network/api_service.dart';
import 'package:quran/core/network/dio_helper.dart';

class CampaignsScreen extends StatefulWidget {
  const CampaignsScreen({Key? key}) : super(key: key);

  @override
  State<CampaignsScreen> createState() => _CampaignsScreenState();
}

class _CampaignsScreenState extends State<CampaignsScreen> {
  late Future<List<CampaignModel>> _campaignsFuture;
  final MainRepository _mainRepo = MainRepository(
    ApiService(DioHelper.createDio()),
  );

  @override
  void initState() {
    super.initState();
    _campaignsFuture = _mainRepo.fetchMyCampaigns();
  }

  Future<void> _saveCampaignId(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('campaign_id', id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Campaigns')),
      body: FutureBuilder<List<CampaignModel>>(
        future: _campaignsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: \\${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No campaigns found.'));
          }
          final campaigns = snapshot.data!;
          return ListView.builder(
            itemCount: campaigns.length,
            itemBuilder: (context, index) {
              final campaign = campaigns[index];
              return ListTile(
                title: Text(campaign.name),
                subtitle: Text(campaign.mosque.name),
                onTap: () async {
                  await _saveCampaignId(campaign.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Campaign ID saved: \\${campaign.id}'),
                    ),
                  );
                  // You can navigate or trigger further actions here
                },
              );
            },
          );
        },
      ),
    );
  }
}
