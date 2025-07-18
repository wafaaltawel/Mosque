import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran/presentation/blocs/mistake/mistake_bloc.dart';
import 'package:quran/presentation/blocs/mistake/mistake_state.dart';

class MistakesScreen extends StatelessWidget {
  const MistakesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mistakes')),
      body: BlocBuilder<MistakeBloc, MistakeState>(
        builder: (context, state) {
          if (state is MistakeLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is MistakeLoaded) {
            return ListView.builder(
              itemCount: state.mistakes.length,
              itemBuilder: (context, index) {
                final mistake = state.mistakes[index];
                return ListTile(title: Text(mistake.title));
              },
            );
          } else if (state is MistakeError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox();
        },
      ),
    );
  }
}
