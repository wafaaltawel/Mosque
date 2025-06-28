import 'package:flutter/material.dart';
import 'package:quran/core/constants/fonts.dart';

class LogoHeader extends StatelessWidget {
  const LogoHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.mosque, size: 52, color: Colors.white),
        SizedBox(width: 10, height: 10),
        Text(
          "منصة حلقات",
          style: FontStyles.bodyText.copyWith(
            fontSize: 24,
            color: Colors.white,
          ),
          // style: TextStyle(
          //   fontSize: 28,
          //   color: Colors.white,
          //   fontWeight: FontWeight.bold,
          // ),
        ),
      ],
    );
  }
}
