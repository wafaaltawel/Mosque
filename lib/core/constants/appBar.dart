// ignore: file_names
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran/core/constants/fonts.dart';
import 'package:quran/presentation/blocs/main/main_bloc.dart';
import 'package:quran/presentation/blocs/main/main_state.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuPressed;
  const CustomAppBar({super.key, this.onMenuPressed});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF2b836b),
      elevation: 0,
      centerTitle: true,
      title: BlocBuilder<MainBloc, MainState>(
        builder: (context, state) {
          return Text(
            'منصة حلقات',
            style: FontStyles.bodyText.copyWith(
              fontSize: 25,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          );
        },
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: onMenuPressed != null
              ? IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white),
                  onPressed: onMenuPressed,
                )
              : const Icon(Icons.menu, color: Colors.white),
        ),
      ],
      leading: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0),
        child: Icon(Icons.notifications_none, color: Colors.white),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
