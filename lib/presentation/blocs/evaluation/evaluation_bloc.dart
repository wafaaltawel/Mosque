import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran/data/repositories/evaluation_repository.dart';
import 'evaluation_event.dart';
import 'evaluation_state.dart';

class EvaluationBloc extends Bloc<EvaluationEvent, EvaluationState> {
  final EvaluationRepository repository;

  EvaluationBloc(this.repository) : super(EvaluationInitial()) {
    on<LoadEvaluations>((event, emit) async {
      emit(EvaluationLoading());
      try {
        final evaluations = await repository.fetchEvaluations(event.campaignId);
        emit(EvaluationLoaded(evaluations));
      } catch (e) {
        emit(EvaluationError(e.toString()));
      }
    });
  }
}
