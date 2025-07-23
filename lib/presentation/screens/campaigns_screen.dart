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

  Future<void> _logoutAndGoToLogin(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('campaign_id');
    await prefs.remove('group_id');
    await prefs.remove('teacher_id');
    await prefs.remove('access_token');
    // Navigate to login and remove all previous routes
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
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
            onPressed: () => _logoutAndGoToLogin(context),
          ),
          title: const Text(
            'الدورات',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 24,
              fontFamily: 'Almarai',
            ),
          ),
          centerTitle: false,
        ),
        body: FutureBuilder<List<CampaignModel>>(
          future: _campaignsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('حدث خطأ: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('لا توجد دورات.'));
            }
            final campaigns = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: campaigns.length,
              itemBuilder: (context, index) {
                final campaign = campaigns[index];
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
                      await _saveCampaignId(campaign.id);
                      Navigator.pushReplacementNamed(context, '/groups');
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
                            campaign.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              fontFamily: 'Almarai',
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            campaign.mosque.name,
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
