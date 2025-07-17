import 'package:flutter/material.dart';
import '../../../data/models/my_group_model.dart';

class ClassInfoCard extends StatelessWidget {
  final MyGroup group;

  const ClassInfoCard({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            group.title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          // You can add more info here if needed
        ],
      ),
    );
  }
}
