import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran/presentation/blocs/session/session_bloc.dart';
import 'package:quran/presentation/blocs/session/session_event.dart';
import 'package:quran/presentation/blocs/session/session_state.dart';
import 'package:quran/presentation/blocs/evaluation/evaluation_bloc.dart';
import 'package:quran/presentation/blocs/evaluation/evaluation_state.dart';
import 'package:quran/data/models/evaluation_model.dart';
import 'package:quran/presentation/widgets/session_screen_widgets/session_buttons.dart';
import 'package:quran/presentation/widgets/session_screen_widgets/session_ditels.dart';
import 'package:quran/presentation/widgets/session_screen_widgets/session_timer.dart';
import 'package:quran/presentation/widgets/session_screen_widgets/showErrorDialog.dart';
import 'package:quran/presentation/widgets/session_screen_widgets/add_error_bottom_sheet.dart';

class SessionScreen extends StatefulWidget {
  final int studentid;
  final String studentName;
  final int startPage;
  final int endPage;

  const SessionScreen({
    super.key,
    required this.studentName,
    required this.startPage,
    required this.endPage,
    required this.studentid,
  });

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SessionBloc>().add(
      StartSession(
        studentName: widget.studentName,
        startPage: widget.startPage,
        endPage: widget.endPage,
        studentid: widget.studentid,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2b836b),
      body: BlocBuilder<SessionBloc, SessionState>(
        builder: (context, state) {
          return SafeArea(
            child: Container(
              width: double.infinity,
              // color: const Color(0xFF2b836b), // Removed to avoid double coloring
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SessionTimer(
                      time: _formatDuration(state.duration),
                      currentPage: state.currentPage,
                    ),
                    const SizedBox(height: 32),
                    SessionButtons(
                      onEndSession: () {
                        context.read<SessionBloc>().add(EndSession());
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تم تسجيل الجلسة بنجاح'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        Future.delayed(
                          const Duration(seconds: 2),
                          () => Navigator.pop(context, true),
                        );
                      },
                      onEndPage: () =>
                          context.read<SessionBloc>().add(EndPage()),
                      onAddError: () async {
                        final error = await showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (context) => AddErrorBottomSheet(
                            currentPage: state.currentPage,
                            startPage: widget.startPage,
                            endPage: widget.endPage,
                          ),
                        );
                        if (error != null) {
                          context.read<SessionBloc>().add(AddError(error));
                        }
                      },
                    ),
                    const SizedBox(height: 32),
                    BlocBuilder<EvaluationBloc, EvaluationState>(
                      builder: (context, evalState) {
                        final evaluations = evalState is EvaluationLoaded
                            ? List<Evaluation>.from(evalState.evaluations)
                            : <Evaluation>[];
                        return SessionDetails(
                          state: state,
                          evaluations: evaluations,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }
}
