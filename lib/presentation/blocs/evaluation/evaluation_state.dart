import 'package:quran/data/models/evaluation_model.dart';

abstract class EvaluationState {}

class EvaluationInitial extends EvaluationState {}

class EvaluationLoading extends EvaluationState {}

class EvaluationLoaded extends EvaluationState {
  final List<Evaluation> evaluations;
  EvaluationLoaded(this.evaluations);
}

class EvaluationError extends EvaluationState {
  final String message;
  EvaluationError(this.message);
}
