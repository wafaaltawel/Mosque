import 'package:flutter/material.dart';
import 'package:quran/data/models/my_group_model.dart';

class StudentDetailsScreen extends StatelessWidget {
  final MyStudent student;
  const StudentDetailsScreen({Key? key, required this.student})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(), // Keep the default app bar
        body: Column(
          children: [
            const SizedBox(height: 32),
            Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: Colors.grey[300],
                child: const Icon(Icons.person, size: 48, color: Colors.white),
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
                Tab(text: 'معلومات عامة'),
                Tab(text: 'حضور'),
                Tab(text: 'تسميع'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  Center(child: Text('معلومات عامة')), // Placeholder
                  Center(child: Text('حضور')), // Placeholder
                  Center(child: Text('تسميع')), // Placeholder
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
